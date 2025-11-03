import 'package:flutter/widgets.dart';
import 'package:medi_tracker/l10n/app_localizations.dart';

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}
