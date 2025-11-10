import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:medi_tracker/widgets/log_count_chart.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LogCountChart', () {
    testWidgets('shows placeholder when there are no logs', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: LogCountChart(
              logDates: [],
              barColor: Colors.red,
            ),
          ),
        ),
      );

      expect(find.text('Log at least two entries to see spacing over time.'), findsOneWidget);
    });

    testWidgets('renders bars for log counts', (tester) async {
      final now = DateTime(2025, 11, 10);
      final logs = [
        now,
        now.subtract(const Duration(hours: 1)),
        now.subtract(const Duration(days: 1)),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LogCountChart(
              logDates: logs,
              barColor: Colors.blue,
            ),
          ),
        ),
      );

      expect(find.byType(BarChart), findsOneWidget);
    });

    testWidgets('shows exactly 14 bars max', (tester) async {
      final now = DateTime(2025, 11, 10);
      final logs = List.generate(20, (i) => now.subtract(Duration(days: i)));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LogCountChart(
              logDates: logs,
              barColor: Colors.green,
            ),
          ),
        ),
      );

      final chart = tester.widget<BarChart>(find.byType(BarChart));
      expect(chart.data.barGroups.length, 14);
    });
  });
}
