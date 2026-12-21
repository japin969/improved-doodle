package com.jaylircy.app

import com.jaylircy.app.audio.AudioChannelBridge
import com.jaylircy.app.audio.DeviceInfoHandler
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var audioBridge: AudioChannelBridge? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        audioBridge = AudioChannelBridge(applicationContext, messenger).also {
            it.setupMethodChannel()
            it.setupEventChannel()
        }
        DeviceInfoHandler(applicationContext, messenger)
    }

    override fun onDestroy() {
        audioBridge?.release()
        audioBridge = null
        super.onDestroy()
    }
}