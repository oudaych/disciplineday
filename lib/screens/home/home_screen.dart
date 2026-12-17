
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../providers/prayer_provider.dart';
import '../../providers/training_provider.dart';
import '../../providers/work_provider.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prayerProvider = context.watch<PrayerProvider>();
    final trainingProvider = context.watch<TrainingProvider>();
    final workProvider = context.watch<WorkProvider>();

    final today = DateTime.now();
    final todayName = DateFormat('EEEE').format(today);

    final todayTraining = trainingProvider.sessions.firstWhere(
      (session) => session.day == todayName,
    );

    final todaySchedule = workProvider.schedules.firstWhere(
      (schedule) => schedule.day == todayName,
    );

    final nextPrayer = _getNextPrayer(prayerProvider);

    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: _DisciplineLogo(size: 42),
        ),
        title: const Text(
          'DisciplineDay',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SettingsScreen(),
                ),
              );
            },
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Build your day.',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            DateFormat('EEEE, d MMMM yyyy').format(today),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),

          // Welcome back card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 27,
                  backgroundColor: colors.primary,
                  child: const Icon(
                    Icons.waving_hand_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome back, Ouday!',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Stay disciplined. Achieve more.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          _PrayerDashboardCard(
            isLoading: prayerProvider.isLoading,
            nextPrayer: nextPrayer,
            hasPrayerTimes: prayerProvider.prayerTimes != null,
          ),

          const SizedBox(height: 24),

          Text(
            'Your daily routine',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),

          _SummaryCard(
            icon: Icons.fitness_center,
            title: 'Training',
            subtitle: todayTraining.isRestDay
                ? 'Today is a rest day'
                : '${todayTraining.workoutName} • ${todayTraining.time}',
            detail:
                '${trainingProvider.completedCount} of '
                '${trainingProvider.workoutCount} weekly workouts completed',
            progress: trainingProvider.weeklyProgress,
            color: Colors.orange,
          ),

          const SizedBox(height: 12),

          _SummaryCard(
            icon: Icons.work_outline,
            title: 'Work',
            subtitle: todaySchedule.isWorkingDay
                ? '${todaySchedule.startTime} – ${todaySchedule.endTime}'
                : 'No working hours scheduled today',
            detail:
                '${workProvider.completedTasks} completed • '
                '${workProvider.pendingTasks} pending tasks',
            progress: workProvider.taskProgress,
            color: Colors.blue,
          ),

          const SizedBox(height: 24),

          Text(
            'A little reminder',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          Card(
            child: const ListTile(
              leading: CircleAvatar(
                child: Icon(Icons.bolt),
              ),
              title: Text(
                'Consistency over perfection.',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                'Make today count, one step at a time.',
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getNextPrayer(PrayerProvider provider) {
    final prayerTimes = provider.prayerTimes;

    if (prayerTimes == null) {
      return provider.isLoading
          ? 'Loading prayer times...'
          : 'Prayer times unavailable';
    }

    final now = DateTime.now();

    for (final prayer in PrayerProvider.prayerNames) {
      final time = prayerTimes.timings[prayer];

      if (time == null) continue;

      final parts = time.split(':');
      if (parts.length != 2) continue;

      final hour = int.tryParse(parts[0]);
      final minute = int.tryParse(parts[1]);

      if (hour == null || minute == null) continue;

      final prayerDate = DateTime(
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );

      if (prayerDate.isAfter(now)) {
        return '$prayer • $time';
      }
    }

    final fajrTime = prayerTimes.timings['Fajr'];

    return fajrTime == null
        ? 'No upcoming prayer'
        : 'Fajr tomorrow • $fajrTime';
  }
}

class _DisciplineLogo extends StatelessWidget {
  final double size;

  const _DisciplineLogo({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFF172B4D),
        borderRadius: BorderRadius.circular(size * 0.25),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            'D',
            style: TextStyle(
              color: const Color(0xFFE7B95C),
              fontSize: size * 0.72,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),
          Positioned(
            right: size * 0.08,
            bottom: size * 0.12,
            child: Icon(
              Icons.check_circle,
              color: const Color(0xFFE7B95C),
              size: size * 0.38,
            ),
          ),
        ],
      ),
    );
  }
}

class _PrayerDashboardCard extends StatelessWidget {
  final bool isLoading;
  final String nextPrayer;
  final bool hasPrayerTimes;

  const _PrayerDashboardCard({
    required this.isLoading,
    required this.nextPrayer,
    required this.hasPrayerTimes,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF059669),
            Color(0xFF047857),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.mosque_outlined,
            color: Colors.white,
            size: 30,
          ),
          const SizedBox(height: 18),
          const Text(
            'NEXT PRAYER',
            style: TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w600,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 10),
          if (isLoading)
            const SizedBox(
              height: 28,
              width: 28,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
          else
            Text(
              nextPrayer,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
          const SizedBox(height: 8),
          Text(
            hasPrayerTimes
                ? 'La Soukra, Tunisia'
                : 'Your prayer schedule will appear here.',
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String detail;
  final double progress;
  final Color color;

  const _SummaryCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.detail,
    required this.progress,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.withValues(alpha: 0.15),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              subtitle,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              detail,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0).toDouble(),
              minHeight: 7,
              borderRadius: BorderRadius.circular(10),
            ),
          ],
        ),
      ),
    );
  }
}
