
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/theme_provider.dart';
import '../../providers/prayer_provider.dart';
import '../../services/notification_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with WidgetsBindingObserver {
  bool _notificationsAllowed = false;
  bool _exactAlarmsAllowed = false;
  bool _checking = true;
  bool _requesting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshPermissions();
    }
  }

  Future<void> _refreshPermissions() async {
    try {
      final service = NotificationService.instance;
      final notifications = await service.requestPermissionsStatus();
      final exact = await service.canScheduleExactAlarms();

      if (!mounted) return;

      setState(() {
        _notificationsAllowed = notifications;
        _exactAlarmsAllowed = exact;
        _checking = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _checking = false);
    }
  }

  Future<void> _requestNotifications() async {
    setState(() => _requesting = true);

    try {
      await NotificationService.instance.requestPermissions();
      await _refreshPermissions();

      if (mounted && _notificationsAllowed) {
        await context.read<PrayerProvider>().scheduleUpcomingReminders();
      }
    } finally {
      if (mounted) setState(() => _requesting = false);
    }
  }

  Future<void> _requestExactAlarms() async {
    setState(() => _requesting = true);

    try {
      await NotificationService.instance.requestExactAlarmPermission();
      await _refreshPermissions();

      if (mounted && _exactAlarmsAllowed) {
        await context.read<PrayerProvider>().scheduleUpcomingReminders();
      }
    } finally {
      if (mounted) setState(() => _requesting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeProvider = context.watch<ThemeProvider>();
    final prayerProvider = context.watch<PrayerProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Appearance',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                RadioListTile<ThemeMode>(
                  title: const Text('System default'),
                  value: ThemeMode.system,
                  groupValue: themeProvider.themeMode,
                  onChanged: (value) {
                    if (value != null) {
                      themeProvider.setTheme(value);
                    }
                  },
                ),
                RadioListTile<ThemeMode>(
                  title: const Text('Light'),
                  value: ThemeMode.light,
                  groupValue: themeProvider.themeMode,
                  onChanged: (value) {
                    if (value != null) {
                      themeProvider.setTheme(value);
                    }
                  },
                ),
                RadioListTile<ThemeMode>(
                  title: const Text('Dark'),
                  value: ThemeMode.dark,
                  groupValue: themeProvider.themeMode,
                  onChanged: (value) {
                    if (value != null) {
                      themeProvider.setTheme(value);
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Prayer reminders',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Fajr wake-up alarm'),
                  subtitle: const Text(
                    'Wake up 10 minutes before Fajr.',
                  ),
                  value: prayerProvider.wakeUpEnabled,
                  onChanged: (value) {
                    prayerProvider.setWakeUpEnabled(value);
                  },
                ),
                const Divider(height: 1),
                for (final prayer in PrayerProvider.prayerNames)
                  SwitchListTile(
                    title: Text('$prayer reminder'),
                    subtitle: Text(
                      prayer == 'Fajr'
                          ? 'Reminder 5 minutes before and at Fajr.'
                          : 'Reminder 5 minutes before and at $prayer.',
                    ),
                    value: prayerProvider.reminders[prayer] ?? true,
                    onChanged: (value) {
                      prayerProvider.setReminder(prayer, value);
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Notification permissions',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.notifications_active_outlined),
                  title: const Text('Notifications'),
                  subtitle: Text(
                    _checking
                        ? 'Checking permission...'
                        : _notificationsAllowed
                            ? 'Allowed'
                            : 'Not allowed',
                  ),
                  trailing: _notificationsAllowed
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : const Icon(Icons.warning_amber, color: Colors.orange),
                ),
                if (!_notificationsAllowed)
                  ListTile(
                    title: const Text('Allow notifications'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: _requesting ? null : _requestNotifications,
                  ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.alarm),
                  title: const Text('Exact alarms'),
                  subtitle: Text(
                    _checking
                        ? 'Checking permission...'
                        : _exactAlarmsAllowed
                            ? 'Allowed'
                            : 'Permission needed for precise alerts',
                  ),
                  trailing: _exactAlarmsAllowed
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : const Icon(Icons.warning_amber, color: Colors.orange),
                ),
                if (!_exactAlarmsAllowed)
                  ListTile(
                    title: const Text('Allow exact alarms'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: _requesting ? null : _requestExactAlarms,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: ListTile(
              leading: const Icon(Icons.location_on_outlined),
              title: const Text('Prayer location'),
              subtitle: const Text('La Soukra, Tunisia'),
            ),
          ),
          Card(
            child: const ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('About DisciplineDay'),
              subtitle: Text('Build discipline, one day at a time.'),
            ),
          ),
        ],
      ),
    );
  }
}
