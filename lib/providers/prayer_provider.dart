
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/prayer_times.dart';
import '../services/prayer_service.dart';
import '../services/notification_service.dart';
import '../services/native_audio_service.dart';

class PrayerProvider extends ChangeNotifier {
  static const List<String> prayerNames = [
    'Fajr',
    'Dhuhr',
    'Asr',
    'Maghrib',
    'Isha',
  ];

  static const String _remindersKey = 'prayer_reminders';
  static const String _wakeUpKey = 'fajr_wakeup_enabled';

  final PrayerService _service = PrayerService();

  PrayerTimes? _prayerTimes;
  PrayerTimes? get prayerTimes => _prayerTimes;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  bool _wakeUpEnabled = true;
  bool get wakeUpEnabled => _wakeUpEnabled;

  final Map<String, bool> _reminders = {
    for (final prayer in prayerNames) prayer: true,
  };

  Map<String, bool> get reminders => Map.unmodifiable(_reminders);

  Future<void> loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    for (final prayer in prayerNames) {
      _reminders[prayer] =
          prefs.getBool('${_remindersKey}_$prayer') ?? true;
    }

    _wakeUpEnabled = prefs.getBool(_wakeUpKey) ?? true;
    notifyListeners();
  }

  Future<void> setReminder(String prayerName, bool enabled) async {
    if (!prayerNames.contains(prayerName)) return;

    _reminders[prayerName] = enabled;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('${_remindersKey}_$prayerName', enabled);

    notifyListeners();
    await scheduleUpcomingReminders();
  }

  Future<void> setWakeUpEnabled(bool enabled) async {
    _wakeUpEnabled = enabled;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_wakeUpKey, enabled);

    notifyListeners();
    await scheduleUpcomingReminders();
  }

  Future<void> fetchPrayerTimes() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _prayerTimes = await _service.getPrayerTimes();
    } catch (e) {
      _error =
          'Unable to load La Soukra prayer times. Check your internet connection.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  int _dayNumber(DateTime date) {
    return DateTime.utc(
      date.year,
      date.month,
      date.day,
    ).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
  }

  int _prayerAudioId(DateTime date, int prayerIndex) {
    return 100000 + _dayNumber(date) * 10 + prayerIndex;
  }

  int _wakeUpAudioId(DateTime date) {
    return 200000 + _dayNumber(date);
  }

  Future<void> scheduleUpcomingReminders({int days = 7}) async {
    if (days < 1) return;

    try {
      await NotificationService.instance.initialize();

      final dailyTimes = <DateTime, PrayerTimes>{};
      final today = DateTime.now();

      for (int offset = 0; offset < days; offset++) {
        final date = DateTime(
          today.year,
          today.month,
          today.day + offset,
        );

        dailyTimes[date] =
            await _service.getPrayerTimes(date: date);
      }

      final todayKey = DateTime(today.year, today.month, today.day);
      _prayerTimes = dailyTimes[todayKey];

      await NotificationService.instance.cancelPrayerNotifications();
      await NotificationService.instance.cancelFajrWakeUpNotifications();
      await NativeAudioService.cancelAll();

      for (final entry in dailyTimes.entries) {
        final date = entry.key;
        final times = entry.value;

        DateTime? fajrDateTime;

        for (int index = 0; index < prayerNames.length; index++) {
          final prayerName = prayerNames[index];
          final timeText = times.timings[prayerName];

          if (timeText == null) continue;

          final parsedTime = _parseTime(timeText);
          if (parsedTime == null) continue;

          final prayerDateTime = DateTime(
            date.year,
            date.month,
            date.day,
            parsedTime.$1,
            parsedTime.$2,
          );

          if (prayerName == 'Fajr') {
            fajrDateTime = prayerDateTime;
          }

          if (_reminders[prayerName] == true &&
              prayerDateTime.isAfter(DateTime.now())) {
            await NativeAudioService.schedule(
              id: _prayerAudioId(date, index),
              time: prayerDateTime,
              type: 'adhan',
            );

            await NotificationService.instance.schedulePrayerNotification(
              prayerName: prayerName,
              prayerDateTime: prayerDateTime,
              prayerIndex: index,
            );
          }
        }

        if (_wakeUpEnabled && fajrDateTime != null) {
          final wakeUpTime =
              fajrDateTime.subtract(const Duration(minutes: 10));

          if (wakeUpTime.isAfter(DateTime.now())) {
            await NativeAudioService.schedule(
              id: _wakeUpAudioId(date),
              time: wakeUpTime,
              type: 'wake_up',
            );

            await NotificationService.instance
                .scheduleFajrWakeUpNotification(
              fajrDateTime: fajrDateTime,
            );
          }
        }
      }

      _error = null;
    } catch (e, stackTrace) {
      _error =
          'Prayer reminders could not be refreshed. Check your connection and permissions.';
      debugPrint('Prayer schedule error: $e');
      debugPrintStack(stackTrace: stackTrace);
    }

    notifyListeners();
  }

  (int, int)? _parseTime(String value) {
    final parts = value.split(':');

    if (parts.length != 2) return null;

    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);

    if (hour == null || minute == null) return null;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      return null;
    }

    return (hour, minute);
  }
}
