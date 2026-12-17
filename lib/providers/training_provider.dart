
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/training_session.dart';
import '../services/notification_service.dart';

class TrainingProvider extends ChangeNotifier {
  static const String _storageKey = 'training_schedule';

  final List<String> _days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  late List<TrainingSession> _sessions;

  List<TrainingSession> get sessions => List.unmodifiable(_sessions);

  int get completedCount =>
      _sessions.where((session) => session.isCompleted).length;

  int get workoutCount =>
      _sessions.where((session) => !session.isRestDay).length;

  double get weeklyProgress =>
      workoutCount == 0 ? 0 : completedCount / workoutCount;

  TrainingProvider() {
    _sessions = _days
        .map((day) => TrainingSession(day: day))
        .toList();
  }

  Future<void> loadSchedule() async {
    final preferences = await SharedPreferences.getInstance();
    final savedData = preferences.getString(_storageKey);

    if (savedData != null) {
      final List<dynamic> decoded = jsonDecode(savedData) as List<dynamic>;

      final savedSessions = decoded
          .map(
            (item) => TrainingSession.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList();

      _sessions = _days.map((day) {
        return savedSessions.firstWhere(
          (session) => session.day == day,
          orElse: () => TrainingSession(day: day),
        );
      }).toList();
    }

    notifyListeners();

    await scheduleTrainingReminders();
  }

  Future<void> updateSession(TrainingSession updatedSession) async {
    final index = _sessions.indexWhere(
      (session) => session.day == updatedSession.day,
    );

    if (index == -1) return;

    _sessions[index] = updatedSession;

    await _save();
    notifyListeners();

    await scheduleTrainingReminders();
  }

  Future<void> toggleCompleted(TrainingSession session) async {
    if (session.isRestDay) return;

    await updateSession(
      session.copyWith(isCompleted: !session.isCompleted),
    );
  }

  Future<void> scheduleTrainingReminders({
    int days = 14,
  }) async {
    final notificationService = NotificationService.instance;

    try {
      await notificationService.cancelTrainingNotifications();

      final today = DateTime.now();

      for (int offset = 0; offset < days; offset++) {
        final date = DateTime(
          today.year,
          today.month,
          today.day + offset,
        );

        final dayName = _days[date.weekday - 1];

        final session = _sessions.firstWhere(
          (item) => item.day == dayName,
        );

        if (session.isRestDay || session.time.trim().isEmpty) {
          continue;
        }

        // A completed session skips today's reminder only.
        // The next occurrence of this weekday is still scheduled.
        if (offset == 0 && session.isCompleted) {
          continue;
        }

        final parts = session.time.split(':');

        if (parts.length != 2) continue;

        final hour = int.tryParse(parts[0]);
        final minute = int.tryParse(parts[1]);

        if (hour == null ||
            minute == null ||
            hour < 0 ||
            hour > 23 ||
            minute < 0 ||
            minute > 59) {
          continue;
        }

        final scheduledTime = DateTime(
          date.year,
          date.month,
          date.day,
          hour,
          minute,
        );

        final dayNumber = DateTime(
          date.year,
          date.month,
          date.day,
        ).difference(DateTime(1970, 1, 1)).inDays;

        await notificationService.scheduleRoutineNotification(
          id: NotificationService.trainingIdBase + dayNumber,
          title: 'Training time',
          body: session.workoutName.isEmpty
              ? 'Your scheduled training session starts now.'
              : 'Time for ${session.workoutName}.',
          dateTime: scheduledTime,
        );
      }
    } catch (e) {
      debugPrint('Training reminder scheduling failed: $e');
    }
  }

  Future<void> _save() async {
    final preferences = await SharedPreferences.getInstance();

    final encoded = jsonEncode(
      _sessions.map((session) => session.toJson()).toList(),
    );

    await preferences.setString(_storageKey, encoded);
  }
}
