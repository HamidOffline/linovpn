package com.v2ray.ang.ui.main

import android.content.Intent
import android.net.VpnService
import android.os.Bundle
import androidx.activity.result.contract.ActivityResultContracts
import androidx.activity.viewModels
import androidx.lifecycle.lifecycleScope
import com.v2ray.ang.AngApplication
import com.v2ray.ang.AppConfig
import com.v2ray.ang.core.LauncherManager
import com.v2ray.ang.dto.entities.SubscriptionCache
import com.v2ray.ang.dto.entities.SubscriptionItem
import com.v2ray.ang.handler.AngConfigManager
import com.v2ray.ang.handler.MmkvManager
import com.v2ray.ang.handler.SettingsManager
import com.v2ray.ang.ui.ScannerActivity
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull
import kotlinx.coroutines.flow.first

/**
 * Flutter is the primary LinoVPN shell. All proxy parsing, profile storage, testing and
 * tunnel lifecycle remain owned by the pinned v2rayNG native implementation.
 */
class LinoFlutterActivity : FlutterActivity() {
    // Resolve the upstream ViewModel explicitly. FlutterActivity owns a ViewModelStore,
    // but its Kotlin delegate inference differs across the pinned AndroidX/Kotlin toolchain.
    private val mainViewModel: MainViewModel by lazy(LazyThreadSafetyMode.NONE) {
        androidx.lifecycle.ViewModelProvider(
            this,
            MainViewModel.Factory(
                application as AngApplication,
                MainRepository(application as AngApplication)
            )
        )[MainViewModel::class.java]
    }

    private var pendingConnectResult: MethodChannel.Result? = null
    private var pendingQrResult: MethodChannel.Result? = null
    private var statusSink: EventChannel.EventSink? = null
    private var statusJob: Job? = null
    private var failoverMonitorStarted = false
    private var manualDisconnectRequested = false
    private var nativeSettingsOpen = false
    private var suppressFailoverUntil = 0L
    private var failoverJob: Job? = null

    private val vpnPermissionLauncher =
        registerForActivityResult(ActivityResultContracts.StartActivityForResult()) { outcome ->
            val callback = pendingConnectResult
            pendingConnectResult = null
            if (outcome.resultCode == RESULT_OK) {
                LauncherManager.startService(this)
                callback?.success(mapOf("ok" to true, "state" to "start_requested"))
            } else {
                callback?.success(mapOf("ok" to false, "reason" to "vpn_permission_denied"))
            }
        }

