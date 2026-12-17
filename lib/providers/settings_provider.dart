
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  bool _prayerReminderEnabled = true;
  bool _adhanEnabled = true;
  bool _wakeUpAlarmEnabled = true;

  ThemeMode get themeMode => _themeMode;
  bool get prayerReminderEnabled => _prayerReminderEnabled;
  bool get adhanEnabled => _adhanEnabled;
  bool get wakeUpAlarmEnabled => _wakeUpAlarmEnabled;

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    final savedTheme = prefs.getString('themeMode');

    if (savedTheme == 'light') {
      _themeMode = ThemeMode.light;
    } else if (savedTheme == 'dark') {
      _themeMode = ThemeMode.dark;
    } else {
      _themeMode = ThemeMode.system;
    }

    _prayerReminderEnabled =
        prefs.getBool('prayerReminderEnabled') ?? true;
    _adhanEnabled = prefs.getBool('adhanEnabled') ?? true;
    _wakeUpAlarmEnabled =
        prefs.getBool('wakeUpAlarmEnabled') ?? true;

    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;

    final prefs = await SharedPreferences.getInstance();

    String value = 'system';

    if (mode == ThemeMode.light) {
      value = 'light';
    } else if (mode == ThemeMode.dark) {
      value = 'dark';
    }

    await prefs.setString('themeMode', value);
    notifyListeners();
  }

  Future<void> setPrayerReminder(bool value) async {
    _prayerReminderEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('prayerReminderEnabled', value);
    notifyListeners();
  }

  Future<void> setAdhan(bool value) async {
    _adhanEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('adhanEnabled', value);
    notifyListeners();
  }

  Future<void> setWakeUpAlarm(bool value) async {
    _wakeUpAlarmEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('wakeUpAlarmEnabled', value);
    notifyListeners();
  }
}
