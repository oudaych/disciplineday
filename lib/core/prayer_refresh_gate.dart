
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/prayer_provider.dart';

class PrayerRefreshGate extends StatefulWidget {
  final Widget child;

  const PrayerRefreshGate({
    super.key,
    required this.child,
  });

  @override
  State<PrayerRefreshGate> createState() => _PrayerRefreshGateState();
}

class _PrayerRefreshGateState extends State<PrayerRefreshGate>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<PrayerProvider>().scheduleUpcomingReminders();
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
