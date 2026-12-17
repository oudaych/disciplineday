
package com.ouday.disciplineday

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Intent
import android.media.MediaPlayer
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat

class AudioPlaybackService : Service() {

    private var player: MediaPlayer? = null

    companion object {
        private const val CHANNEL_ID = "discipline_audio_playback"
        private const val NOTIFICATION_ID = 7001
        private const val ACTION_STOP =
            "com.ouday.disciplineday.STOP_AUDIO"
    }

    override fun onCreate() {
        super.onCreate()
        createChannel()
    }

    override fun onStartCommand(
        intent: Intent?,
        flags: Int,
        startId: Int
    ): Int {
        if (intent?.action == ACTION_STOP) {
            stopPlayback()
            return START_NOT_STICKY
        }

        val type = intent?.getStringExtra("audio_type") ?: "adhan"
        val resourceName =
            if (type == "wake_up") "wake_up" else "adhan"

        val title =
            if (type == "wake_up") "Time to wake up" else "Adhan"

        startForeground(
            NOTIFICATION_ID,
            buildNotification(title)
        )

        stopPlayer()

        try {
            val resourceId = resources.getIdentifier(
                resourceName,
                "raw",
                packageName
            )

            if (resourceId == 0) {
                stopPlayback()
                return START_NOT_STICKY
            }

            val newPlayer = MediaPlayer.create(this, resourceId)

            if (newPlayer == null) {
                stopPlayback()
                return START_NOT_STICKY
            }

            player = newPlayer

            newPlayer.setOnCompletionListener {
                stopPlayback()
            }

            newPlayer.setOnErrorListener { _, _, _ ->
                stopPlayback()
                true
            }

            newPlayer.start()

        } catch (e: Exception) {
            stopPlayback()
        }

        return START_NOT_STICKY
    }

    private fun buildNotification(title: String): Notification {
        val stopIntent = Intent(
            this,
            AudioPlaybackService::class.java
        ).apply {
            action = ACTION_STOP
        }

        val stopPendingIntent = PendingIntent.getService(
            this,
            7002,
            stopIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or
                PendingIntent.FLAG_IMMUTABLE
        )

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(applicationInfo.icon)
            .setContentTitle(title)
            .setContentText("Audio is playing.")
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setOngoing(true)
            .addAction(0, "Stop", stopPendingIntent)
            .build()
    }

    private fun createChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Adhan and wake-up audio",
                NotificationManager.IMPORTANCE_HIGH
            )

            getSystemService(NotificationManager::class.java)
                .createNotificationChannel(channel)
        }
    }

    private fun stopPlayer() {
        player?.let {
            try {
                if (it.isPlaying) it.stop()
                it.release()
            } catch (_: Exception) {
            }
        }

        player = null
    }

    private fun stopPlayback() {
        stopPlayer()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }

        stopSelf()
    }

    override fun onDestroy() {
        stopPlayer()
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null
}
