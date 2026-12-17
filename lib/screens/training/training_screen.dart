
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/training_session.dart';
import '../../providers/training_provider.dart';

class TrainingScreen extends StatelessWidget {
  const TrainingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TrainingProvider>();
    final sessions = provider.sessions;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Training'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Your training plan',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          const Text('Build consistency, one session at a time.'),
          const SizedBox(height: 22),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Weekly progress',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: provider.weeklyProgress,
                    minHeight: 9,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${provider.completedCount} of ${provider.workoutCount} workouts completed',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          for (final session in sessions)
            _SessionCard(session: session),
        ],
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  final TrainingSession session;

  const _SessionCard({required this.session});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TrainingProvider>();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        leading: CircleAvatar(
          child: Icon(
            session.isRestDay
                ? Icons.self_improvement
                : Icons.fitness_center,
          ),
        ),
        title: Text(
          session.day,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          session.isRestDay
              ? 'Rest day'
              : '${session.workoutName} • ${session.time}',
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') {
              _showEditDialog(context, session);
            } else if (value == 'complete') {
              provider.toggleCompleted(session);
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: Text('Edit schedule'),
            ),
            if (!session.isRestDay)
              PopupMenuItem(
                value: 'complete',
                child: Text(
                  session.isCompleted
                      ? 'Mark as not completed'
                      : 'Mark as completed',
                ),
              ),
          ],
        ),
        leadingAndTrailingTextStyle: TextStyle(
          color: session.isCompleted ? Colors.green : null,
        ),
      ),
    );
  }

  void _showEditDialog(BuildContext context, TrainingSession session) {
    final nameController = TextEditingController(
      text: session.workoutName,
    );
    String selectedTime = session.time.isEmpty ? '18:00' : session.time;
    bool isRestDay = session.isRestDay;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Edit ${session.day}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Rest day'),
                    value: isRestDay,
                    onChanged: (value) {
                      setDialogState(() {
                        isRestDay = value;
                      });
                    },
                  ),
                  if (!isRestDay) ...[
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Workout name',
                        hintText: 'Example: Upper body',
                      ),
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Workout time'),
                      subtitle: Text(selectedTime),
                      trailing: const Icon(Icons.access_time),
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay(
                            hour: int.parse(selectedTime.split(':')[0]),
                            minute: int.parse(selectedTime.split(':')[1]),
                          ),
                        );

                        if (picked != null) {
                          setDialogState(() {
                            selectedTime =
                                '${picked.hour.toString().padLeft(2, '0')}:'
                                '${picked.minute.toString().padLeft(2, '0')}';
                          });
                        }
                      },
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    final updated = session.copyWith(
                      workoutName: isRestDay ? '' : nameController.text.trim(),
                      time: isRestDay ? '' : selectedTime,
                      isRestDay: isRestDay,
                      isCompleted: false,
                    );

                    await context
                        .read<TrainingProvider>()
                        .updateSession(updated);

                    if (dialogContext.mounted) {
                      Navigator.pop(dialogContext);
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    ).then((_) => nameController.dispose());
  }
}
