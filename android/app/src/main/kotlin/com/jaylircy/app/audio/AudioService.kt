package com.jaylircy.app.audio

import androidx.media3.common.AudioAttributes
import androidx.media3.common.C
import androidx.media3.exoplayer.ExoPlayer
import androidx.media3.session.MediaSession
import androidx.media3.session.MediaSessionService

/**
 * Media3 MediaSessionService + ExoPlayer.
 *
 * Media3 otomatis menangani:
 *  - notifikasi foreground media playback (panel notifikasi),
 *  - lock screen / media controls (MediaSession),
 *  - headset button / Bluetooth playback (MediaSession + intent filter di manifest),
 *  - audio focus dan "becoming noisy" (pause saat kabel/headset dilepas).
 *
 * Dart berinteraksi lewat AudioChannelBridge (MediaController + Method/EventChannel),
 * bukan langsung ke ExoPlayer ini.
 */
class AudioService : MediaSessionService() {
    private var player: ExoPlayer? = null
    private var mediaSession: MediaSession? = null

    override fun onCreate() {
        super.onCreate()
        val exoPlayer = ExoPlayer.Builder(this)
            .setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(C.USAGE_MEDIA)
                    .setContentType(C.AUDIO_CONTENT_TYPE_MUSIC)
                    .build(),
                /* handleAudioFocus = */ true,
            )
            .setHandleAudioBecomingNoisy(true)
            .build()

        player = exoPlayer
        mediaSession = MediaSession.Builder(this, exoPlayer).build()
    }

    override fun onGetSession(controllerInfo: MediaSession.ControllerInfo): MediaSession? = mediaSession

    override fun onDestroy() {
        mediaSession?.run {
            // release player (field milik service) lalu release session.
            this@AudioService.player?.release()
            release()
        }
        mediaSession = null
        player = null
        super.onDestroy()
    }
}