    private val qrScannerLauncher =
        registerForActivityResult(ActivityResultContracts.StartActivityForResult()) { outcome ->
            val callback = pendingQrResult
            pendingQrResult = null
            val scanned = outcome.data?.getStringExtra("SCAN_RESULT").orEmpty()
            if (outcome.resultCode == RESULT_OK && scanned.isNotBlank()) {
                callback?.success(mapOf("ok" to true, "content" to scanned))
            } else {
                callback?.success(mapOf("ok" to false, "reason" to "qr_scan_cancelled"))
            }
        }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        mainViewModel.onAction(MainAction.Initialize)
        lifecycleScope.launch {
            mainViewModel.autoConnectEvent.collect {
                requestServiceStart(null)
            }
        }
        startFailoverMonitor()
    }

    override fun onResume() {
        super.onResume()
        // Reconcile the Flutter dashboard with the daemon, including a tunnel started
        // before this Activity was opened or while the upstream settings screen was active.
        mainViewModel.onAction(MainAction.RefreshServiceState)
        if (nativeSettingsOpen) {
            nativeSettingsOpen = false
            lifecycleScope.launch {
                delay(700)
                manualDisconnectRequested = !mainViewModel.uiState.value.isRunning
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.linovpn/events/v1"
        ).setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                statusSink = events
                statusJob?.cancel()
                statusJob = lifecycleScope.launch {
                    while (true) {
                        statusSink?.success(statusSnapshot())
                        delay(700)
                    }
                }
            }

            override fun onCancel(arguments: Any?) {
                statusSink = null
                statusJob?.cancel()
                statusJob = null
            }
        })
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.linovpn/platform/v1"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getCapabilities" -> result.success(
                    mapOf(
                        "ok" to true,
                        "platform" to "android",
                        "nativeEngine" to "v2rayNG",
                        "flutterEmbedded" to true,
                        "protocolTypes" to com.v2ray.ang.enums.EConfigType.values().map { it.name }
                    )
                )
                "getStatus" -> {
                    result.success(statusSnapshot())
                }
                "scanQr" -> {
                    if (pendingQrResult != null) {
                        result.success(mapOf("ok" to false, "reason" to "qr_scan_already_active"))
                    } else {
                        pendingQrResult = result
                        qrScannerLauncher.launch(Intent(this, ScannerActivity::class.java))
                    }
                }
                "getServers" -> result.success(
                    mapOf(
                        "ok" to true,
                        "servers" to MmkvManager.decodeAllServerList().distinct().mapNotNull { guid ->
                            val profile = MmkvManager.decodeServerConfig(guid) ?: return@mapNotNull null
                            mapOf(
                                "guid" to guid,
                                "name" to profile.remarks,
                                "type" to profile.configType.name,
                                "server" to profile.server.orEmpty(),
                                "port" to profile.serverPort.orEmpty(),
                                "delay" to (MmkvManager.decodeServerAffiliationInfo(guid)?.testDelayMillis ?: 0L)
                            )
                        }
                    )
                )
                "getSubscriptions" -> result.success(
                    mapOf(
                        "ok" to true,
                        "subscriptions" to MmkvManager.decodeSubscriptions().map { subscription ->
                            mapOf(
                                "id" to subscription.guid,
                                "name" to subscription.subscription.remarks,
                                "url" to subscription.subscription.url,
                                "enabled" to subscription.subscription.enabled,
                                "lastUpdated" to subscription.subscription.lastUpdated,
                                "serverCount" to MmkvManager.decodeServerList(subscription.guid).size
                            )
                        }
                    )
                )
                "addSubscription" -> {
                    val url = call.argument<String>("url")?.trim().orEmpty()
                    if (!isHttpUrl(url)) {
                        result.success(mapOf("ok" to false, "reason" to "invalid_subscription_url"))
                    } else {
                        lifecycleScope.launch {
                            try {
                                val response = withContext(Dispatchers.IO) {
                                    val item = SubscriptionItem().apply {
                                        remarks = "LinoVPN"
                                        this.url = url
                                        enabled = true
                                        autoUpdate = true
                                        updateInterval = 60L
                                    }
                                    val id = MmkvManager.tryEncodeSubscription("", item, false)
                                        ?: error("Subscription storage rejected the new entry")
                                    val update = AngConfigManager.updateConfigViaSub(SubscriptionCache(id, item))
                                    Triple(id, update.configCount, update.failureCount)
                                }
                                mainViewModel.subscriptionIdChanged(response.first)
                                mainViewModel.setupGroupTab(forceRefresh = true).join()
                                if (response.second > 0) {
                                    manualDisconnectRequested = false
                                    mainViewModel.smartPingAndConnect()
                                }
                                result.success(
                                    mapOf(
                                        "ok" to true,
                                        "subscriptionId" to response.first,
                                        "serverCount" to response.second,
                                        "failedItems" to response.third
                                    )
                                )
                            } catch (error: Exception) {
                                result.error("SUBSCRIPTION_IMPORT_FAILED", error.message, null)
                            }
                        }
                    }
                }
                "refreshSubscriptions" -> {
                    lifecycleScope.launch {
                        try {
                            val summary = withContext(Dispatchers.IO) {
                                var updated = 0
                                var failed = 0
                                for (subscription in MmkvManager.decodeSubscriptions()) {
                                    if (!subscription.subscription.enabled) continue
                                    val update = AngConfigManager.updateConfigViaSub(subscription)
                                    updated += update.configCount
                                    failed += update.failureCount
                                }
                                updated to failed
                            }
                            mainViewModel.setupGroupTab(forceRefresh = true).join()
                            if (summary.first > 0 && !manualDisconnectRequested) {
                                mainViewModel.smartPingAndConnect()
                            }
                            result.success(mapOf("ok" to true, "serverCount" to summary.first, "failedItems" to summary.second))
                        } catch (error: Exception) {
                            result.error("SUBSCRIPTION_REFRESH_FAILED", error.message, null)
                        }
                    }
                }
                "importConfig" -> {
                    val text = call.argument<String>("content")?.trim().orEmpty()
                    if (text.isEmpty()) {
                        result.success(mapOf("ok" to false, "reason" to "empty_content"))
                    } else {
                        lifecycleScope.launch {
                            try {
                                val imported = withContext(Dispatchers.IO) {
                                    if (isHttpUrl(text)) {
                                        val item = SubscriptionItem().apply {
                                            remarks = "LinoVPN"
                                            url = text
                                            enabled = true
                                            autoUpdate = true
                                            updateInterval = 60L
                                        }
                                        val id = MmkvManager.tryEncodeSubscription("", item, false)
                                            ?: error("Subscription storage rejected the imported URL")
                                        val update = AngConfigManager.updateConfigViaSub(SubscriptionCache(id, item))
                                        Triple(id, update.configCount, update.failureCount)
                                    } else {
                                        val (profiles, subscriptions) = AngConfigManager.importBatchConfig(
                                            text,
                                            mainViewModel.uiState.value.selectedGroupId,
                                            true
                                        )
                                        Triple("", profiles + subscriptions, 0)
                                    }
                                }
                                if (imported.first.isNotEmpty()) {
                                    mainViewModel.subscriptionIdChanged(imported.first)
                                }
                                mainViewModel.setupGroupTab(forceRefresh = true).join()
                                if (imported.second > 0) {
                                    manualDisconnectRequested = false
                                    mainViewModel.smartPingAndConnect()
                                }
                                result.success(
                                    mapOf(
                                        "ok" to (imported.second > 0),
                                        "importedCount" to imported.second,
                                        "failedItems" to imported.third,
                                        "reason" to if (imported.second > 0) null else "no_valid_profiles"
                                    )
                                )
                            } catch (error: Exception) {
                                result.error("CONFIG_IMPORT_FAILED", error.message, null)
                            }
                        }
                    }
                }
                "selectServer" -> {
                    val guid = call.argument<String>("guid").orEmpty()
                    if (MmkvManager.decodeServerConfig(guid) == null) {
                        result.success(mapOf("ok" to false, "reason" to "profile_not_found"))
                    } else {
                        mainViewModel.updateSelectedGuid(guid)
                        if (mainViewModel.uiState.value.isRunning) {
                            suppressFailoverUntil = System.currentTimeMillis() + 15_000L
                            LauncherManager.restartService(this)
                        }
                        result.success(mapOf("ok" to true, "selectedGuid" to guid))
                    }
                }
                "connect" -> {
                    val guid = MmkvManager.getSelectServer()
                        ?: MmkvManager.decodeAllServerList().firstOrNull()
                    if (guid.isNullOrBlank()) {
                        result.success(mapOf("ok" to false, "reason" to "no_profiles"))
                    } else {
                        if (MmkvManager.getSelectServer() != guid) mainViewModel.updateSelectedGuid(guid)
                        requestServiceStart(result)
                    }
                }
                "smartConnect" -> {
                    manualDisconnectRequested = false
                    lifecycleScope.launch {
                        mainViewModel.awaitInitialProfilePage()
                        mainViewModel.smartPingAndConnect()
                    }
                    result.success(mapOf("ok" to true, "state" to "real_config_tests_started"))
                }
                "testAllServers" -> {
                    mainViewModel.testAllRealPing(onlyTcp = false)
                    result.success(mapOf("ok" to true, "state" to "real_config_tests_started"))
                }
                "disconnect" -> {
                    manualDisconnectRequested = true
                    mainViewModel.cancelSmartConnect()
                    LauncherManager.stopService(this)
                    result.success(mapOf("ok" to true, "state" to "stop_requested"))
                }
                "openNativeApp" -> {
                    manualDisconnectRequested = true
                    nativeSettingsOpen = true
                    startActivity(Intent(this, MainActivity::class.java))
                    result.success(mapOf("ok" to true))
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun startFailoverMonitor() {
        if (failoverMonitorStarted) return
        failoverMonitorStarted = true

        lifecycleScope.launch {
            var previousRunning: Boolean? = null
            mainViewModel.uiState.collect { state ->
                val wasRunning = previousRunning
                previousRunning = state.isRunning
                if (wasRunning == true && !state.isRunning && !manualDisconnectRequested) {
                    failoverJob?.cancel()
                    val waitMs = (suppressFailoverUntil - System.currentTimeMillis())
                        .coerceAtLeast(2_000L)
                    failoverJob = launch {
                        delay(waitMs)
                        val latest = mainViewModel.uiState.value
                        if (!latest.isRunning && !latest.isTesting && !manualDisconnectRequested) {
                            mainViewModel.smartPingAndConnect()
                        }
                    }
                }
            }
        }

        lifecycleScope.launch {
            while (true) {
                delay(45_000L)
                val state = mainViewModel.uiState.value
                if (!state.isRunning || state.isTesting || manualDisconnectRequested) continue

                mainViewModel.testCurrentServerRealPing()
                val completed = withTimeoutOrNull(20_000L) {
                    mainViewModel.uiState.first { !it.isTesting }
                    true
                } ?: false

                if (!completed) {
                    mainViewModel.cancelAllPing()
                    if (!manualDisconnectRequested) mainViewModel.smartPingAndConnect()
                    continue
                }

                val latest = mainViewModel.uiState.value
                if (!latest.isRunning || latest.isTesting || manualDisconnectRequested) continue
                // Read the persisted test result directly; the UI group cache refreshes just after the test event.
                val selectedDelay = MmkvManager.decodeServerAffiliationInfo(latest.selectedGuid)
                    ?.testDelayMillis ?: 0L
                if (selectedDelay <= 0L) mainViewModel.smartPingAndConnect()
            }
        }
    }

    private fun statusSnapshot(): Map<String, Any?> {
        val state = mainViewModel.uiState.value
        val guid = MmkvManager.getSelectServer().orEmpty()
        val profile = guid.takeIf { it.isNotBlank() }?.let(MmkvManager::decodeServerConfig)
        return mapOf(
            "ok" to true,
            "running" to state.isRunning,
            "testing" to state.isTesting,
            "selectedGuid" to guid,
            "selectedName" to profile?.remarks.orEmpty(),
            "status" to if (state.isRunning) "running" else if (state.isTesting) "testing" else "stopped"
        )
    }

    private fun requestServiceStart(result: MethodChannel.Result?) {
        manualDisconnectRequested = false
        if (SettingsManager.isVpnMode()) {
            val permissionIntent = VpnService.prepare(this)
            if (permissionIntent != null) {
                if (result != null) pendingConnectResult = result
                vpnPermissionLauncher.launch(permissionIntent)
                return
            }
        }
        LauncherManager.startService(this)
        result?.success(mapOf("ok" to true, "state" to "start_requested"))
    }

    override fun onDestroy() {
        statusJob?.cancel()
        statusSink = null
        super.onDestroy()
    }

    private fun isHttpUrl(value: String): Boolean {
        val uri = runCatching { android.net.Uri.parse(value) }.getOrNull() ?: return false
        return (uri.scheme == "https" || uri.scheme == "http") && !uri.host.isNullOrBlank()
    }
}
