
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  static const int prayerIdBase = 1000000;
  static const int trainingIdBase = 2000000;
  static const int workIdBase = 3000000;
  static const int taskIdBase = 4000000;
  static const int fajrWakeUpIdBase = 5000000;

  static const AndroidNotificationChannel prayerChannel =
      AndroidNotificationChannel(
    'prayer_reminders',
    'Prayer time alerts',
    description: 'Alerts when a daily prayer time begins.',
    importance: Importance.max,
    playSound: false,
  );

  static const AndroidNotificationChannel gentleChannel =
      AndroidNotificationChannel(
    'prayer_gentle_reminders',
    'Gentle prayer reminders',
    description: 'A gentle reminder five minutes before prayer.',
    importance: Importance.high,
    playSound: true,
  );

  static const AndroidNotificationChannel routineChannel =
      AndroidNotificationChannel(
    'routine_reminders',
    'Work and training reminders',
    description: 'Reminders for work and training routines.',
    importance: Importance.high,
    playSound: true,
  );

  static const AndroidNotificationChannel fajrWakeUpChannel =
      AndroidNotificationChannel(
    'fajr_wakeup_reminders',
    'Fajr wake-up alarm',
    description: 'Wake-up reminder ten minutes before Fajr.',
    importance: Importance.max,
    playSound: false,
  );

  Future<void> initialize() async {
    if (_initialized) return;

    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Africa/Tunis'));

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const settings = InitializationSettings(
      android: androidSettings,
    );

    await _notifications.initialize(settings: settings);

    final android = _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    await android?.createNotificationChannel(prayerChannel);
    await android?.createNotificationChannel(gentleChannel);
    await android?.createNotificationChannel(routineChannel);
    await android?.createNotificationChannel(fajrWakeUpChannel);

    _initialized = true;
  }

  Future<bool> requestPermissionsStatus() async {
    await initialize();

    final android = _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    return await android?.areNotificationsEnabled() ?? false;
  }

  Future<bool> requestPermissions() async {
    await initialize();

    final android = _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (android == null) return false;

    return await android.requestNotificationsPermission() ?? false;
  }

  Future<bool> canScheduleExactAlarms() async {
    await initialize();

    final android = _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    return await android?.canScheduleExactNotifications() ?? false;
  }

  Future<bool> requestExactAlarmPermission() async {
    await initialize();

    final android = _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    return await android?.requestExactAlarmsPermission() ?? false;
  }

  Future<AndroidScheduleMode> _getScheduleMode() async {
    final exactAllowed = await canScheduleExactAlarms();

    return exactAllowed
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
  }

  int _prayerNotificationId(
    DateTime date,
    int prayerIndex,
    bool gentle,
  ) {
    final dayNumber = DateTime(date.year, date.month, date.day)
        .difference(DateTime(1970, 1, 1))
        .inDays;

    return prayerIdBase +
        (dayNumber * 10) +
        (prayerIndex * 2) +
        (gentle ? 0 : 1);
  }

  int _fajrWakeUpNotificationId(DateTime date) {
    final dayNumber = DateTime(date.year, date.month, date.day)
        .difference(DateTime(1970, 1, 1))
        .inDays;

    return fajrWakeUpIdBase + dayNumber;
  }

  Future<void> schedulePrayerNotification({
    required String prayerName,
    required DateTime prayerDateTime,
    required int prayerIndex,
  }) async {
    await initialize();

    if (prayerIndex < 0 || prayerIndex > 4) {
      throw ArgumentError('Prayer index must be between 0 and 4.');
    }

    final now = tz.TZDateTime.now(tz.local);
    final prayerTime = tz.TZDateTime.from(prayerDateTime, tz.local);

    if (!prayerTime.isAfter(now)) return;

    final scheduleMode = await _getScheduleMode();

    const prayerDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'prayer_reminders',
        'Prayer time alerts',
        channelDescription: 'Alerts when a daily prayer time begins.',
        importance: Importance.max,
        priority: Priority.max,
        playSound: false,
      ),
    );

    const gentleDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'prayer_gentle_reminders',
        'Gentle prayer reminders',
        channelDescription: 'A gentle reminder before prayer.',
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
      ),
    );

    final gentleTime = prayerTime.subtract(
      const Duration(minutes: 5),
    );

    if (gentleTime.isAfter(now)) {
      await _notifications.zonedSchedule(
        id: _prayerNotificationId(prayerDateTime, prayerIndex, true),
        title: 'Prayer reminder',
        body: '$prayerName is approaching in five minutes.',
        scheduledDate: gentleTime,
        notificationDetails: gentleDetails,
        androidScheduleMode: scheduleMode,
      );
    }

    await _notifications.zonedSchedule(
      id: _prayerNotificationId(prayerDateTime, prayerIndex, false),
      title: 'It is time for $prayerName',
      body: 'The Adhan is playing. Take a moment for your prayer.',
      scheduledDate: prayerTime,
      notificationDetails: prayerDetails,
      androidScheduleMode: scheduleMode,
    );
  }

  Future<void> scheduleFajrWakeUpNotification({
    required DateTime fajrDateTime,
  }) async {
    await initialize();

    final now = tz.TZDateTime.now(tz.local);
    final fajrTime = tz.TZDateTime.from(fajrDateTime, tz.local);

    final wakeUpTime = fajrTime.subtract(
      const Duration(minutes: 10),
    );

    if (!wakeUpTime.isAfter(now)) return;

    final scheduleMode = await _getScheduleMode();

    const wakeUpDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'fajr_wakeup_reminders',
        'Fajr wake-up alarm',
        channelDescription: 'Wake-up reminder ten minutes before Fajr.',
        importance: Importance.max,
        priority: Priority.max,
        playSound: false,
      ),
    );

    await _notifications.zonedSchedule(
      id: _fajrWakeUpNotificationId(fajrDateTime),
      title: 'Time to wake up',
      body: 'Fajr is in 10 minutes. Start your day with discipline.',
      scheduledDate: wakeUpTime,
      notificationDetails: wakeUpDetails,
      androidScheduleMode: scheduleMode,
    );
  }

  Future<void> scheduleRoutineNotification({
    required int id,
    required String title,
    required String body,
    required DateTime dateTime,
  }) async {
    await initialize();

    final scheduledTime = tz.TZDateTime.from(dateTime, tz.local);
    final now = tz.TZDateTime.now(tz.local);

    if (!scheduledTime.isAfter(now)) return;

    final scheduleMode = await _getScheduleMode();

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'routine_reminders',
        'Work and training reminders',
        channelDescription: 'Reminders for work and training routines.',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );

    await _notifications.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledTime,
      notificationDetails: details,
      androidScheduleMode: scheduleMode,
    );
  }

  Future<void> _cancelNotificationRange(
    int start,
    int end,
  ) async {
    await initialize();

    final pending = await _notifications.pendingNotificationRequests();

    for (final notification in pending) {
      if (notification.id >= start && notification.id < end) {
        await _notifications.cancel(id: notification.id);
      }
    }
  }

  Future<void> cancelPrayerNotifications() async {
    await _cancelNotificationRange(
      prayerIdBase,
      trainingIdBase,
    );
  }

  Future<void> cancelTrainingNotifications() async {
    await _cancelNotificationRange(
      trainingIdBase,
      workIdBase,
    );
  }

  Future<void> cancelWorkNotifications() async {
    await _cancelNotificationRange(
      workIdBase,
      taskIdBase,
    );
  }

  Future<void> cancelTaskNotifications() async {
    await _cancelNotificationRange(
      taskIdBase,
      fajrWakeUpIdBase,
    );
  }

  Future<void> cancelFajrWakeUpNotifications() async {
    await _cancelNotificationRange(
      fajrWakeUpIdBase,
      fajrWakeUpIdBase + 1000000,
    );
  }

  Future<void> cancelAll() async {
    await initialize();
    await _notifications.cancelAll();
  }

  Future<void> showTestNotification() async {
    await initialize();

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'routine_reminders',
        'Work and training reminders',
        channelDescription: 'Reminders for your daily routines.',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );

    await _notifications.show(
      id: 100,
      title: 'DisciplineDay',
      body: 'Your notification system is ready.',
      notificationDetails: details,
    );
  }
}
