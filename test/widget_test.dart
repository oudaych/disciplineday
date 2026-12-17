
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:disciplineday/main.dart';

import 'package:disciplineday/providers/theme_provider.dart';
import 'package:disciplineday/providers/training_provider.dart';
import 'package:disciplineday/providers/work_provider.dart';
import 'package:disciplineday/providers/prayer_provider.dart';

void main() {
  testWidgets('DisciplineDay app starts', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => TrainingProvider()),
          ChangeNotifierProvider(create: (_) => WorkProvider()),
          ChangeNotifierProvider(create: (_) => PrayerProvider()),
        ],
        child: const DisciplineDayApp(
          enablePrayerRefresh: false,
        ),
      ),
    );

    await tester.pump();

    expect(find.text('DisciplineDay'), findsOneWidget);
    expect(find.text('Build your day.'), findsOneWidget);
    expect(find.text('Training'), findsAtLeastNWidgets(1));
    expect(find.text('Work'), findsAtLeastNWidgets(1));
  });
}
