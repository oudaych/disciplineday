
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/prayer_provider.dart';

class SalahScreen extends StatefulWidget {
  const SalahScreen({super.key});

  @override
  State<SalahScreen> createState() => _SalahScreenState();
}

class _SalahScreenState extends State<SalahScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<PrayerProvider>().fetchPrayerTimes();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PrayerProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Salah'),
        actions: [
          IconButton(
            tooltip: 'Refresh prayer times',
            onPressed: provider.isLoading
                ? null
                : () => provider.fetchPrayerTimes(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: provider.fetchPrayerTimes,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Stay connected.',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            const Text('Your daily prayer schedule'),
            const SizedBox(height: 18),
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.location_on_outlined,
                  color: Color(0xFF10B981),
                ),
                title: const Text(
                  'La Soukra, Tunisia',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  provider.prayerTimes?.date ?? 'Prayer schedule',
                ),
              ),
            ),
            const SizedBox(height: 18),
            if (provider.isLoading)
              const Padding(
                padding: EdgeInsets.all(30),
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
            else if (provider.error != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.cloud_off_outlined,
                        size: 36,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        provider.error!,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () => provider.fetchPrayerTimes(),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
              )
            else if (provider.prayerTimes != null) ...[
              Text(
                'Prayer times',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              for (final prayer in PrayerProvider.prayerNames)
                _PrayerTimeCard(
                  name: prayer,
                  time: provider.prayerTimes!.timings[prayer] ?? '--:--',
                ),
            ],
            const SizedBox(height: 24),
            Text(
              'Prayer reminders',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Choose which prayers you want to receive reminders for.',
            ),
            const SizedBox(height: 12),
            for (final prayer in PrayerProvider.prayerNames)
              Card(
                child: SwitchListTile(
                  secondary: const Icon(Icons.notifications_outlined),
                  title: Text(
                    prayer,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text('Reminder preference'),
                  value: provider.reminders[prayer] ?? false,
                  onChanged: (enabled) {
                    provider.setReminder(prayer, enabled);
                  },
                ),
              ),
            const SizedBox(height: 12),
            const Text(
              'Reminder preferences are saved. Actual notification '
              'scheduling and Adhan playback will be configured in '
              'the next stage.',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrayerTimeCard extends StatelessWidget {
  final String name;
  final String time;

  const _PrayerTimeCard({
    required this.name,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: const CircleAvatar(
          child: Icon(Icons.mosque_outlined),
        ),
        title: Text(
          name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        trailing: Text(
          time,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ),
    );
  }
}
