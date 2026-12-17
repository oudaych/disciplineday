package com.ouday.disciplineday

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.ouday.disciplineday/audio"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            channelName
        ).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "scheduleAudioAlarm" -> {
                        val id = call.argument<Int>("id")
                        val time = call.argument<Long>("timeMillis")
                        val type = call.argument<String>("type")

                        if (id == null || time == null || type == null) {
                            result.error(
                                "INVALID_ARGUMENTS",
                                "Missing audio alarm arguments.",
                                null
                            )
                        } else {
                            AudioAlarmScheduler.schedule(
                                this, id, time, type
                            )
                            result.success(true)
                        }
                    }

                    "cancelAudioAlarm" -> {
                        val id = call.argument<Int>("id")

                        if (id == null) {
                            result.error(
                                "INVALID_ARGUMENTS",
                                "Missing alarm ID.",
                                null
                            )
                        } else {
                            AudioAlarmScheduler.cancel(this, id)
                            result.success(true)
                        }
                    }

                    "cancelAllAudioAlarms" -> {
                        AudioAlarmScheduler.cancelAll(this)
                        result.success(true)
                    }

                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error(
                    "AUDIO_ALARM_ERROR",
                    e.message ?: "Unable to manage audio alarm.",
                    null
                )
            }
        }
    }
}