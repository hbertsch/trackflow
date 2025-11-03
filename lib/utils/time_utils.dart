import 'package:medi_tracker/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

String formatElapsed(Duration? duration, AppLocalizations l10n) {
  if (duration == null) {
    return l10n.timeNever;
  }
  if (duration.inSeconds < 60) {
    return '${duration.inSeconds}s';
  }
  if (duration.inMinutes < 60) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    if (minutes >= 10 || seconds == 0) {
      return '${minutes}m';
    }
    return '${minutes}m ${seconds}s';
  }
  if (duration.inHours < 48) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    if (minutes == 0) {
      return '${hours}h';
    }
    return '${hours}h ${minutes}m';
  }
  final days = duration.inDays;
  final hours = duration.inHours % 24;
  if (hours == 0) {
    return '${days}d';
  }
  return '${days}d ${hours}h';
}

String formatLastTimestamp(DateTime? timestamp, AppLocalizations l10n) {
  if (timestamp == null) {
    return l10n.timeNeverLogged;
  }
  final now = DateTime.now();
  final formatter = DateFormat('MMM d • HH:mm');
  if (timestamp.year == now.year &&
      timestamp.month == now.month &&
      timestamp.day == now.day) {
    final timeFormatter = DateFormat('HH:mm');
    return l10n.timeLastToday(timeFormatter.format(timestamp));
  }
  if (timestamp.year == now.year &&
      timestamp.month == now.month &&
      timestamp.day == now.day - 1) {
    final timeFormatter = DateFormat('HH:mm');
    return l10n.timeLastYesterday(timeFormatter.format(timestamp));
  }
  return l10n.timeLastOn(formatter.format(timestamp));
}

String formatTargetInterval(Duration duration, AppLocalizations l10n) {
  if (duration.inDays > 0 && duration.inDays * Duration.microsecondsPerDay == duration.inMicroseconds) {
    final days = duration.inDays;
    return days == 1 ? l10n.intervalEveryDay : l10n.intervalEveryDays(days);
  }
  if (duration.inHours > 0 && duration.inHours * Duration.microsecondsPerHour == duration.inMicroseconds) {
    final hours = duration.inHours;
    return hours == 1 ? l10n.intervalEveryHour : l10n.intervalEveryHours(hours);
  }
  final minutes = duration.inMinutes;
  return minutes == 1 ? l10n.intervalEveryMinute : l10n.intervalEveryMinutes(minutes);
}
