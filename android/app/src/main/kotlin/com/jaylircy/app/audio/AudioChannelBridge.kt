package com.jaylircy.app.audio

import android.content.ComponentName
import android.content.Context
import android.net.Uri
import android.os.Handler
import android.os.Looper
import androidx.media3.common.MediaItem
import androidx.media3.common.MediaMetadata
import androidx.media3.common.Player
import androidx.media3.common.PlaybackException
import androidx.media3.session.MediaController
import androidx.media3.session.SessionToken
import com.google.common.util.concurrent.ListenableFuture
import com.google.common.util.concurrent.MoreExecutors
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Bridge antara MediaController (terhubung ke [AudioService]) dan
 * MethodChannel (`jaylircy/audio_methods`) + EventChannel (`jaylircy/audio_events`).
 *
 * Urutan pemakaian dari Dart:
 *  1. initialize()  -> bind MediaController ke AudioService,
 *  2. setQueue(items) -> set media items + prepare,
 *  3. play()/pause()/seekTo()/next()/previous()/setRepeatMode()/setShuffle(),
 *  4. getState() -> snapshot; stateStream -> live event (tick 500ms saat playing).
 */
class AudioChannelBridge(
    private val context: Context,
    binaryMessenger: BinaryMessenger,
) {
    private var controller: MediaController? = null
    private var controllerFuture: ListenableFuture<MediaController>? = null
    private var eventSink: EventChannel.EventSink? = null
    private var stateListener: Player.Listener? = null
    private var positionHandler: Handler? = null
    private var positionRunnable: Runnable? = null

    private val methodChannel = MethodChannel(binaryMessenger, "jaylircy/audio_methods")
    private val eventChannel = EventChannel(binaryMessenger, "jaylircy/audio_events")

    fun setupMethodChannel() {
        methodChannel.setMethodCallHandler { call: MethodCall, result: MethodChannel.Result ->
            when (call.method) {
                "initialize" -> {
                    initializeController()
                    result.success(null)
                }

                "setQueue" -> {
                    val items = call.argument<List<Map<String, Any?>>>("items") ?: emptyList()
                    val mediaItems = items.map { it.toMediaItem() }
                    controller?.setMediaItems(mediaItems)
                    controller?.prepare()
                    result.success(null)
                }

                "play" -> {
                    controller?.play()
                    result.success(null)
                }

                "pause" -> {
                    controller?.pause()
                    result.success(null)
                }

                "seekTo" -> {
                    val ms = call.argument<Int>("ms") ?: 0
                    controller?.seekTo(ms.toLong())
                    result.success(null)
                }

                "next" -> {
                    controller?.seekToNextMediaItem()
                    result.success(null)
                }

                "previous" -> {
                    controller?.seekToPreviousMediaItem()
                    result.success(null)
                }

                "setRepeatMode" -> {
                    val mode = call.argument<Int>("mode") ?: 0
                    controller?.repeatMode = mode
                    result.success(null)
                }

                "setShuffle" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: false
                    controller?.shuffleModeEnabled = enabled
                    result.success(null)
                }

                "getState" -> result.success(buildStateMap())

                else -> result.notImplemented()
            }
        }
    }

    fun setupEventChannel() {
        eventChannel.setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, sink: EventChannel.EventSink?) {
                eventSink = sink
                if (controller != null && stateListener == null) attachListener()
                startPositionTicker()
                emitState()
            }

            override fun onCancel(arguments: Any?) {
                stateListener?.let { controller?.removeListener(it) }
                stateListener = null
                stopPositionTicker()
                eventSink = null
            }
        })
    }

    private fun initializeController() {
        if (controllerFuture != null) return
        val sessionToken = SessionToken(context, ComponentName(context, AudioService::class.java))
        controllerFuture = MediaController.Builder(context, sessionToken).buildAsync()
        controllerFuture?.addListener({
            controller = controllerFuture?.get()
            if (eventSink != null && stateListener == null) attachListener()
            startPositionTicker()
        }, MoreExecutors.directExecutor())
    }

    private fun attachListener() {
        val c = controller ?: return
        val listener = object : Player.Listener {
            override fun onIsPlayingChanged(isPlaying: Boolean) = emitState()

            override fun onPlaybackStateChanged(state: Int) = emitState()

            override fun onMediaItemTransition(mediaItem: MediaItem?, reason: Int) = emitState()

            override fun onPlayerError(error: PlaybackException) = emitStateWithError(error.message)
        }
        c.addListener(listener)
        stateListener = listener
    }

    private fun emitStateWithError(message: String?) {
        val map = buildStateMap().toMutableMap()
        map["error"] = message
        eventSink?.success(map)
    }

    private fun emitState() {
        eventSink?.success(buildStateMap())
    }

    private fun buildStateMap(): Map<String, Any?> = mapOf(
        "isPlaying" to (controller?.isPlaying ?: false),
        "isBuffering" to (controller?.playbackState == Player.STATE_BUFFERING),
        "positionMs" to (controller?.currentPosition ?: 0L).toInt(),
        "durationMs" to (controller?.duration?.takeIf { it > 0 } ?: 0L).toInt(),
        "currentIndex" to (controller?.currentMediaItemIndex ?: 0),
        "queueLength" to (controller?.mediaItemCount ?: 0),
        "repeatMode" to (controller?.repeatMode ?: 0),
        "shuffleEnabled" to (controller?.shuffleModeEnabled ?: false),
        "error" to null,
    )

    private fun startPositionTicker() {
        if (positionHandler != null) return
        positionHandler = Handler(Looper.getMainLooper())
        positionRunnable = object : Runnable {
            override fun run() {
                if (controller?.isPlaying == true) emitState()
                positionHandler?.postDelayed(this, 500L)
            }
        }
        positionHandler?.post(positionRunnable!!)
    }

    private fun stopPositionTicker() {
        positionRunnable?.let { positionHandler?.removeCallbacks(it) }
        positionRunnable = null
    }

    /** Dipanggil dari MainActivity.onDestroy: hentikan ticker + listener + release controller. */
    fun release() {
        stopPositionTicker()
        stateListener?.let { controller?.removeListener(it) }
        stateListener = null
        controller?.release()
        controller = null
        controllerFuture = null
    }

    private fun Map<String, Any?>.toMediaItem(): MediaItem {
        val url = this["url"] as? String
        if (url == null) return MediaItem.EMPTY
        return MediaItem.Builder()
            .setUri(url)
            .setMediaId(this["videoId"] as? String ?: "")
            .setMediaMetadata(
                MediaMetadata.Builder()
                    .setTitle(this["title"] as? String ?: "")
                    .setArtist(this["artist"] as? String ?: "")
                    .setArtworkUri((this["thumbnail"] as? String)?.let(Uri::parse))
                    .build(),
            )
            .build()
    }
}