
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_shell.dart';
import 'core/theme/app_theme.dart';
import 'services/notification_service.dart';
import 'providers/theme_provider.dart';
import 'providers/training_provider.dart';
import 'providers/work_provider.dart';
import 'providers/prayer_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final themeProvider = ThemeProvider();
  await themeProvider.loadTheme();

  final trainingProvider = TrainingProvider();
  await trainingProvider.loadSchedule();

  final workProvider = WorkProvider();
  await workProvider.loadData();

  final prayerProvider = PrayerProvider();
  await prayerProvider.loadPreferences();

  await NotificationService.instance.initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: trainingProvider),
        ChangeNotifierProvider.value(value: workProvider),
        ChangeNotifierProvider.value(value: prayerProvider),
      ],
      child: const DisciplineDayApp(),
    ),
  );
}

class DisciplineDayApp extends StatefulWidget {
  final bool enablePrayerRefresh;

  const DisciplineDayApp({
    super.key,
    this.enablePrayerRefresh = true,
  });

  @override
  State<DisciplineDayApp> createState() => _DisciplineDayAppState();
}

class _DisciplineDayAppState extends State<DisciplineDayApp>
    with WidgetsBindingObserver {
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();

    if (widget.enablePrayerRefresh) {
      WidgetsBinding.instance.addObserver(this);

      WidgetsBinding.instance.addPostFrameCallback((_) {
        _refreshPrayerSchedule();
      });
    }
  }

  @override
  void dispose() {
    if (widget.enablePrayerRefresh) {
      WidgetsBinding.instance.removeObserver(this);
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (widget.enablePrayerRefresh &&
        state == AppLifecycleState.resumed) {
      _refreshPrayerSchedule();
    }
  }

  Future<void> _refreshPrayerSchedule() async {
    if (_refreshing || !mounted || !widget.enablePrayerRefresh) return;

    _refreshing = true;
    try {
      await context.read<PrayerProvider>().scheduleUpcomingReminders(
            days: 7,
          );
    } catch (e) {
      debugPrint('Prayer schedule refresh failed: $e');
    } finally {
      _refreshing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'DisciplineDay',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.themeMode,
          home: const AppShell(),
        );
      },
    );
  }
}
