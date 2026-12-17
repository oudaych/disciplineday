
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/work_task.dart';
import '../models/work_schedule.dart';
import '../services/notification_service.dart';

class WorkProvider extends ChangeNotifier {
  static const String _tasksKey = 'work_tasks';
  static const String _scheduleKey = 'work_schedule';

  final List<String> _days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  List<WorkTask> _tasks = [];
  late List<WorkSchedule> _schedules;

  List<WorkTask> get tasks => List.unmodifiable(_tasks);
  List<WorkSchedule> get schedules => List.unmodifiable(_schedules);

  int get completedTasks =>
      _tasks.where((task) => task.isCompleted).length;

  int get pendingTasks =>
      _tasks.where((task) => !task.isCompleted).length;

  double get taskProgress =>
      _tasks.isEmpty ? 0 : completedTasks / _tasks.length;

  WorkProvider() {
    _schedules = _days
        .map((day) => WorkSchedule(day: day))
        .toList();
  }

  Future<void> loadData() async {
    final preferences = await SharedPreferences.getInstance();

    final savedTasks = preferences.getString(_tasksKey);

    if (savedTasks != null) {
      final List<dynamic> decoded = jsonDecode(savedTasks) as List<dynamic>;

      _tasks = decoded
          .map((item) => WorkTask.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    final savedSchedule = preferences.getString(_scheduleKey);

    if (savedSchedule != null) {
      final List<dynamic> decoded =
          jsonDecode(savedSchedule) as List<dynamic>;

      final savedSchedules = decoded
          .map((item) => WorkSchedule.fromJson(
                item as Map<String, dynamic>,
              ))
          .toList();

      _schedules = _days.map((day) {
        return savedSchedules.firstWhere(
          (schedule) => schedule.day == day,
          orElse: () => WorkSchedule(day: day),
        );
      }).toList();
    }

    notifyListeners();

    await scheduleWorkReminders();
    await scheduleTaskReminders();
  }

  Future<void> addTask(String title, String deadline) async {
    final cleanTitle = title.trim();

    if (cleanTitle.isEmpty) return;

    final task = WorkTask(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: cleanTitle,
      deadline: deadline,
    );

    _tasks.add(task);

    await _saveTasks();
    notifyListeners();

    await scheduleTaskReminders();
  }

  Future<void> toggleTask(WorkTask task) async {
    final index = _tasks.indexWhere((item) => item.id == task.id);

    if (index == -1) return;

    _tasks[index] = task.copyWith(
      isCompleted: !task.isCompleted,
    );

    await _saveTasks();
    notifyListeners();

    await scheduleTaskReminders();
  }

  Future<void> deleteTask(String id) async {
    _tasks.removeWhere((task) => task.id == id);

    await _saveTasks();
    notifyListeners();

    await scheduleTaskReminders();
  }

  Future<void> updateSchedule(WorkSchedule updated) async {
    final index = _schedules.indexWhere(
      (schedule) => schedule.day == updated.day,
    );

    if (index == -1) return;

    _schedules[index] = updated;

    await _saveSchedule();
    notifyListeners();

    await scheduleWorkReminders();
  }

  Future<void> scheduleWorkReminders({
    int days = 14,
  }) async {
    final notificationService = NotificationService.instance;

    try {
      await notificationService.cancelWorkNotifications();

      final today = DateTime.now();

      for (int offset = 0; offset < days; offset++) {
        final date = DateTime(
          today.year,
          today.month,
          today.day + offset,
        );

        final dayName = _days[date.weekday - 1];

        final schedule = _schedules.firstWhere(
          (item) => item.day == dayName,
        );

        if (!schedule.isWorkingDay) continue;

        final dayNumber = DateTime(
          date.year,
          date.month,
          date.day,
        ).difference(DateTime(1970, 1, 1)).inDays;

        final startTime = _parseTime(schedule.startTime);
        final endTime = _parseTime(schedule.endTime);

        if (startTime != null) {
          await notificationService.scheduleRoutineNotification(
            id: NotificationService.workIdBase + (dayNumber * 2),
            title: 'Workday starting',
            body: 'Your scheduled workday is starting. Stay focused!',
            dateTime: DateTime(
              date.year,
              date.month,
              date.day,
              startTime.$1,
              startTime.$2,
            ),
          );
        }

        if (endTime != null) {
          await notificationService.scheduleRoutineNotification(
            id: NotificationService.workIdBase + (dayNumber * 2) + 1,
            title: 'Workday ending',
            body: 'Your scheduled workday is finished. Time to review your progress.',
            dateTime: DateTime(
              date.year,
              date.month,
              date.day,
              endTime.$1,
              endTime.$2,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Work reminder scheduling failed: $e');
    }
  }

  Future<void> scheduleTaskReminders() async {
    final notificationService = NotificationService.instance;

    try {
      await notificationService.cancelTaskNotifications();

      for (final task in _tasks) {
        if (task.isCompleted || task.deadline.trim().isEmpty) {
          continue;
        }

        final deadline = _parseDeadline(task.deadline);

        if (deadline == null || !deadline.isAfter(DateTime.now())) {
          continue;
        }

        final taskNumber = int.tryParse(task.id);

        if (taskNumber == null) continue;

        final notificationId =
            NotificationService.taskIdBase +
            (taskNumber % 1000000);

        await notificationService.scheduleRoutineNotification(
          id: notificationId,
          title: 'Task deadline',
          body: 'Deadline for: ${task.title}',
          dateTime: deadline,
        );
      }
    } catch (e) {
      debugPrint('Task reminder scheduling failed: $e');
    }
  }

  (int, int)? _parseTime(String value) {
    final parts = value.split(':');

    if (parts.length != 2) return null;

    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);

    if (hour == null ||
        minute == null ||
        hour < 0 ||
        hour > 23 ||
        minute < 0 ||
        minute > 59) {
      return null;
    }

    return (hour, minute);
  }

  DateTime? _parseDeadline(String value) {
    try {
      final parts = value.split(' at ');

      if (parts.length != 2) return null;

      final dateParts = parts[0].split('/');
      final timeParts = parts[1].split(':');

      if (dateParts.length != 3 || timeParts.length != 2) {
        return null;
      }

      final day = int.parse(dateParts[0]);
      final month = int.parse(dateParts[1]);
      final year = int.parse(dateParts[2]);

      final hour = int.parse(timeParts[0]);
      final minute = int.parse(timeParts[1]);

      final result = DateTime(
        year,
        month,
        day,
        hour,
        minute,
      );

      if (result.year != year ||
          result.month != month ||
          result.day != day ||
          result.hour != hour ||
          result.minute != minute) {
        return null;
      }

      return result;
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveTasks() async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.setString(
      _tasksKey,
      jsonEncode(_tasks.map((task) => task.toJson()).toList()),
    );
  }

  Future<void> _saveSchedule() async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.setString(
      _scheduleKey,
      jsonEncode(_schedules.map((day) => day.toJson()).toList()),
    );
  }
}
