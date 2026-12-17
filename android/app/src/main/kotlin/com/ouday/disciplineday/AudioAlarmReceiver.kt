package com.ouday.disciplineday

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build

class AudioAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val serviceIntent = Intent(context, AudioPlaybackService::class.java).apply {
            putExtra("audio_type", intent.getStringExtra("audio_type") ?: "adhan")
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            context.startForegroundService(serviceIntent)
        } else {
            context.startService(serviceIntent)
        }
    }
}