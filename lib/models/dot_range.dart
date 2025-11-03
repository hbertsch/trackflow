import 'package:medi_tracker/l10n/app_localizations.dart';

enum DotRangeOption {
  week,
  month,
  year;

  String get shortLabel {
    switch (this) {
      case DotRangeOption.week:
        return '1w';
      case DotRangeOption.month:
        return '1m';
      case DotRangeOption.year:
        return '1y';
    }
  }

  static DotRangeOption fromStorage(String? value) {
    switch (value) {
      case 'week':
        return DotRangeOption.week;
      case 'month':
        return DotRangeOption.month;
      case 'year':
        return DotRangeOption.year;
      default:
        return DotRangeOption.month;
    }
  }
}

extension DotRangeOptionLocalization on DotRangeOption {
  String localizedLabel(AppLocalizations l10n) {
    switch (this) {
      case DotRangeOption.week:
        return l10n.settingsDotRangeWeek;
      case DotRangeOption.month:
        return l10n.settingsDotRangeMonth;
      case DotRangeOption.year:
        return l10n.settingsDotRangeYear;
    }
  }

  String localizedShortLabel(AppLocalizations l10n) {
    switch (this) {
      case DotRangeOption.week:
        return l10n.dotRangeShortWeek;
      case DotRangeOption.month:
        return l10n.dotRangeShortMonth;
      case DotRangeOption.year:
        return l10n.dotRangeShortYear;
    }
  }
}
