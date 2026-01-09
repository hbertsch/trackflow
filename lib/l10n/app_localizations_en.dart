// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'TrackFlow';

  @override
  String get appTitleTrack => 'Track';

  @override
  String get appTitleFlow => 'Flow';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonClose => 'Close';

  @override
  String get commonSave => 'Save';

  @override
  String get commonSend => 'Send';

  @override
  String get commonRemove => 'Remove';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonExport => 'Export';

  @override
  String get homeAddEventButton => 'Add Event';

  @override
  String get homeEmptyTitle => 'Build your first timer';

  @override
  String get homeEmptyDescription =>
      'Add an activity like \"Took medication\" or \"Watered plants\". Tap the tile anytime to log it instantly.';

  @override
  String get settingsTimelineTitle => 'Timeline density';

  @override
  String get settingsTimelineDescription =>
      'Choose how many dots to show inside each event card.';

  @override
  String get settingsDotRangeWeek => '1 week';

  @override
  String get settingsDotRangeMonth => '1 month';

  @override
  String get settingsDotRangeYear => '1 year';

  @override
  String get settingsDueRemindersTitle => 'Due reminders';

  @override
  String get settingsDueRemindersDescription =>
      'Notify me when an event is overdue.';

  @override
  String get settingsMailTitle => 'Configure mail service';

  @override
  String get settingsMailSubtitleDisabled =>
      'Set up email exports with CSV attachments.';

  @override
  String settingsMailSubtitleAuto(String frequency, String email) {
    return 'Sending $frequency exports to $email.';
  }

  @override
  String settingsMailSubtitleManual(String email) {
    return 'Configured for $email (manual only).';
  }

  @override
  String get settingsLanguageTitle => 'Language';

  @override
  String get settingsLanguageSubtitle => 'Choose the language TrackFlow uses.';

  @override
  String get settingsLanguageSystem => 'System default';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageGerman => 'German';

  @override
  String get settingsImportTitle => 'Import event from CSV';

  @override
  String get settingsImportDescription =>
      'Import an event and its history from a CSV export.';

  @override
  String get settingsSampleTitle => 'Populate app with sample data';

  @override
  String get settingsSampleDescription =>
      'Adds demo events and logs without removing your existing data.';

  @override
  String get settingsLegalTitle => 'Imprint & Privacy';

  @override
  String get settingsLegalDescription =>
      'View legal notice and privacy policy.';

  @override
  String settingsLegalOpenError(String url) {
    return 'Could not open the link. Please copy: $url';
  }

  @override
  String settingsVersionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get sampleDialogTitle => 'Populate with sample data?';

  @override
  String get sampleDialogMessage =>
      'This will add demo events and logs to your current list. Existing data will remain untouched.';

  @override
  String get sampleDialogConfirm => 'Add sample data';

  @override
  String get sampleSnackAlready => 'Sample data already present.';

  @override
  String sampleSnackAdded(int eventCount, int logCount) {
    String _temp0 = intl.Intl.pluralLogic(
      eventCount,
      locale: localeName,
      other: '# sample events',
      one: '# sample event',
    );
    String _temp1 = intl.Intl.pluralLogic(
      logCount,
      locale: localeName,
      other: '# logs',
      one: '# log',
    );
    return 'Added $_temp0 with $_temp1.';
  }

  @override
  String sampleSnackError(String error) {
    return 'Could not add sample data: $error';
  }

  @override
  String notificationDueTitle(String eventName) {
    return '$eventName is due';
  }

  @override
  String get notificationDueBody => 'Tap to view details.';

  @override
  String get sampleEventMedicationName => 'Took Medication';

  @override
  String get sampleEventMedicationNoteMorning => 'Morning dose';

  @override
  String get sampleEventMedicationNoteEvening => 'Evening dose';

  @override
  String get sampleEventExerciseName => 'Daily Exercise';

  @override
  String get sampleEventExerciseNoteWalk => '30-min walk';

  @override
  String get sampleEventExerciseNoteGym => 'Gym session';

  @override
  String get sampleEventMeetingName => 'Team Standup';

  @override
  String get sampleEventMeetingNoteSprint => 'Sprint planning';

  @override
  String get sampleEventMeetingNoteDaily => 'Daily sync';

  @override
  String get sampleEventMeditationName => 'Meditation';

  @override
  String get sampleEventMeditationNoteMorning => 'Morning routine';

  @override
  String get sampleEventMeditationNoteEvening => 'Evening wind-down';

  @override
  String get sampleEventVitaminsName => 'Took Vitamins';

  @override
  String get sampleEventVitaminsNoteD => 'Vitamin D';

  @override
  String get sampleEventVitaminsNoteMulti => 'Multivitamin';

  @override
  String sampleUserName(int index) {
    return 'User $index';
  }

  @override
  String get importUnsupported =>
      'CSV import is currently supported on web browsers.';

  @override
  String get importNoEvents => 'No events found in the CSV file.';

  @override
  String importSuccess(String eventNames, int logCount) {
    String _temp0 = intl.Intl.pluralLogic(
      logCount,
      locale: localeName,
      other: '# logs',
      one: '# log',
    );
    return 'Imported $eventNames ($_temp0).';
  }

  @override
  String importError(String error) {
    return 'CSV import failed: $error';
  }

  @override
  String get usersSheetTitle => 'Users';

  @override
  String get usersEmpty =>
      'No users yet. Add a user to start attributing logs.';

  @override
  String get usersAddButton => 'Add user';

  @override
  String get usersAddDialogTitle => 'Add user';

  @override
  String get usersNameLabel => 'Name';

  @override
  String get usersNameHint => 'Enter user name';

  @override
  String get usersNameValidation => 'Please enter a name';

  @override
  String get usersDeleteTitle => 'Remove user';

  @override
  String usersDeleteMessage(String name) {
    return 'Delete \"$name\"? Existing logs keep their recorded name, but this user can\'t be selected anymore.';
  }

  @override
  String get tooltipClose => 'Close';

  @override
  String get tooltipDelete => 'Delete';

  @override
  String get tooltipEdit => 'Edit';

  @override
  String get tooltipExport => 'Export CSV';

  @override
  String get tooltipUsers => 'Users';

  @override
  String get tooltipSettings => 'Settings';

  @override
  String get tooltipViewDetails => 'View details';

  @override
  String get homeReorderTooltip => 'Drag to reorder';

  @override
  String snackbarEventCreated(String eventName) {
    return 'Created \"$eventName\"';
  }

  @override
  String snackbarEventLogged(String eventName) {
    return 'Logged \"$eventName\"';
  }

  @override
  String snackbarEventUpdated(String eventName) {
    return 'Updated \"$eventName\"';
  }

  @override
  String get eventMissingMessage => 'Event no longer exists.';

  @override
  String get logNoteSectionTitle => 'Log note';

  @override
  String get intervalsSectionTitle => 'Logs per day';

  @override
  String get historySectionTitle => 'History';

  @override
  String get userPickerTitle => 'Who is logging?';

  @override
  String get dialogDeleteEventTitle => 'Delete event';

  @override
  String dialogDeleteEventMessage(String eventName) {
    return 'Delete \"$eventName\" and its history? This cannot be undone.';
  }

  @override
  String get errorExportNoLogs =>
      'Log the event at least once to export history.';

  @override
  String shareHistoryTitle(String eventName) {
    return '$eventName history export';
  }

  @override
  String shareHistorySubject(String eventName) {
    return 'History export for $eventName';
  }

  @override
  String get statusNeverTracked => 'Never tracked';

  @override
  String get timeAgoSuffix => 'ago';

  @override
  String get noteOptionalHint => 'Optional note (dose, context, etc.)';

  @override
  String get historyEmptyMessage =>
      'No history yet. Start logging to build insight.';

  @override
  String get historyHeaderTimestamp => 'Timestamp';

  @override
  String get historyHeaderUser => 'User';

  @override
  String get historyHeaderNote => 'Note';

  @override
  String get historyDeleteDialogTitle => 'Delete log entry?';

  @override
  String get historyDeleteDialogMessage => 'This action cannot be undone.';

  @override
  String get historyPlaceholderDash => '—';

  @override
  String get mailConfigureDescription =>
      'Enter the SMTP credentials that TrackFlow should use to send CSV exports.';

  @override
  String get mailHostLabel => 'SMTP host';

  @override
  String get mailHostHint => 'smtp.example.com';

  @override
  String get mailHostValidation => 'Host is required';

  @override
  String get mailPortLabel => 'Port';

  @override
  String get mailPortHint => '587';

  @override
  String get mailPortValidationEmpty => 'Port is required';

  @override
  String get mailPortValidationInvalid => 'Enter a valid port number';

  @override
  String get mailUseTls => 'Use TLS/SSL';

  @override
  String get mailUsernameLabel => 'Username';

  @override
  String get mailPasswordLabel => 'Password';

  @override
  String get mailOptionalHint => 'Optional';

  @override
  String get mailFromEmailLabel => 'From email';

  @override
  String get mailFromEmailHint => 'trackflow@example.com';

  @override
  String get mailFromEmailValidation => 'Sender email is required';

  @override
  String get mailRecipientEmailLabel => 'Recipient email';

  @override
  String get mailRecipientEmailHint => 'you@example.com';

  @override
  String get mailRecipientEmailValidation => 'Recipient email is required';

  @override
  String get mailEmailValidation => 'Enter a valid email address';

  @override
  String get mailAutomaticExportsTitle => 'Automatic exports';

  @override
  String get mailAutomaticExportsSubtitle => 'Send CSV exports on a schedule';

  @override
  String get mailFrequencyLabel => 'Send frequency';

  @override
  String get mailSendTest => 'Send test mail';

  @override
  String get mailRemoveConfiguration => 'Remove configuration';

  @override
  String get mailConfigSaved => 'Mail configuration saved.';

  @override
  String mailConfigSaveError(String error) {
    return 'Could not save settings: $error';
  }

  @override
  String get mailConfigRemoved => 'Mail configuration removed.';

  @override
  String mailConfigRemoveError(String error) {
    return 'Could not clear settings: $error';
  }

  @override
  String get mailConfigTestSuccess => 'Test mail sent.';

  @override
  String mailConfigTestError(String error) {
    return 'Failed to send test mail: $error';
  }

  @override
  String get mailWebUnsupported =>
      'Mail sending is not supported on web builds.';

  @override
  String get mailFrequencyWeekly => 'Weekly';

  @override
  String get mailFrequencyMonthly => 'Monthly';

  @override
  String get mailSubjectTest => 'TrackFlow test export';

  @override
  String mailSubjectAuto(String frequency) {
    return 'TrackFlow $frequency export';
  }

  @override
  String get mailBodyGreeting => 'Hello,';

  @override
  String get mailBodyTestIntro =>
      'This is a test email from TrackFlow with your current event logs.';

  @override
  String mailBodyAutoIntro(String frequency) {
    return 'Attached you will find the $frequency export of your TrackFlow events.';
  }

  @override
  String mailBodyGeneratedAt(String timestamp) {
    return 'Generated at $timestamp.';
  }

  @override
  String mailBodyEventsIncluded(String eventList) {
    return 'Events included: $eventList.';
  }

  @override
  String get mailBodyEventsNone =>
      'No logs were available, so no CSV attachments were added.';

  @override
  String get dotRangeDescriptionWeek => '1 week';

  @override
  String get dotRangeDescriptionMonth => '1 month';

  @override
  String get dotRangeDescriptionYear => '1 year';

  @override
  String get dotRangeShortWeek => '1w';

  @override
  String get dotRangeShortMonth => '1m';

  @override
  String get dotRangeShortYear => '1y';

  @override
  String timelineTooltipNoLogs(String date) {
    return '$date\nNo logs';
  }

  @override
  String timelineTooltipLogs(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# logs',
      one: '# log',
    );
    return '$date\n$_temp0';
  }

  @override
  String get dueStatusNotLogged => 'Not yet logged';

  @override
  String dueStatusOverdue(String duration) {
    return 'Overdue by $duration';
  }

  @override
  String dueStatusRemaining(String duration) {
    return 'Due in $duration';
  }

  @override
  String get timeNever => 'Never';

  @override
  String get timeNeverLogged => 'Never logged';

  @override
  String timeLastToday(String time) {
    return 'Last: Today $time';
  }

  @override
  String timeLastYesterday(String time) {
    return 'Last: Yesterday $time';
  }

  @override
  String timeLastOn(String timestamp) {
    return 'Last: $timestamp';
  }

  @override
  String get intervalEveryDay => 'every day';

  @override
  String intervalEveryDays(int count) {
    return 'every $count days';
  }

  @override
  String get intervalEveryHour => 'every hour';

  @override
  String intervalEveryHours(int count) {
    return 'every $count hours';
  }

  @override
  String get intervalEveryMinute => 'every minute';

  @override
  String intervalEveryMinutes(int count) {
    return 'every $count minutes';
  }

  @override
  String get timeUnitMinutes => 'minutes';

  @override
  String get timeUnitHours => 'hours';

  @override
  String get timeUnitDays => 'days';

  @override
  String get timeUnitShortMinutes => 'min';

  @override
  String get timeUnitShortHours => 'hr';

  @override
  String get timeUnitShortDays => 'day';

  @override
  String get eventFormEditTitle => 'Edit Event';

  @override
  String get eventFormCreateTitle => 'New Event';

  @override
  String get eventFormNameLabel => 'Name';

  @override
  String get eventFormNameHint => 'e.g. empty bostbox';

  @override
  String get eventFormNameValidation => 'Name is required';

  @override
  String get eventFormIconSection => 'Icon';

  @override
  String get eventFormColorSection => 'Color';

  @override
  String get eventFormTargetSection => 'Target interval';

  @override
  String get eventFormTargetSubtitle => 'Optional reminder frequency';

  @override
  String get eventFormTargetHintValue => 'e.g. 30';

  @override
  String get eventFormSaveChanges => 'Save changes';

  @override
  String get eventFormCreateEvent => 'Create event';

  @override
  String get eventFormInvalidInterval =>
      'Target interval must be a positive number.';

  @override
  String get userPickerCancel => 'Cancel';

  @override
  String get userPickerTitleSelect => 'Select user';
}
