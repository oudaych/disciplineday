
package com.ouday.disciplineday

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import org.json.JSONArray
import org.json.JSONObject

object AudioAlarmScheduler {
    private const val PREFS = "discipline_audio_alarms"
    private const val KEY = "alarms"

    fun schedule(context: Context, id: Int, time: Long, type: String) {
        if (time <= System.currentTimeMillis()) {
            cancel(context, id)
            return
        }

        require(type == "adhan" || type == "wake_up") {
            "Unsupported audio type: $type"
        }

        val intent = Intent(context, AudioAlarmReceiver::class.java).apply {
            putExtra("alarm_id", id)
            putExtra("audio_type", type)
        }

        val pending = PendingIntent.getBroadcast(
            context,
            id,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val manager =
            context.getSystemService(Context.ALARM_SERVICE) as AlarmManager

        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
                !manager.canScheduleExactAlarms()
            ) {
                manager.setAndAllowWhileIdle(
                    AlarmManager.RTC_WAKEUP,
                    time,
                    pending
                )
            } else {
                manager.setExactAndAllowWhileIdle(
                    AlarmManager.RTC_WAKEUP,
                    time,
                    pending
                )
            }
        } catch (_: SecurityException) {
            manager.setAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP,
                time,
                pending
            )
        }

        save(context, id, time, type)
    }

    fun cancel(context: Context, id: Int) {
        val intent = Intent(context, AudioAlarmReceiver::class.java)

        val pending = PendingIntent.getBroadcast(
            context,
            id,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val manager =
            context.getSystemService(Context.ALARM_SERVICE) as AlarmManager

        manager.cancel(pending)
        pending.cancel()
        remove(context, id)
    }

    fun cancelAll(context: Context) {
        val alarms = read(context)

        for (i in 0 until alarms.length()) {
            cancel(context, alarms.getJSONObject(i).getInt("id"))
        }

        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit()
            .remove(KEY)
            .apply()
    }

    fun restore(context: Context) {
        val alarms = read(context)
        val now = System.currentTimeMillis()
        val validAlarms = JSONArray()

        for (i in 0 until alarms.length()) {
            val item = alarms.getJSONObject(i)
            val id = item.getInt("id")
            val time = item.getLong("time")
            val type = item.getString("type")

            if (time > now) {
                schedule(context, id, time, type)
                validAlarms.put(item)
            }
        }

        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY, validAlarms.toString())
            .apply()
    }

    private fun read(context: Context): JSONArray {
        val raw = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY, "[]") ?: "[]"

        return JSONArray(raw)
    }

    private fun save(
        context: Context,
        id: Int,
        time: Long,
        type: String
    ) {
        val old = read(context)
        val updated = JSONArray()

        for (i in 0 until old.length()) {
            val item = old.getJSONObject(i)
            if (item.getInt("id") != id) {
                updated.put(item)
            }
        }

        updated.put(
            JSONObject().apply {
                put("id", id)
                put("time", time)
                put("type", type)
            }
        )

        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY, updated.toString())
            .apply()
    }

    private fun remove(context: Context, id: Int) {
        val old = read(context)
        val updated = JSONArray()

        for (i in 0 until old.length()) {
            val item = old.getJSONObject(i)
            if (item.getInt("id") != id) {
                updated.put(item)
            }
        }

        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY, updated.toString())
            .apply()
    }
}
