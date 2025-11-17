import 'package:flutter_test/flutter_test.dart';

import 'package:medi_tracker/l10n/app_localizations_en.dart';
import 'package:medi_tracker/models/mail_settings.dart';

void main() {
  final l10n = AppLocalizationsEn();

  group('MailSendFrequency', () {
    test('localizedLabel returns expected strings', () {
      expect(MailSendFrequency.weekly.localizedLabel(l10n), l10n.mailFrequencyWeekly);
      expect(MailSendFrequency.monthly.localizedLabel(l10n), l10n.mailFrequencyMonthly);
    });

    test('interval values', () {
      // Weekly advances by 7 days
      final weekStart = DateTime(2024, 1, 1);
      expect(MailSendFrequency.weekly.nextScheduled(weekStart), DateTime(2024, 1, 8));

      // Monthly advances by one calendar month, preserving day when possible
      // Jan 15 -> Feb 15
      final jan15 = DateTime(2023, 1, 15);
      expect(MailSendFrequency.monthly.nextScheduled(jan15), DateTime(2023, 2, 15));

      // Jan 31 -> Feb 28 (non-leap year)
      final jan31_2023 = DateTime(2023, 1, 31);
      expect(MailSendFrequency.monthly.nextScheduled(jan31_2023), DateTime(2023, 2, 28));

      // Jan 31 -> Feb 29 (leap year)
      final jan31_2024 = DateTime(2024, 1, 31);
      expect(MailSendFrequency.monthly.nextScheduled(jan31_2024), DateTime(2024, 2, 29));
    });

    test('mailSendFrequencyFromName handles variations', () {
      expect(mailSendFrequencyFromName('weekly'), MailSendFrequency.weekly);
      expect(mailSendFrequencyFromName('MONTHLY'), MailSendFrequency.monthly);
      expect(mailSendFrequencyFromName(null), MailSendFrequency.weekly);
      expect(mailSendFrequencyFromName('unknown', fallback: MailSendFrequency.monthly),
          MailSendFrequency.monthly);
    });
  });

  group('MailSettings', () {
    MailSettings buildBase({DateTime? lastSent, DateTime? nextSend}) => MailSettings(
          smtpHost: 'smtp.example.com',
          smtpPort: 587,
          useTls: true,
          username: 'user',
          password: 'pass',
          fromAddress: 'from@example.com',
          toAddress: 'to@example.com',
          autoSendEnabled: true,
          frequency: MailSendFrequency.weekly,
          lastSentAt: lastSent,
          nextMailSendAt: nextSend,
        );

    test('hasCredentials && canSchedule reflect configuration', () {
      final settings = buildBase();
      expect(settings.hasCredentials, isTrue);
      expect(settings.canSchedule, isTrue);

      final missing = settings.copyWith(fromAddress: '');
      expect(missing.hasCredentials, isFalse);
      expect(missing.canSchedule, isFalse);
    });

    test('isDue respects scheduled timestamps first', () {
      final now = DateTime(2024, 1, 1, 12);
      final due = buildBase(nextSend: now.subtract(const Duration(minutes: 5)));
      expect(due.isDue(now), isTrue);

      final notYet = buildBase(nextSend: now.add(const Duration(minutes: 10)));
      expect(notYet.isDue(now), isFalse);

      final fallback = buildBase(lastSent: now.subtract(const Duration(days: 8)), nextSend: null);
      expect(fallback.isDue(now), isTrue);
    });

    test('copyWith supports clearing lastSentAt', () {
      final base = buildBase(lastSent: DateTime(2024, 1, 1));
      final updated = base.copyWith(clearLastSentAt: true);
      expect(updated.lastSentAt, isNull);

      final changed = base.copyWith(smtpHost: 'smtp.other.com', autoSendEnabled: false);
      expect(changed.smtpHost, 'smtp.other.com');
      expect(changed.autoSendEnabled, isFalse);
      expect(changed.lastSentAt, base.lastSentAt);
    });

    test('json round-trip preserves values', () {
      final original = buildBase(
        lastSent: DateTime.utc(2024, 6, 10, 8, 0),
        nextSend: DateTime.utc(2024, 6, 17, 8, 0),
      );
      final restored = MailSettings.fromJson(original.toJson());

      expect(restored.smtpHost, original.smtpHost);
      expect(restored.smtpPort, original.smtpPort);
      expect(restored.useTls, original.useTls);
      expect(restored.username, original.username);
      expect(restored.password, original.password);
      expect(restored.fromAddress, original.fromAddress);
      expect(restored.toAddress, original.toAddress);
      expect(restored.autoSendEnabled, original.autoSendEnabled);
      expect(restored.frequency, original.frequency);
      expect(restored.lastSentAt, original.lastSentAt);
      expect(restored.nextMailSendAt, original.nextMailSendAt);
    });
  });
}
