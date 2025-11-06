import 'package:flutter_test/flutter_test.dart';

import 'package:medi_tracker/l10n/app_localizations_en.dart';
import 'package:medi_tracker/models/dot_range.dart';

void main() {
  final l10n = AppLocalizationsEn();

  test('fromStorage respects persisted value with default fallback', () {
    expect(DotRangeOption.fromStorage('week'), DotRangeOption.week);
    expect(DotRangeOption.fromStorage('month'), DotRangeOption.month);
    expect(DotRangeOption.fromStorage('year'), DotRangeOption.year);
    expect(DotRangeOption.fromStorage(null), DotRangeOption.month);
    expect(DotRangeOption.fromStorage('unexpected'), DotRangeOption.month);
  });

  test('localized labels return expected text', () {
    expect(DotRangeOption.week.localizedLabel(l10n), l10n.settingsDotRangeWeek);
    expect(DotRangeOption.month.localizedLabel(l10n), l10n.settingsDotRangeMonth);
    expect(DotRangeOption.year.localizedLabel(l10n), l10n.settingsDotRangeYear);

    expect(DotRangeOption.week.localizedShortLabel(l10n), l10n.dotRangeShortWeek);
    expect(DotRangeOption.month.localizedShortLabel(l10n), l10n.dotRangeShortMonth);
    expect(DotRangeOption.year.localizedShortLabel(l10n), l10n.dotRangeShortYear);
  });

  test('shortLabel property uses hard-coded abbreviations', () {
    expect(DotRangeOption.week.shortLabel, '1w');
    expect(DotRangeOption.month.shortLabel, '1m');
    expect(DotRangeOption.year.shortLabel, '1y');
  });
}
