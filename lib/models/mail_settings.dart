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

  Duration get interval {
    switch (this) {
      case MailSendFrequency.weekly:
        return const Duration(days: 7);
      case MailSendFrequency.monthly:
        return const Duration(days: 30);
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
    if (lastSentAt == null) return true;
    return now.difference(lastSentAt!).abs() >= frequency.interval;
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
    );
  }

}
