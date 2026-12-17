
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/work_task.dart';
import '../../models/work_schedule.dart';
import '../../providers/work_provider.dart';

class WorkScreen extends StatelessWidget {
  const WorkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WorkProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Work'),
        actions: [
          IconButton(
            tooltip: 'Working hours',
            onPressed: () => _openSchedule(context),
            icon: const Icon(Icons.schedule_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddTaskDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Add task'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
        children: [
          Text(
            'Stay productive.',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          const Text('Organize your work around your own schedule.'),
          const SizedBox(height: 22),
          _ProgressCard(provider: provider),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'My tasks',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Text('${provider.pendingTasks} pending'),
            ],
          ),
          const SizedBox(height: 12),
          if (provider.tasks.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(Icons.task_alt, size: 38),
                    SizedBox(height: 12),
                    Text(
                      'No tasks yet',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 6),
                    Text('Add your first task to organize your day.'),
                  ],
                ),
              ),
            )
          else
            for (final task in provider.tasks)
              _TaskCard(task: task),
          const SizedBox(height: 24),
          Text(
            'Working hours',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.calendar_month_outlined),
              title: const Text('Weekly schedule'),
              subtitle: const Text('Configure different hours for each day'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _openSchedule(context),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddTaskDialog(BuildContext context) {
    final titleController = TextEditingController();
    final deadlineController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('New task'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Task title',
                  hintText: 'Example: Finish project report',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: deadlineController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Deadline (optional)',
                  hintText: 'Choose date and time',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                onTap: () async {
                  final date = await showDatePicker(
                    context: dialogContext,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(
                      const Duration(days: 365 * 3),
                    ),
                    initialDate: DateTime.now(),
                  );

                  if (date == null || !dialogContext.mounted) return;

                  final time = await showTimePicker(
                    context: dialogContext,
                    initialTime: TimeOfDay.now(),
                  );

                  if (time == null) return;

                  final dateText =
                      '${date.day.toString().padLeft(2, '0')}/'
                      '${date.month.toString().padLeft(2, '0')}/'
                      '${date.year}';

                  final timeText =
                      '${time.hour.toString().padLeft(2, '0')}:'
                      '${time.minute.toString().padLeft(2, '0')}';

                  deadlineController.text = '$dateText at $timeText';
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (titleController.text.trim().isEmpty) return;

                await context.read<WorkProvider>().addTask(
                      titleController.text,
                      deadlineController.text,
                    );

                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    ).then((_) {
      titleController.dispose();
      deadlineController.dispose();
    });
  }

  void _openSchedule(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const WorkScheduleScreen(),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final WorkProvider provider;

  const _ProgressCard({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Daily task progress',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            LinearProgressIndicator(
              value: provider.taskProgress,
              minHeight: 9,
              borderRadius: BorderRadius.circular(10),
            ),
            const SizedBox(height: 12),
            Text(
              '${provider.completedTasks} completed • '
              '${provider.pendingTasks} pending',
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final WorkTask task;

  const _TaskCard({required this.task});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<WorkProvider>();

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Checkbox(
          value: task.isCompleted,
          onChanged: (_) => provider.toggleTask(task),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: task.isCompleted
                ? TextDecoration.lineThrough
                : TextDecoration.none,
          ),
        ),
        subtitle: task.deadline.isEmpty
            ? const Text('No deadline')
            : Text(task.deadline),
        trailing: IconButton(
          tooltip: 'Delete task',
          icon: const Icon(Icons.delete_outline),
          onPressed: () => provider.deleteTask(task.id),
        ),
      ),
    );
  }
}

class WorkScheduleScreen extends StatelessWidget {
  const WorkScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WorkProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Working hours'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Your weekly schedule',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          const Text('Enable the days you work and choose your hours.'),
          const SizedBox(height: 18),
          for (final schedule in provider.schedules)
            _ScheduleCard(schedule: schedule),
        ],
      ),
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  final WorkSchedule schedule;

  const _ScheduleCard({required this.schedule});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<WorkProvider>();

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                schedule.day,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                schedule.isWorkingDay
                    ? '${schedule.startTime} – ${schedule.endTime}'
                    : 'Day off',
              ),
              value: schedule.isWorkingDay,
              onChanged: (value) {
                provider.updateSchedule(
                  schedule.copyWith(isWorkingDay: value),
                );
              },
            ),
            if (schedule.isWorkingDay)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _chooseTime(
                        context,
                        provider,
                        schedule,
                        true,
                      ),
                      icon: const Icon(Icons.login),
                      label: Text(schedule.startTime),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _chooseTime(
                        context,
                        provider,
                        schedule,
                        false,
                      ),
                      icon: const Icon(Icons.logout),
                      label: Text(schedule.endTime),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _chooseTime(
    BuildContext context,
    WorkProvider provider,
    WorkSchedule schedule,
    bool isStart,
  ) async {
    final current = isStart ? schedule.startTime : schedule.endTime;
    final parts = current.split(':');

    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      ),
    );

    if (picked == null) return;

    final selected =
        '${picked.hour.toString().padLeft(2, '0')}:'
        '${picked.minute.toString().padLeft(2, '0')}';

    final updated = schedule.copyWith(
      startTime: isStart ? selected : null,
      endTime: isStart ? null : selected,
    );

    await provider.updateSchedule(updated);
  }
}
