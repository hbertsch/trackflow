import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:medi_tracker/l10n/app_localizations_en.dart';
import 'package:medi_tracker/utils/time_utils.dart';

void main() {
  final l10n = AppLocalizationsEn();

  setUpAll(() async {
    await initializeDateFormatting('en');
    Intl.defaultLocale = 'en';
  });

  group('formatElapsed', () {
    test('returns placeholder when duration is null', () {
      expect(formatElapsed(null, l10n), l10n.timeNever);
    });

    test('formats sub-minute durations', () {
      expect(formatElapsed(const Duration(seconds: 45), l10n), '45s');
    });

    test('formats minute durations with seconds when needed', () {
      expect(formatElapsed(const Duration(minutes: 2, seconds: 15), l10n), '2m 15s');
      expect(formatElapsed(const Duration(minutes: 12), l10n), '12m');
    });

    test('formats hour durations', () {
      expect(formatElapsed(const Duration(hours: 3), l10n), '3h');
      expect(formatElapsed(const Duration(hours: 3, minutes: 20), l10n), '3h 20m');
    });

    test('formats day durations', () {
      expect(formatElapsed(const Duration(days: 2), l10n), '2d');
      expect(formatElapsed(const Duration(days: 2, hours: 5), l10n), '2d 5h');
    });
  });

  group('formatLastTimestamp', () {
    test('returns placeholder when timestamp is null', () {
      expect(formatLastTimestamp(null, l10n), l10n.timeNeverLogged);
    });

    test('identifies today correctly', () {
      final now = DateTime.now();
      final expected = l10n.timeLastToday(DateFormat('HH:mm').format(now));
      expect(formatLastTimestamp(now, l10n), expected);
    });

    test('identifies yesterday correctly', () {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final expected = l10n.timeLastYesterday(DateFormat('HH:mm').format(yesterday));
      expect(formatLastTimestamp(yesterday, l10n), expected);
    });

    test('formats older timestamps with date', () {
      final date = DateTime(2023, 5, 10, 9, 30);
      final expected = l10n.timeLastOn(DateFormat('MMM d • HH:mm').format(date));
      expect(formatLastTimestamp(date, l10n), expected);
    });
  });

  group('formatTargetInterval', () {
    test('returns day-based label when evenly divisible', () {
      expect(formatTargetInterval(const Duration(days: 1), l10n), l10n.intervalEveryDay);
      expect(formatTargetInterval(const Duration(days: 3), l10n), l10n.intervalEveryDays(3));
    });

    test('returns hour-based label when evenly divisible', () {
      expect(formatTargetInterval(const Duration(hours: 1), l10n), l10n.intervalEveryHour);
      expect(formatTargetInterval(const Duration(hours: 4), l10n), l10n.intervalEveryHours(4));
    });

    test('falls back to minutes', () {
      expect(formatTargetInterval(const Duration(minutes: 1), l10n), l10n.intervalEveryMinute);
      expect(formatTargetInterval(const Duration(minutes: 45), l10n), l10n.intervalEveryMinutes(45));
    });
  });
}
