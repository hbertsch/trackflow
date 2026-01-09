// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'TrackFlow';

  @override
  String get appTitleTrack => 'Track';

  @override
  String get appTitleFlow => 'Flow';

  @override
  String get commonCancel => 'Abbrechen';

  @override
  String get commonDelete => 'Löschen';

  @override
  String get commonClose => 'Schließen';

  @override
  String get commonSave => 'Speichern';

  @override
  String get commonSend => 'Senden';

  @override
  String get commonRemove => 'Entfernen';

  @override
  String get commonEdit => 'Bearbeiten';

  @override
  String get commonExport => 'Exportieren';

  @override
  String get homeAddEventButton => 'Ereignis hinzufügen';

  @override
  String get homeEmptyTitle => 'Erstelle deinen ersten Timer';

  @override
  String get homeEmptyDescription =>
      'Füge eine Aktivität wie „Medikament genommen“ oder „Pflanzen gegossen“ hinzu. Tippe jederzeit auf die Kachel, um sie sofort zu protokollieren.';

  @override
  String get settingsTimelineTitle => 'Punktedichte';

  @override
  String get settingsTimelineDescription =>
      'Wähle, wie viele Punkte in jeder Ereigniskarte angezeigt werden.';

  @override
  String get settingsDotRangeWeek => '1 Woche';

  @override
  String get settingsDotRangeMonth => '1 Monat';

  @override
  String get settingsDotRangeYear => '1 Jahr';

  @override
  String get settingsDueRemindersTitle => 'Fällige Erinnerungen';

  @override
  String get settingsDueRemindersDescription =>
      'Benachrichtige mich, wenn ein Ereignis überfällig ist.';

  @override
  String get settingsMailTitle => 'E-Mail-Dienst konfigurieren';

  @override
  String get settingsMailSubtitleDisabled =>
      'Richte E-Mail-Exporte mit CSV-Anhängen ein.';

  @override
  String settingsMailSubtitleAuto(String frequency, String email) {
    return 'Sende $frequency Exporte an $email.';
  }

  @override
  String settingsMailSubtitleManual(String email) {
    return 'Konfiguriert für $email (nur manuell).';
  }

  @override
  String get settingsLanguageTitle => 'Sprache';

  @override
  String get settingsLanguageSubtitle => 'Wähle die Sprache für TrackFlow.';

  @override
  String get settingsLanguageSystem => 'Systemsprache';

  @override
  String get settingsLanguageEnglish => 'Englisch';

  @override
  String get settingsLanguageGerman => 'Deutsch';

  @override
  String get settingsImportTitle => 'Ereignis aus CSV importieren';

  @override
  String get settingsImportDescription =>
      'Importiere ein Ereignis und dessen Verlauf aus einem CSV-Export.';

  @override
  String get settingsSampleTitle => 'App mit Beispieldaten füllen';

  @override
  String get settingsSampleDescription =>
      'Fügt Demo-Ereignisse und Protokolle hinzu, ohne deine bestehenden Daten zu überschreiben.';

  @override
  String get settingsLegalTitle => 'Impressum & Datenschutz';

  @override
  String get settingsLegalDescription =>
      'Rechtliche Hinweise und Datenschutzerklärung ansehen.';

  @override
  String settingsLegalOpenError(String url) {
    return 'Link konnte nicht geöffnet werden. Bitte kopiere: $url';
  }

  @override
  String settingsVersionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get sampleDialogTitle => 'Mit Beispieldaten füllen?';

  @override
  String get sampleDialogMessage =>
      'Dadurch werden Demo-Ereignisse und Protokolle zu deiner aktuellen Liste hinzugefügt. Bestehende Daten bleiben erhalten.';

  @override
  String get sampleDialogConfirm => 'Beispieldaten hinzufügen';

  @override
  String get sampleSnackAlready => 'Beispieldaten bereits vorhanden.';

  @override
  String sampleSnackAdded(int eventCount, int logCount) {
    String _temp0 = intl.Intl.pluralLogic(
      eventCount,
      locale: localeName,
      other: '# Beispielereignisse',
      one: '# Beispielereignis',
    );
    String _temp1 = intl.Intl.pluralLogic(
      logCount,
      locale: localeName,
      other: '# Protokollen',
      one: '# Protokoll',
    );
    return '$_temp0 mit $_temp1 hinzugefügt.';
  }

  @override
  String sampleSnackError(String error) {
    return 'Beispieldaten konnten nicht hinzugefügt werden: $error';
  }

  @override
  String notificationDueTitle(String eventName) {
    return '$eventName ist fällig';
  }

  @override
  String get notificationDueBody => 'Tippe, um Details zu sehen.';

  @override
  String get sampleEventMedicationName => 'Medikament genommen';

  @override
  String get sampleEventMedicationNoteMorning => 'Morgendliche Dosis';

  @override
  String get sampleEventMedicationNoteEvening => 'Abenddosis';

  @override
  String get sampleEventExerciseName => 'Tägliche Bewegung';

  @override
  String get sampleEventExerciseNoteWalk => '30-Min-Spaziergang';

  @override
  String get sampleEventExerciseNoteGym => 'Fitnessstudio';

  @override
  String get sampleEventMeetingName => 'Team-Standup';

  @override
  String get sampleEventMeetingNoteSprint => 'Sprint-Planung';

  @override
  String get sampleEventMeetingNoteDaily => 'Tägliche Abstimmung';

  @override
  String get sampleEventMeditationName => 'Meditation';

  @override
  String get sampleEventMeditationNoteMorning => 'Morgenroutine';

  @override
  String get sampleEventMeditationNoteEvening => 'Abendentspannung';

  @override
  String get sampleEventVitaminsName => 'Vitamine genommen';

  @override
  String get sampleEventVitaminsNoteD => 'Vitamin D';

  @override
  String get sampleEventVitaminsNoteMulti => 'Multivitamin';

  @override
  String sampleUserName(int index) {
    return 'Benutzer $index';
  }

  @override
  String get importUnsupported =>
      'CSV-Import wird derzeit nur in Webbrowsern unterstützt.';

  @override
  String get importNoEvents => 'Im CSV wurden keine Ereignisse gefunden.';

  @override
  String importSuccess(String eventNames, int logCount) {
    String _temp0 = intl.Intl.pluralLogic(
      logCount,
      locale: localeName,
      other: '# Protokolle',
      one: '# Protokoll',
    );
    return '$eventNames importiert ($_temp0).';
  }

  @override
  String importError(String error) {
    return 'CSV-Import fehlgeschlagen: $error';
  }

  @override
  String get usersSheetTitle => 'Benutzer';

  @override
  String get usersEmpty =>
      'Noch keine Benutzer. Füge einen Benutzer hinzu, um Protokolle zuzuordnen.';

  @override
  String get usersAddButton => 'Benutzer hinzufügen';

  @override
  String get usersAddDialogTitle => 'Benutzer hinzufügen';

  @override
  String get usersNameLabel => 'Name';

  @override
  String get usersNameHint => 'Benutzernamen eingeben';

  @override
  String get usersNameValidation => 'Bitte einen Namen eingeben';

  @override
  String get usersDeleteTitle => 'Benutzer entfernen';

  @override
  String usersDeleteMessage(String name) {
    return '\"$name\" löschen? Bestehende Protokolle behalten den Namen, dieser Benutzer kann jedoch nicht mehr ausgewählt werden.';
  }

  @override
  String get tooltipClose => 'Schließen';

  @override
  String get tooltipDelete => 'Löschen';

  @override
  String get tooltipEdit => 'Bearbeiten';

  @override
  String get tooltipExport => 'CSV exportieren';

  @override
  String get tooltipUsers => 'Benutzer';

  @override
  String get tooltipSettings => 'Einstellungen';

  @override
  String get tooltipViewDetails => 'Details anzeigen';

  @override
  String get homeReorderTooltip => 'Zum Neuordnen ziehen';

  @override
  String snackbarEventCreated(String eventName) {
    return '\"$eventName\" erstellt';
  }

  @override
  String snackbarEventLogged(String eventName) {
    return '\"$eventName\" protokolliert';
  }

  @override
  String snackbarEventUpdated(String eventName) {
    return '\"$eventName\" aktualisiert';
  }

  @override
  String get eventMissingMessage => 'Ereignis existiert nicht mehr.';

  @override
  String get logNoteSectionTitle => 'Notiz protokollieren';

  @override
  String get intervalsSectionTitle => 'Logs pro Tag';

  @override
  String get historySectionTitle => 'Verlauf';

  @override
  String get userPickerTitle => 'Wer protokolliert?';

  @override
  String get dialogDeleteEventTitle => 'Ereignis löschen';

  @override
  String dialogDeleteEventMessage(String eventName) {
    return '\"$eventName\" und den Verlauf löschen? Dies kann nicht rückgängig gemacht werden.';
  }

  @override
  String get errorExportNoLogs =>
      'Protokolliere das Ereignis mindestens einmal, um den Verlauf zu exportieren.';

  @override
  String shareHistoryTitle(String eventName) {
    return '$eventName-Verlauf';
  }

  @override
  String shareHistorySubject(String eventName) {
    return 'Verlaufsexport für $eventName';
  }

  @override
  String get statusNeverTracked => 'Noch nie protokolliert';

  @override
  String get timeAgoSuffix => 'her';

  @override
  String get noteOptionalHint => 'Optionale Notiz (Dosierung, Kontext usw.)';

  @override
  String get historyEmptyMessage =>
      'Noch kein Verlauf. Beginne mit dem Protokollieren, um Einblicke zu erhalten.';

  @override
  String get historyHeaderTimestamp => 'Zeitstempel';

  @override
  String get historyHeaderUser => 'Benutzer';

  @override
  String get historyHeaderNote => 'Notiz';

  @override
  String get historyDeleteDialogTitle => 'Protokolleintrag löschen?';

  @override
  String get historyDeleteDialogMessage =>
      'Diese Aktion kann nicht rückgängig gemacht werden.';

  @override
  String get historyPlaceholderDash => '—';

  @override
  String get mailConfigureDescription =>
      'Gib die SMTP-Zugangsdaten ein, die TrackFlow zum Senden von CSV-Exporten verwenden soll.';

  @override
  String get mailHostLabel => 'SMTP-Host';

  @override
  String get mailHostHint => 'smtp.example.com';

  @override
  String get mailHostValidation => 'Host ist erforderlich';

  @override
  String get mailPortLabel => 'Port';

  @override
  String get mailPortHint => '587';

  @override
  String get mailPortValidationEmpty => 'Port ist erforderlich';

  @override
  String get mailPortValidationInvalid => 'Gültige Portnummer eingeben';

  @override
  String get mailUseTls => 'TLS/SSL verwenden';

  @override
  String get mailUsernameLabel => 'Benutzername';

  @override
  String get mailPasswordLabel => 'Passwort';

  @override
  String get mailOptionalHint => 'Optional';

  @override
  String get mailFromEmailLabel => 'Absender-E-Mail';

  @override
  String get mailFromEmailHint => 'trackflow@example.com';

  @override
  String get mailFromEmailValidation => 'Absender-E-Mail ist erforderlich';

  @override
  String get mailRecipientEmailLabel => 'Empfänger-E-Mail';

  @override
  String get mailRecipientEmailHint => 'du@example.com';

  @override
  String get mailRecipientEmailValidation =>
      'Empfänger-E-Mail ist erforderlich';

  @override
  String get mailEmailValidation => 'Gültige E-Mail-Adresse eingeben';

  @override
  String get mailAutomaticExportsTitle => 'Automatische Exporte';

  @override
  String get mailAutomaticExportsSubtitle => 'CSV-Exporte nach Zeitplan senden';

  @override
  String get mailFrequencyLabel => 'Sendeintervall';

  @override
  String get mailSendTest => 'Testmail senden';

  @override
  String get mailRemoveConfiguration => 'Konfiguration entfernen';

  @override
  String get mailConfigSaved => 'Mailkonfiguration gespeichert.';

  @override
  String mailConfigSaveError(String error) {
    return 'Konfiguration konnte nicht gespeichert werden: $error';
  }

  @override
  String get mailConfigRemoved => 'Mailkonfiguration entfernt.';

  @override
  String mailConfigRemoveError(String error) {
    return 'Konfiguration konnte nicht entfernt werden: $error';
  }

  @override
  String get mailConfigTestSuccess => 'Testmail gesendet.';

  @override
  String mailConfigTestError(String error) {
    return 'Testmail konnte nicht gesendet werden: $error';
  }

  @override
  String get mailWebUnsupported =>
      'E-Mail-Versand wird in Web-Builds nicht unterstützt.';

  @override
  String get mailFrequencyWeekly => 'Wöchentlich';

  @override
  String get mailFrequencyMonthly => 'Monatlich';

  @override
  String get mailSubjectTest => 'TrackFlow-Testexport';

  @override
  String mailSubjectAuto(String frequency) {
    return 'TrackFlow-$frequency-Export';
  }

  @override
  String get mailBodyGreeting => 'Hallo,';

  @override
  String get mailBodyTestIntro =>
      'Dies ist eine Test-E-Mail von TrackFlow mit deinen aktuellen Ereignisprotokollen.';

  @override
  String mailBodyAutoIntro(String frequency) {
    return 'Im Anhang findest du den $frequency-Export deiner TrackFlow-Ereignisse.';
  }

  @override
  String mailBodyGeneratedAt(String timestamp) {
    return 'Erstellt am $timestamp.';
  }

  @override
  String mailBodyEventsIncluded(String eventList) {
    return 'Enthaltene Ereignisse: $eventList.';
  }

  @override
  String get mailBodyEventsNone =>
      'Es waren keine Protokolle vorhanden, daher wurden keine CSV-Anhänge hinzugefügt.';

  @override
  String get dotRangeDescriptionWeek => '1 Woche';

  @override
  String get dotRangeDescriptionMonth => '1 Monat';

  @override
  String get dotRangeDescriptionYear => '1 Jahr';

  @override
  String get dotRangeShortWeek => '1W';

  @override
  String get dotRangeShortMonth => '1M';

  @override
  String get dotRangeShortYear => '1J';

  @override
  String timelineTooltipNoLogs(String date) {
    return '$date\nKeine Protokolle';
  }

  @override
  String timelineTooltipLogs(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# Protokolle',
      one: '# Protokoll',
    );
    return '$date\n$_temp0';
  }

  @override
  String get dueStatusNotLogged => 'Noch nicht protokolliert';

  @override
  String dueStatusOverdue(String duration) {
    return 'Überfällig seit $duration';
  }

  @override
  String dueStatusRemaining(String duration) {
    return 'Fällig in $duration';
  }

  @override
  String get timeNever => 'Nie';

  @override
  String get timeNeverLogged => 'Noch nie protokolliert';

  @override
  String timeLastToday(String time) {
    return 'Zuletzt: Heute $time';
  }

  @override
  String timeLastYesterday(String time) {
    return 'Zuletzt: Gestern $time';
  }

  @override
  String timeLastOn(String timestamp) {
    return 'Zuletzt: $timestamp';
  }

  @override
  String get intervalEveryDay => 'jeden Tag';

  @override
  String intervalEveryDays(int count) {
    return 'alle $count Tage';
  }

  @override
  String get intervalEveryHour => 'jede Stunde';

  @override
  String intervalEveryHours(int count) {
    return 'alle $count Stunden';
  }

  @override
  String get intervalEveryMinute => 'jede Minute';

  @override
  String intervalEveryMinutes(int count) {
    return 'alle $count Minuten';
  }

  @override
  String get timeUnitMinutes => 'Minuten';

  @override
  String get timeUnitHours => 'Stunden';

  @override
  String get timeUnitDays => 'Tage';

  @override
  String get timeUnitShortMinutes => 'Min';

  @override
  String get timeUnitShortHours => 'Std';

  @override
  String get timeUnitShortDays => 'Tag';

  @override
  String get eventFormEditTitle => 'Ereignis bearbeiten';

  @override
  String get eventFormCreateTitle => 'Neues Ereignis';

  @override
  String get eventFormNameLabel => 'Name';

  @override
  String get eventFormNameHint => 'z. B. Briefkasten leeren';

  @override
  String get eventFormNameValidation => 'Name ist erforderlich';

  @override
  String get eventFormIconSection => 'Symbol';

  @override
  String get eventFormColorSection => 'Farbe';

  @override
  String get eventFormTargetSection => 'Zielintervall';

  @override
  String get eventFormTargetSubtitle => 'Optionale Erinnerungsfrequenz';

  @override
  String get eventFormTargetHintValue => 'z. B. 30';

  @override
  String get eventFormSaveChanges => 'Änderungen speichern';

  @override
  String get eventFormCreateEvent => 'Ereignis erstellen';

  @override
  String get eventFormInvalidInterval =>
      'Das Zielintervall muss eine positive Zahl sein.';

  @override
  String get userPickerCancel => 'Abbrechen';

  @override
  String get userPickerTitleSelect => 'Benutzer auswählen';
}
