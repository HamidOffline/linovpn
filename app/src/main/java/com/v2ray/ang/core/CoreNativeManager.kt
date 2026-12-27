package com.v2ray.ang.core

import android.content.Context
import com.v2ray.ang.AppConfig
import com.v2ray.ang.util.LogUtil
import com.v2ray.ang.util.Utils
import go.Seq
import libv2ray.CoreCallbackHandler
import libv2ray.CoreController
import libv2ray.Libv2ray
import org.json.JSONArray
import org.json.JSONObject
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Thread-safe owner of the pinned AndroidLibXrayLite API.
 *
 * The pinned AAR exposes MeasureOutboundDelay, CoreController.StartLoop/StopLoop and
 * the callback API. It does not expose the newer batch-cancellation or process-exit
 * helpers, so those operations are implemented here using the supported controller API.
 */
object CoreNativeManager {
    private val initialized = AtomicBoolean(false)
    private val cancelledDelayBatches = ConcurrentHashMap.newKeySet<String>()

    @Volatile
    private var exitController: CoreController? = null

    @Volatile
    private var exitPort: Int? = null

    private val exitCallback = object : CoreCallbackHandler {
        override fun startup(): Long = 0
        override fun shutdown(): Long = 0
        override fun onEmitStatus(level: Long, message: String?): Long {
            LogUtil.i(AppConfig.TAG, "Aether exit core [$level]: $message")
            return 0
        }
    }

    @Synchronized
    fun initCoreEnv(context: Context?) {
        if (initialized.compareAndSet(false, true)) {
            try {
                Seq.setContext(context?.applicationContext)
                Libv2ray.initCoreEnv(Utils.userAssetPath(context), Utils.getDeviceIdForXUDPBaseKey())
                LogUtil.i(AppConfig.TAG, "V2Ray core environment initialized successfully")
            } catch (e: Exception) {
                initialized.set(false)
                LogUtil.e(AppConfig.TAG, "Failed to initialize V2Ray core environment", e)
                throw e
            }
        }
    }

    fun reconcileBrowserDialer(dialerAddr: String) {
        try {
            Libv2ray.reconcileBrowserDialer(dialerAddr)
        } catch (e: Exception) {
            LogUtil.e(AppConfig.TAG, "Failed to reconcile browser dialer", e)
        }
    }

    fun getLibVersion(): String = try {
        val raw = Libv2ray.checkVersionX()
        raw.replace(Regex("patterniha/", RegexOption.IGNORE_CASE), "")
            .replace(Regex("Lib v\\d+,\\s*", RegexOption.IGNORE_CASE), "")
            .replace(Regex("PattNG|PattN", RegexOption.IGNORE_CASE), "LinoVPN")
            .trim().ifEmpty { raw }
    } catch (e: Exception) {
        LogUtil.e(AppConfig.TAG, "Failed to check V2Ray version", e)
        "Unknown"
    }

    /**
     * The native AAR's synchronous probe cannot be interrupted by this API version.
     * Cancellation is therefore recorded per batch and stale results are discarded.
     */
    fun measureOutboundDelay(config: String, testUrl: String, batch: String): Long {
        if (batch in cancelledDelayBatches) return -1L
        return try {
            val result = Libv2ray.measureOutboundDelay(config, testUrl)
            if (batch in cancelledDelayBatches) -1L else result
        } catch (e: Exception) {
            LogUtil.e(AppConfig.TAG, "Failed to measure outbound delay", e)
            -1L
        }
    }

    fun cancelOutboundDelays(batch: String) {
        cancelledDelayBatches.add(batch)
    }

    /**
     * Starts a dedicated local SOCKS inbound backed by the requested Xray exit configuration.
     * The Aether process uses this loopback port as its upstream proxy.
     */
    @Synchronized
    fun openExit(context: Context, configuration: String): Int {
        closeExit()
        initCoreEnv(context)
        val port = Utils.findRandomFreePort()
        val root = JSONObject(configuration)
        val inbounds = root.optJSONArray("inbounds") ?: JSONArray()
        val socksInbound = JSONObject()
            .put("tag", "linovpn-aether-exit")
            .put("listen", "127.0.0.1")
            .put("port", port)
            .put("protocol", "socks")
            .put("settings", JSONObject().put("auth", "noauth").put("udp", true).put("userLevel", 0))
            .put("sniffing", JSONObject().put("enabled", false))
        inbounds.put(socksInbound)
        root.put("inbounds", inbounds)

        val controller = Libv2ray.newCoreController(exitCallback)
        try {
            controller.startLoop(root.toString(), 0)
            exitController = controller
            exitPort = port
            LogUtil.i(AppConfig.TAG, "Aether exit proxy started on 127.0.0.1:$port")
            return port
        } catch (e: Exception) {
            try { controller.stopLoop() } catch (_: Exception) { }
            LogUtil.e(AppConfig.TAG, "Failed to start Aether exit proxy", e)
            throw e
        }
    }

    @Synchronized
    fun closeExit() {
        val controller = exitController
        exitController = null
        exitPort = null
        if (controller != null) {
            try {
                controller.stopLoop()
                LogUtil.i(AppConfig.TAG, "Aether exit proxy stopped")
            } catch (e: Exception) {
                LogUtil.e(AppConfig.TAG, "Failed to stop Aether exit proxy", e)
            }
        }
    }

    fun newCoreController(handler: CoreCallbackHandler): CoreController =
        Libv2ray.newCoreController(handler)
}
