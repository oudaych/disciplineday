import 'package:flutter/services.dart';

class NativeAudioService {
  static const MethodChannel _channel =
      MethodChannel('com.ouday.disciplineday/audio');

  static Future<void> schedule({
    required int id,
    required DateTime time,
    required String type,
  }) async {
    await _channel.invokeMethod('scheduleAudioAlarm', {
      'id': id,
      'timeMillis': time.millisecondsSinceEpoch,
      'type': type,
    });
  }

  static Future<void> cancelAll() async {
    await _channel.invokeMethod('cancelAllAudioAlarms');
  }
}