import 'package:intl/intl.dart';

String formatElapsed(Duration? duration) {
  if (duration == null) {
    return 'Never';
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

String formatLastTimestamp(DateTime? timestamp) {
  if (timestamp == null) {
    return 'Never logged';
  }
  final now = DateTime.now();
  final formatter = DateFormat('MMM d • HH:mm');
  if (timestamp.year == now.year &&
      timestamp.month == now.month &&
      timestamp.day == now.day) {
    final timeFormatter = DateFormat('HH:mm');
    return 'Last: Today ${timeFormatter.format(timestamp)}';
  }
  if (timestamp.year == now.year &&
      timestamp.month == now.month &&
      timestamp.day == now.day - 1) {
    final timeFormatter = DateFormat('HH:mm');
    return 'Last: Yesterday ${timeFormatter.format(timestamp)}';
  }
  return 'Last: ${formatter.format(timestamp)}';
}
