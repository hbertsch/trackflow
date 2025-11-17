import 'package:medi_tracker/l10n/app_localizations.dart';

enum MailSendFrequency {
  weekly,
  monthly,
}

extension MailSendFrequencyLabel on MailSendFrequency {
  String localizedLabel(AppLocalizations l10n) {
    switch (this) {
      case MailSendFrequency.weekly:
        return l10n.mailFrequencyWeekly;
      case MailSendFrequency.monthly:
        return l10n.mailFrequencyMonthly;
    }
  }

  /// Compute the next scheduled send time after [from].
  ///
  /// - Weekly: adds 7 days.
  /// - Monthly: adds one calendar month, preserving the day where possible.
  ///   If the next month doesn't have the same day (e.g. Jan 31 -> Feb), the
  ///   resulting date will be the last day of the next month.
  DateTime nextScheduled(DateTime from) {
    switch (this) {
      case MailSendFrequency.weekly:
        return from.add(const Duration(days: 7));
      case MailSendFrequency.monthly:
        // Calculate target month/year
        final targetMonthIndex = from.month + 1;
        final targetYear = from.year + ((targetMonthIndex - 1) ~/ 12);
        final targetMonth = ((targetMonthIndex - 1) % 12) + 1;

        // Determine last day of target month
        final lastDayOfTargetMonth = DateTime(targetYear, targetMonth + 1, 0).day;

        final day = from.day <= lastDayOfTargetMonth ? from.day : lastDayOfTargetMonth;

        return DateTime(
          targetYear,
          targetMonth,
          day,
          from.hour,
          from.minute,
          from.second,
          from.millisecond,
          from.microsecond,
        );
    }
  }
}

MailSendFrequency mailSendFrequencyFromName(String? name, {MailSendFrequency fallback = MailSendFrequency.weekly}) {
  if (name == null) return fallback;
  final normalized = name.toLowerCase();
  for (final value in MailSendFrequency.values) {
    if (value.name == normalized) {
      return value;
    }
  }
  return fallback;
}

class MailSettings {
  const MailSettings({
    required this.smtpHost,
    required this.smtpPort,
    required this.useTls,
    required this.username,
    required this.password,
    required this.fromAddress,
    required this.toAddress,
    required this.autoSendEnabled,
    required this.frequency,
    this.lastSentAt,
    this.nextMailSendAt,
  });

  final String smtpHost;
  final int smtpPort;
  final bool useTls;
  final String username;
  final String password;
  final String fromAddress;
  final String toAddress;
  final bool autoSendEnabled;
  final MailSendFrequency frequency;
  final DateTime? lastSentAt;
  final DateTime? nextMailSendAt;

  MailSettings copyWith({
    String? smtpHost,
    int? smtpPort,
    bool? useTls,
    String? username,
    String? password,
    String? fromAddress,
    String? toAddress,
    bool? autoSendEnabled,
    MailSendFrequency? frequency,
    DateTime? lastSentAt,
    bool clearLastSentAt = false,
    DateTime? nextMailSendAt,
    bool clearNextMailSendAt = false,
  }) {
    return MailSettings(
      smtpHost: smtpHost ?? this.smtpHost,
      smtpPort: smtpPort ?? this.smtpPort,
      useTls: useTls ?? this.useTls,
      username: username ?? this.username,
      password: password ?? this.password,
      fromAddress: fromAddress ?? this.fromAddress,
      toAddress: toAddress ?? this.toAddress,
      autoSendEnabled: autoSendEnabled ?? this.autoSendEnabled,
      frequency: frequency ?? this.frequency,
      lastSentAt: clearLastSentAt ? null : (lastSentAt ?? this.lastSentAt),
      nextMailSendAt: clearNextMailSendAt ? null : (nextMailSendAt ?? this.nextMailSendAt),
    );
  }

  bool get hasCredentials =>
      smtpHost.trim().isNotEmpty &&
      smtpPort > 0 &&
      fromAddress.trim().isNotEmpty &&
      toAddress.trim().isNotEmpty;

  bool get canSchedule => autoSendEnabled && hasCredentials;

  bool isDue(DateTime now) {
    if (!canSchedule) return false;
    if (nextMailSendAt != null) {
      return now.isAtSameMomentAs(nextMailSendAt!) || now.isAfter(nextMailSendAt!);
    }
    if (lastSentAt == null) return true;
    final next = frequency.nextScheduled(lastSentAt!);
    return now.isAtSameMomentAs(next) || now.isAfter(next);
  }

  Map<String, dynamic> toJson() {
    return {
      'smtpHost': smtpHost,
      'smtpPort': smtpPort,
      'useTls': useTls,
      'username': username,
      'password': password,
      'fromAddress': fromAddress,
      'toAddress': toAddress,
      'autoSendEnabled': autoSendEnabled,
      'frequency': frequency.name,
      'lastSentAt': lastSentAt?.toIso8601String(),
      'nextMailSendAt': nextMailSendAt?.toIso8601String(),
    };
  }

  factory MailSettings.fromJson(Map<String, dynamic> json) {
    return MailSettings(
      smtpHost: (json['smtpHost'] as String? ?? '').trim(),
      smtpPort: (json['smtpPort'] as num?)?.toInt() ?? 587,
      useTls: json['useTls'] as bool? ?? true,
      username: json['username'] as String? ?? '',
      password: json['password'] as String? ?? '',
      fromAddress: (json['fromAddress'] as String? ?? '').trim(),
      toAddress: (json['toAddress'] as String? ?? '').trim(),
      autoSendEnabled: json['autoSendEnabled'] as bool? ?? false,
      frequency: mailSendFrequencyFromName(json['frequency'] as String?),
      lastSentAt: json['lastSentAt'] != null
          ? DateTime.tryParse(json['lastSentAt'] as String)
          : null,
      nextMailSendAt: json['nextMailSendAt'] != null
          ? DateTime.tryParse(json['nextMailSendAt'] as String)
          : null,
    );
  }

}
