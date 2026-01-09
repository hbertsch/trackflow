import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'TrackFlow'**
  String get appTitle;

  /// No description provided for @appTitleTrack.
  ///
  /// In en, this message translates to:
  /// **'Track'**
  String get appTitleTrack;

  /// No description provided for @appTitleFlow.
  ///
  /// In en, this message translates to:
  /// **'Flow'**
  String get appTitleFlow;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get commonSend;

  /// No description provided for @commonRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get commonRemove;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get commonExport;

  /// No description provided for @homeAddEventButton.
  ///
  /// In en, this message translates to:
  /// **'Add Event'**
  String get homeAddEventButton;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Build your first timer'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Add an activity like \"Took medication\" or \"Watered plants\". Tap the tile anytime to log it instantly.'**
  String get homeEmptyDescription;

  /// No description provided for @settingsTimelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Timeline density'**
  String get settingsTimelineTitle;

  /// No description provided for @settingsTimelineDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose how many dots to show inside each event card.'**
  String get settingsTimelineDescription;

  /// No description provided for @settingsDotRangeWeek.
  ///
  /// In en, this message translates to:
  /// **'1 week'**
  String get settingsDotRangeWeek;

  /// No description provided for @settingsDotRangeMonth.
  ///
  /// In en, this message translates to:
  /// **'1 month'**
  String get settingsDotRangeMonth;

  /// No description provided for @settingsDotRangeYear.
  ///
  /// In en, this message translates to:
  /// **'1 year'**
  String get settingsDotRangeYear;

  /// No description provided for @settingsDueRemindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Due reminders'**
  String get settingsDueRemindersTitle;

  /// No description provided for @settingsDueRemindersDescription.
  ///
  /// In en, this message translates to:
  /// **'Notify me when an event is overdue.'**
  String get settingsDueRemindersDescription;

  /// No description provided for @settingsMailTitle.
  ///
  /// In en, this message translates to:
  /// **'Configure mail service'**
  String get settingsMailTitle;

  /// No description provided for @settingsMailSubtitleDisabled.
  ///
  /// In en, this message translates to:
  /// **'Set up email exports with CSV attachments.'**
  String get settingsMailSubtitleDisabled;

  /// No description provided for @settingsMailSubtitleAuto.
  ///
  /// In en, this message translates to:
  /// **'Sending {frequency} exports to {email}.'**
  String settingsMailSubtitleAuto(String frequency, String email);

  /// No description provided for @settingsMailSubtitleManual.
  ///
  /// In en, this message translates to:
  /// **'Configured for {email} (manual only).'**
  String settingsMailSubtitleManual(String email);

  /// No description provided for @settingsLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageTitle;

  /// No description provided for @settingsLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the language TrackFlow uses.'**
  String get settingsLanguageSubtitle;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsLanguageGerman.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get settingsLanguageGerman;

  /// No description provided for @settingsImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import event from CSV'**
  String get settingsImportTitle;

  /// No description provided for @settingsImportDescription.
  ///
  /// In en, this message translates to:
  /// **'Import an event and its history from a CSV export.'**
  String get settingsImportDescription;

  /// No description provided for @settingsSampleTitle.
  ///
  /// In en, this message translates to:
  /// **'Populate app with sample data'**
  String get settingsSampleTitle;

  /// No description provided for @settingsSampleDescription.
  ///
  /// In en, this message translates to:
  /// **'Adds demo events and logs without removing your existing data.'**
  String get settingsSampleDescription;

  /// No description provided for @settingsLegalTitle.
  ///
  /// In en, this message translates to:
  /// **'Imprint & Privacy'**
  String get settingsLegalTitle;

  /// No description provided for @settingsLegalDescription.
  ///
  /// In en, this message translates to:
  /// **'View legal notice and privacy policy.'**
  String get settingsLegalDescription;

  /// No description provided for @settingsLegalOpenError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link. Please copy: {url}'**
  String settingsLegalOpenError(String url);

  /// No description provided for @settingsVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsVersionLabel(String version);

  /// No description provided for @sampleDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Populate with sample data?'**
  String get sampleDialogTitle;

  /// No description provided for @sampleDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'This will add demo events and logs to your current list. Existing data will remain untouched.'**
  String get sampleDialogMessage;

  /// No description provided for @sampleDialogConfirm.
  ///
  /// In en, this message translates to:
  /// **'Add sample data'**
  String get sampleDialogConfirm;

  /// No description provided for @sampleSnackAlready.
  ///
  /// In en, this message translates to:
  /// **'Sample data already present.'**
  String get sampleSnackAlready;

  /// No description provided for @sampleSnackAdded.
  ///
  /// In en, this message translates to:
  /// **'Added {eventCount, plural, one {# sample event} other {# sample events}} with {logCount, plural, one {# log} other {# logs}}.'**
  String sampleSnackAdded(int eventCount, int logCount);

  /// No description provided for @sampleSnackError.
  ///
  /// In en, this message translates to:
  /// **'Could not add sample data: {error}'**
  String sampleSnackError(String error);

  /// No description provided for @notificationDueTitle.
  ///
  /// In en, this message translates to:
  /// **'{eventName} is due'**
  String notificationDueTitle(String eventName);

  /// No description provided for @notificationDueBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to view details.'**
  String get notificationDueBody;

  /// No description provided for @sampleEventMedicationName.
  ///
  /// In en, this message translates to:
  /// **'Took Medication'**
  String get sampleEventMedicationName;

  /// No description provided for @sampleEventMedicationNoteMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning dose'**
  String get sampleEventMedicationNoteMorning;

  /// No description provided for @sampleEventMedicationNoteEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening dose'**
  String get sampleEventMedicationNoteEvening;

  /// No description provided for @sampleEventExerciseName.
  ///
  /// In en, this message translates to:
  /// **'Daily Exercise'**
  String get sampleEventExerciseName;

  /// No description provided for @sampleEventExerciseNoteWalk.
  ///
  /// In en, this message translates to:
  /// **'30-min walk'**
  String get sampleEventExerciseNoteWalk;

  /// No description provided for @sampleEventExerciseNoteGym.
  ///
  /// In en, this message translates to:
  /// **'Gym session'**
  String get sampleEventExerciseNoteGym;

  /// No description provided for @sampleEventMeetingName.
  ///
  /// In en, this message translates to:
  /// **'Team Standup'**
  String get sampleEventMeetingName;

  /// No description provided for @sampleEventMeetingNoteSprint.
  ///
  /// In en, this message translates to:
  /// **'Sprint planning'**
  String get sampleEventMeetingNoteSprint;

  /// No description provided for @sampleEventMeetingNoteDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily sync'**
  String get sampleEventMeetingNoteDaily;

  /// No description provided for @sampleEventMeditationName.
  ///
  /// In en, this message translates to:
  /// **'Meditation'**
  String get sampleEventMeditationName;

  /// No description provided for @sampleEventMeditationNoteMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning routine'**
  String get sampleEventMeditationNoteMorning;

  /// No description provided for @sampleEventMeditationNoteEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening wind-down'**
  String get sampleEventMeditationNoteEvening;

  /// No description provided for @sampleEventVitaminsName.
  ///
  /// In en, this message translates to:
  /// **'Took Vitamins'**
  String get sampleEventVitaminsName;

  /// No description provided for @sampleEventVitaminsNoteD.
  ///
  /// In en, this message translates to:
  /// **'Vitamin D'**
  String get sampleEventVitaminsNoteD;

  /// No description provided for @sampleEventVitaminsNoteMulti.
  ///
  /// In en, this message translates to:
  /// **'Multivitamin'**
  String get sampleEventVitaminsNoteMulti;

  /// No description provided for @sampleUserName.
  ///
  /// In en, this message translates to:
  /// **'User {index}'**
  String sampleUserName(int index);

  /// No description provided for @importUnsupported.
  ///
  /// In en, this message translates to:
  /// **'CSV import is currently supported on web browsers.'**
  String get importUnsupported;

  /// No description provided for @importNoEvents.
  ///
  /// In en, this message translates to:
  /// **'No events found in the CSV file.'**
  String get importNoEvents;

  /// No description provided for @importSuccess.
  ///
  /// In en, this message translates to:
  /// **'Imported {eventNames} ({logCount, plural, one {# log} other {# logs}}).'**
  String importSuccess(String eventNames, int logCount);

  /// No description provided for @importError.
  ///
  /// In en, this message translates to:
  /// **'CSV import failed: {error}'**
  String importError(String error);

  /// No description provided for @usersSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get usersSheetTitle;

  /// No description provided for @usersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No users yet. Add a user to start attributing logs.'**
  String get usersEmpty;

  /// No description provided for @usersAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add user'**
  String get usersAddButton;

  /// No description provided for @usersAddDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Add user'**
  String get usersAddDialogTitle;

  /// No description provided for @usersNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get usersNameLabel;

  /// No description provided for @usersNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter user name'**
  String get usersNameHint;

  /// No description provided for @usersNameValidation.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name'**
  String get usersNameValidation;

  /// No description provided for @usersDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove user'**
  String get usersDeleteTitle;

  /// No description provided for @usersDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? Existing logs keep their recorded name, but this user can\'t be selected anymore.'**
  String usersDeleteMessage(String name);

  /// No description provided for @tooltipClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get tooltipClose;

  /// No description provided for @tooltipDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get tooltipDelete;

  /// No description provided for @tooltipEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get tooltipEdit;

  /// No description provided for @tooltipExport.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get tooltipExport;

  /// No description provided for @tooltipUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get tooltipUsers;

  /// No description provided for @tooltipSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tooltipSettings;

  /// No description provided for @tooltipViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get tooltipViewDetails;

  /// No description provided for @homeReorderTooltip.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder'**
  String get homeReorderTooltip;

  /// No description provided for @snackbarEventCreated.
  ///
  /// In en, this message translates to:
  /// **'Created \"{eventName}\"'**
  String snackbarEventCreated(String eventName);

  /// No description provided for @snackbarEventLogged.
  ///
  /// In en, this message translates to:
  /// **'Logged \"{eventName}\"'**
  String snackbarEventLogged(String eventName);

  /// No description provided for @snackbarEventUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated \"{eventName}\"'**
  String snackbarEventUpdated(String eventName);

  /// No description provided for @eventMissingMessage.
  ///
  /// In en, this message translates to:
  /// **'Event no longer exists.'**
  String get eventMissingMessage;

  /// No description provided for @logNoteSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Log note'**
  String get logNoteSectionTitle;

  /// No description provided for @intervalsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Logs per day'**
  String get intervalsSectionTitle;

  /// No description provided for @historySectionTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historySectionTitle;

  /// No description provided for @userPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Who is logging?'**
  String get userPickerTitle;

  /// No description provided for @dialogDeleteEventTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete event'**
  String get dialogDeleteEventTitle;

  /// No description provided for @dialogDeleteEventMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{eventName}\" and its history? This cannot be undone.'**
  String dialogDeleteEventMessage(String eventName);

  /// No description provided for @errorExportNoLogs.
  ///
  /// In en, this message translates to:
  /// **'Log the event at least once to export history.'**
  String get errorExportNoLogs;

  /// No description provided for @shareHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'{eventName} history export'**
  String shareHistoryTitle(String eventName);

  /// No description provided for @shareHistorySubject.
  ///
  /// In en, this message translates to:
  /// **'History export for {eventName}'**
  String shareHistorySubject(String eventName);

  /// No description provided for @statusNeverTracked.
  ///
  /// In en, this message translates to:
  /// **'Never tracked'**
  String get statusNeverTracked;

  /// No description provided for @timeAgoSuffix.
  ///
  /// In en, this message translates to:
  /// **'ago'**
  String get timeAgoSuffix;

  /// No description provided for @noteOptionalHint.
  ///
  /// In en, this message translates to:
  /// **'Optional note (dose, context, etc.)'**
  String get noteOptionalHint;

  /// No description provided for @historyEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No history yet. Start logging to build insight.'**
  String get historyEmptyMessage;

  /// No description provided for @historyHeaderTimestamp.
  ///
  /// In en, this message translates to:
  /// **'Timestamp'**
  String get historyHeaderTimestamp;

  /// No description provided for @historyHeaderUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get historyHeaderUser;

  /// No description provided for @historyHeaderNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get historyHeaderNote;

  /// No description provided for @historyDeleteDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete log entry?'**
  String get historyDeleteDialogTitle;

  /// No description provided for @historyDeleteDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone.'**
  String get historyDeleteDialogMessage;

  /// No description provided for @historyPlaceholderDash.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get historyPlaceholderDash;

  /// No description provided for @mailConfigureDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the SMTP credentials that TrackFlow should use to send CSV exports.'**
  String get mailConfigureDescription;

  /// No description provided for @mailHostLabel.
  ///
  /// In en, this message translates to:
  /// **'SMTP host'**
  String get mailHostLabel;

  /// No description provided for @mailHostHint.
  ///
  /// In en, this message translates to:
  /// **'smtp.example.com'**
  String get mailHostHint;

  /// No description provided for @mailHostValidation.
  ///
  /// In en, this message translates to:
  /// **'Host is required'**
  String get mailHostValidation;

  /// No description provided for @mailPortLabel.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get mailPortLabel;

  /// No description provided for @mailPortHint.
  ///
  /// In en, this message translates to:
  /// **'587'**
  String get mailPortHint;

  /// No description provided for @mailPortValidationEmpty.
  ///
  /// In en, this message translates to:
  /// **'Port is required'**
  String get mailPortValidationEmpty;

  /// No description provided for @mailPortValidationInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid port number'**
  String get mailPortValidationInvalid;

  /// No description provided for @mailUseTls.
  ///
  /// In en, this message translates to:
  /// **'Use TLS/SSL'**
  String get mailUseTls;

  /// No description provided for @mailUsernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get mailUsernameLabel;

  /// No description provided for @mailPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get mailPasswordLabel;

  /// No description provided for @mailOptionalHint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get mailOptionalHint;

  /// No description provided for @mailFromEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'From email'**
  String get mailFromEmailLabel;

  /// No description provided for @mailFromEmailHint.
  ///
  /// In en, this message translates to:
  /// **'trackflow@example.com'**
  String get mailFromEmailHint;

  /// No description provided for @mailFromEmailValidation.
  ///
  /// In en, this message translates to:
  /// **'Sender email is required'**
  String get mailFromEmailValidation;

  /// No description provided for @mailRecipientEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Recipient email'**
  String get mailRecipientEmailLabel;

  /// No description provided for @mailRecipientEmailHint.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get mailRecipientEmailHint;

  /// No description provided for @mailRecipientEmailValidation.
  ///
  /// In en, this message translates to:
  /// **'Recipient email is required'**
  String get mailRecipientEmailValidation;

  /// No description provided for @mailEmailValidation.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get mailEmailValidation;

  /// No description provided for @mailAutomaticExportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic exports'**
  String get mailAutomaticExportsTitle;

  /// No description provided for @mailAutomaticExportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send CSV exports on a schedule'**
  String get mailAutomaticExportsSubtitle;

  /// No description provided for @mailFrequencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Send frequency'**
  String get mailFrequencyLabel;

  /// No description provided for @mailSendTest.
  ///
  /// In en, this message translates to:
  /// **'Send test mail'**
  String get mailSendTest;

  /// No description provided for @mailRemoveConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Remove configuration'**
  String get mailRemoveConfiguration;

  /// No description provided for @mailConfigSaved.
  ///
  /// In en, this message translates to:
  /// **'Mail configuration saved.'**
  String get mailConfigSaved;

  /// No description provided for @mailConfigSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save settings: {error}'**
  String mailConfigSaveError(String error);

  /// No description provided for @mailConfigRemoved.
  ///
  /// In en, this message translates to:
  /// **'Mail configuration removed.'**
  String get mailConfigRemoved;

  /// No description provided for @mailConfigRemoveError.
  ///
  /// In en, this message translates to:
  /// **'Could not clear settings: {error}'**
  String mailConfigRemoveError(String error);

  /// No description provided for @mailConfigTestSuccess.
  ///
  /// In en, this message translates to:
  /// **'Test mail sent.'**
  String get mailConfigTestSuccess;

  /// No description provided for @mailConfigTestError.
  ///
  /// In en, this message translates to:
  /// **'Failed to send test mail: {error}'**
  String mailConfigTestError(String error);

  /// No description provided for @mailWebUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Mail sending is not supported on web builds.'**
  String get mailWebUnsupported;

  /// No description provided for @mailFrequencyWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get mailFrequencyWeekly;

  /// No description provided for @mailFrequencyMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get mailFrequencyMonthly;

  /// No description provided for @mailSubjectTest.
  ///
  /// In en, this message translates to:
  /// **'TrackFlow test export'**
  String get mailSubjectTest;

  /// No description provided for @mailSubjectAuto.
  ///
  /// In en, this message translates to:
  /// **'TrackFlow {frequency} export'**
  String mailSubjectAuto(String frequency);

  /// No description provided for @mailBodyGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello,'**
  String get mailBodyGreeting;

  /// No description provided for @mailBodyTestIntro.
  ///
  /// In en, this message translates to:
  /// **'This is a test email from TrackFlow with your current event logs.'**
  String get mailBodyTestIntro;

  /// No description provided for @mailBodyAutoIntro.
  ///
  /// In en, this message translates to:
  /// **'Attached you will find the {frequency} export of your TrackFlow events.'**
  String mailBodyAutoIntro(String frequency);

  /// No description provided for @mailBodyGeneratedAt.
  ///
  /// In en, this message translates to:
  /// **'Generated at {timestamp}.'**
  String mailBodyGeneratedAt(String timestamp);

  /// No description provided for @mailBodyEventsIncluded.
  ///
  /// In en, this message translates to:
  /// **'Events included: {eventList}.'**
  String mailBodyEventsIncluded(String eventList);

  /// No description provided for @mailBodyEventsNone.
  ///
  /// In en, this message translates to:
  /// **'No logs were available, so no CSV attachments were added.'**
  String get mailBodyEventsNone;

  /// No description provided for @dotRangeDescriptionWeek.
  ///
  /// In en, this message translates to:
  /// **'1 week'**
  String get dotRangeDescriptionWeek;

  /// No description provided for @dotRangeDescriptionMonth.
  ///
  /// In en, this message translates to:
  /// **'1 month'**
  String get dotRangeDescriptionMonth;

  /// No description provided for @dotRangeDescriptionYear.
  ///
  /// In en, this message translates to:
  /// **'1 year'**
  String get dotRangeDescriptionYear;

  /// No description provided for @dotRangeShortWeek.
  ///
  /// In en, this message translates to:
  /// **'1w'**
  String get dotRangeShortWeek;

  /// No description provided for @dotRangeShortMonth.
  ///
  /// In en, this message translates to:
  /// **'1m'**
  String get dotRangeShortMonth;

  /// No description provided for @dotRangeShortYear.
  ///
  /// In en, this message translates to:
  /// **'1y'**
  String get dotRangeShortYear;

  /// No description provided for @timelineTooltipNoLogs.
  ///
  /// In en, this message translates to:
  /// **'{date}\nNo logs'**
  String timelineTooltipNoLogs(String date);

  /// No description provided for @timelineTooltipLogs.
  ///
  /// In en, this message translates to:
  /// **'{date}\n{count, plural, one {# log} other {# logs}}'**
  String timelineTooltipLogs(String date, int count);

  /// No description provided for @dueStatusNotLogged.
  ///
  /// In en, this message translates to:
  /// **'Not yet logged'**
  String get dueStatusNotLogged;

  /// No description provided for @dueStatusOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue by {duration}'**
  String dueStatusOverdue(String duration);

  /// No description provided for @dueStatusRemaining.
  ///
  /// In en, this message translates to:
  /// **'Due in {duration}'**
  String dueStatusRemaining(String duration);

  /// No description provided for @timeNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get timeNever;

  /// No description provided for @timeNeverLogged.
  ///
  /// In en, this message translates to:
  /// **'Never logged'**
  String get timeNeverLogged;

  /// No description provided for @timeLastToday.
  ///
  /// In en, this message translates to:
  /// **'Last: Today {time}'**
  String timeLastToday(String time);

  /// No description provided for @timeLastYesterday.
  ///
  /// In en, this message translates to:
  /// **'Last: Yesterday {time}'**
  String timeLastYesterday(String time);

  /// No description provided for @timeLastOn.
  ///
  /// In en, this message translates to:
  /// **'Last: {timestamp}'**
  String timeLastOn(String timestamp);

  /// No description provided for @intervalEveryDay.
  ///
  /// In en, this message translates to:
  /// **'every day'**
  String get intervalEveryDay;

  /// No description provided for @intervalEveryDays.
  ///
  /// In en, this message translates to:
  /// **'every {count} days'**
  String intervalEveryDays(int count);

  /// No description provided for @intervalEveryHour.
  ///
  /// In en, this message translates to:
  /// **'every hour'**
  String get intervalEveryHour;

  /// No description provided for @intervalEveryHours.
  ///
  /// In en, this message translates to:
  /// **'every {count} hours'**
  String intervalEveryHours(int count);

  /// No description provided for @intervalEveryMinute.
  ///
  /// In en, this message translates to:
  /// **'every minute'**
  String get intervalEveryMinute;

  /// No description provided for @intervalEveryMinutes.
  ///
  /// In en, this message translates to:
  /// **'every {count} minutes'**
  String intervalEveryMinutes(int count);

  /// No description provided for @timeUnitMinutes.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get timeUnitMinutes;

  /// No description provided for @timeUnitHours.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get timeUnitHours;

  /// No description provided for @timeUnitDays.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get timeUnitDays;

  /// No description provided for @timeUnitShortMinutes.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get timeUnitShortMinutes;

  /// No description provided for @timeUnitShortHours.
  ///
  /// In en, this message translates to:
  /// **'hr'**
  String get timeUnitShortHours;

  /// No description provided for @timeUnitShortDays.
  ///
  /// In en, this message translates to:
  /// **'day'**
  String get timeUnitShortDays;

  /// No description provided for @eventFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Event'**
  String get eventFormEditTitle;

  /// No description provided for @eventFormCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'New Event'**
  String get eventFormCreateTitle;

  /// No description provided for @eventFormNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get eventFormNameLabel;

  /// No description provided for @eventFormNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. empty bostbox'**
  String get eventFormNameHint;

  /// No description provided for @eventFormNameValidation.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get eventFormNameValidation;

  /// No description provided for @eventFormIconSection.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get eventFormIconSection;

  /// No description provided for @eventFormColorSection.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get eventFormColorSection;

  /// No description provided for @eventFormTargetSection.
  ///
  /// In en, this message translates to:
  /// **'Target interval'**
  String get eventFormTargetSection;

  /// No description provided for @eventFormTargetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Optional reminder frequency'**
  String get eventFormTargetSubtitle;

  /// No description provided for @eventFormTargetHintValue.
  ///
  /// In en, this message translates to:
  /// **'e.g. 30'**
  String get eventFormTargetHintValue;

  /// No description provided for @eventFormSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get eventFormSaveChanges;

  /// No description provided for @eventFormCreateEvent.
  ///
  /// In en, this message translates to:
  /// **'Create event'**
  String get eventFormCreateEvent;

  /// No description provided for @eventFormInvalidInterval.
  ///
  /// In en, this message translates to:
  /// **'Target interval must be a positive number.'**
  String get eventFormInvalidInterval;

  /// No description provided for @userPickerCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get userPickerCancel;

  /// No description provided for @userPickerTitleSelect.
  ///
  /// In en, this message translates to:
  /// **'Select user'**
  String get userPickerTitleSelect;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
