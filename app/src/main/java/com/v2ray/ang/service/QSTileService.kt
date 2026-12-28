package com.v2ray.ang.service

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.graphics.drawable.Icon
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService
import androidx.core.content.ContextCompat
import com.v2ray.ang.AppConfig
import com.v2ray.ang.R
import com.v2ray.ang.core.CoreServiceManager
import com.v2ray.ang.core.LauncherManager
import com.v2ray.ang.handler.AppLocaleManager
import com.v2ray.ang.handler.MmkvManager
import com.v2ray.ang.handler.SpeedtestManager
import com.v2ray.ang.helper.MessageHelper
import com.v2ray.ang.util.LogUtil
import com.v2ray.ang.util.Utils
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.async
import kotlinx.coroutines.awaitAll
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull
import java.lang.ref.SoftReference
import java.util.concurrent.atomic.AtomicBoolean

class QSTileService : TileService() {

    private val tileScope = CoroutineScope(SupervisorJob() + Dispatchers.IO)
    private val isSmartConnecting = AtomicBoolean(false)

    override fun attachBaseContext(newBase: Context?) {
        super.attachBaseContext(newBase?.let(AppLocaleManager::localizedContext))
    }

    override fun onDestroy() {
        super.onDestroy()
        tileScope.cancel()
    }

    /**
     * Sets the state of the tile.
     * @param state The state to set.
     */
    fun setState(state: Int) {
        qsTile?.icon = Icon.createWithResource(applicationContext, R.drawable.ic_stat_name)
        if (state == Tile.STATE_INACTIVE) {
            qsTile?.state = Tile.STATE_INACTIVE
            qsTile?.label = getString(R.string.app_name)
        } else if (state == Tile.STATE_ACTIVE) {
            qsTile?.state = Tile.STATE_ACTIVE
            qsTile?.label = CoreServiceManager.getRunningServerName()
        }

        qsTile?.updateTile()
    }

    /**
     * Refer to the official documentation for [registerReceiver](https://developer.android.com/reference/androidx/core/content/ContextCompat#registerReceiver(android.content.Context,android.content.BroadcastReceiver,android.content.IntentFilter,int):
     * `registerReceiver(Context, BroadcastReceiver, IntentFilter, int)`.
     */
    override fun onStartListening() {
        super.onStartListening()

        if (CoreServiceManager.isRunning()) {
            setState(Tile.STATE_ACTIVE)
        } else {
            setState(Tile.STATE_INACTIVE)
        }
        mMsgReceive = ReceiveMessageHandler(this)
        val mFilter = IntentFilter(AppConfig.BROADCAST_ACTION_ACTIVITY)
        ContextCompat.registerReceiver(applicationContext, mMsgReceive, mFilter, Utils.receiverFlags())
        MessageHelper.sendMsg2Service(this, AppConfig.MSG_REGISTER_CLIENT, "")
    }

    /**
     * Called when the tile stops listening.
     */
    override fun onStopListening() {
        super.onStopListening()

        try {
            applicationContext.unregisterReceiver(mMsgReceive)
            mMsgReceive = null
        } catch (e: Exception) {
            LogUtil.e(AppConfig.TAG, "Failed to unregister receiver", e)
        }

    }

    /**
     * Called when the tile is clicked.
     */
    override fun onClick() {
        super.onClick()
        when (qsTile.state) {
            Tile.STATE_INACTIVE -> {
                if (!isSmartConnecting.compareAndSet(false, true)) return
                qsTile?.label = getString(R.string.lino_smart_pinging)
                qsTile?.updateTile()

                tileScope.launch {
                    try {
                        val currentGuid = MmkvManager.getSelectServer()
                        val activeGroupId = currentGuid
                            ?.let { MmkvManager.decodeServerConfig(it)?.subscriptionId }
                            .orEmpty()

                        val allGuids = MmkvManager.decodeServerList(activeGroupId)
                        val candidates = allGuids.mapNotNull { guid ->
                            val cfg = MmkvManager.decodeServerConfig(guid) ?: return@mapNotNull null
                            val host = cfg.server?.trim().orEmpty()
                            val port = cfg.serverPort?.toIntOrNull() ?: 0
                            if (host.isEmpty() || port <= 0) null else Triple(guid, host, port)
                        }.take(24)

                        val bestGuid = if (candidates.isNotEmpty()) {
                            withTimeoutOrNull(4500L) {
                                candidates.map { (guid, host, port) ->
                                    async {
                                        val delay = SpeedtestManager.socketConnectTime(host, port, 1500)
                                        if (delay > 0) {
                                            MmkvManager.encodeServerTestDelayMillis(guid, delay)
                                        }
                                        guid to delay
                                    }
                                }.awaitAll()
                                    .filter { it.second > 0 }
                                    .minByOrNull { it.second }
                                    ?.first
                            }
                        } else {
                            null
                        }

                        if (!bestGuid.isNullOrEmpty()) {
                            MmkvManager.setSelectServer(bestGuid)
                        }
                    } catch (e: Exception) {
                        LogUtil.e(AppConfig.TAG, "QSTile smart ping failed", e)
                    } finally {
                        isSmartConnecting.set(false)
                        withContext(Dispatchers.Main) {
                            LauncherManager.startServiceFromToggle(this@QSTileService)
                        }
                    }
                }
            }

            Tile.STATE_ACTIVE -> {
                LauncherManager.stopService(this)
            }
        }
    }

    private var mMsgReceive: BroadcastReceiver? = null

    private class ReceiveMessageHandler(context: QSTileService) : BroadcastReceiver() {
        var mReference: SoftReference<QSTileService> = SoftReference(context)
        override fun onReceive(ctx: Context?, intent: Intent?) {
            val context = mReference.get()
            when (intent?.getIntExtra("key", 0)) {
                AppConfig.MSG_STATE_RUNNING -> {
                    context?.setState(Tile.STATE_ACTIVE)
                }

                AppConfig.MSG_STATE_NOT_RUNNING -> {
                    context?.setState(Tile.STATE_INACTIVE)
                }

                AppConfig.MSG_STATE_START_SUCCESS -> {
                    context?.setState(Tile.STATE_ACTIVE)
                }

                AppConfig.MSG_STATE_START_FAILURE -> {
                    context?.setState(Tile.STATE_INACTIVE)
                }

                AppConfig.MSG_STATE_STOP_SUCCESS -> {
                    context?.setState(Tile.STATE_INACTIVE)
                }
            }
        }
    }
}
