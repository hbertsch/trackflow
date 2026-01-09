import 'dart:async';
import 'dart:ui' as ui show PlatformDispatcher;

import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:flutter/material.dart';
import 'package:medi_tracker/l10n/app_localizations.dart';
import 'package:uuid/uuid.dart';

import '../models/dot_range.dart';
import '../models/event_log.dart';
import '../models/event_type.dart';
import '../models/mail_settings.dart';
import '../models/user.dart';
import '../services/event_repository.dart';
import '../services/mail_service.dart';
import '../utils/csv_importer.dart';
import '../utils/icon_utils.dart';
import '../utils/time_utils.dart';
import '../services/local_notification_service.dart';
import '../services/mail_export_service.dart';
import '../services/notification_scheduler.dart';

class EventController extends ChangeNotifier with WidgetsBindingObserver {
  EventController({required this.repository, NotificationScheduler? notificationScheduler})
      : _notificationScheduler = notificationScheduler ?? NotificationScheduler();

  final EventRepository repository;
  final Uuid _uuid = const Uuid();

  bool _isInitialized = false;
  List<EventType> _events = [];
  List<EventLog> _logs = [];
  List<AppUser> _users = [];
  Timer? _ticker;
  DateTime _now = DateTime.now();
  DotRangeOption _dotRange = DotRangeOption.month;
  bool _notificationsEnabled = false;
  // Notification scheduler handles tracking and scheduling (injected for tests)
  final NotificationScheduler _notificationScheduler;
  MailSettings? _mailSettings;
  bool _mailSendInProgress = false;
  Locale? _locale;
  bool _appInBackground = false; // Track app state

  // Cached unmodifiable views
  List<EventType>? _cachedEvents;
  List<AppUser>? _cachedUsers;
  Map<String, List<EventLog>>? _cachedLogsPerEvent;

  bool get isInitialized => _isInitialized;
  List<EventType> get events => _cachedEvents ??= List.unmodifiable(_events);
  List<AppUser> get users => _cachedUsers ??= List.unmodifiable(_users);
  DateTime get currentTime => _now;
  DotRangeOption get dotRange => _dotRange;
  bool get hasMultipleUsers => _users.length > 1;
  bool get notificationsEnabled => _notificationsEnabled;
  MailSettings? get mailSettings => _mailSettings;
  Locale? get locale => _locale;

  static const List<int> _fallbackColors = [
    0xFFFF5252, // Vivid red
    0xFFFF6D00, // Vivid orange
    0xFFFF9100, // Safety orange
    0xFFFFC107, // Mustard yellow
    0xFFCDDC39, // Lime green
    0xFF8BC34A, // Avocado green
    0xFF00C853, // Emerald green
    0xFF69F0AE, // Mint green
    0xFF4DD0E1, // Cyan
    0xFF00E5FF, // Electric blue
    0xFF29B6F6, // Cerulean
    0xFF2196F3, // Ocean blue
    0xFF448AFF, // Royal blue
    0xFF7C4DFF, // Deep violet
    0xFF9C27B0, // Grape purple
    0xFFF50057, // Deep pink
    0xFFFF4081, // Vivid magenta
    0xFFE91E63, // Raspberry
    0xFF757575, // Dark gray
    0xFFB71C1C, // Deep crimson
  ];

  static const List<String> _supportedLocaleCodes = ['en', 'de'];

  AppUser? userById(String? id) {
    if (id == null) return null;
    try {
      return _users.firstWhere((user) => user.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> initialize() async {
    final data = await repository.load();
    _events = data.events;
    _events.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    _logs = data.logs;
    _users = data.users;
    _dotRange = data.dotRange;
    _notificationsEnabled = data.notificationsEnabled;
    _mailSettings = data.mailSettings;
    var mailSettingsChanged = false;
    if (_mailSettings != null) {
      final normalized = _prepareMailSettings(_mailSettings!);
      if (!identical(normalized, _mailSettings)) {
        _mailSettings = normalized;
        mailSettingsChanged = true;
      }
    }
    _locale = _localeFromCode(data.languageCode);
    _normalizeEventOrder();
    
    // Invalidate caches when loading new data
    _cachedEvents = null;
    _cachedUsers = null;
    _cachedLogsPerEvent = null;
    
    if (mailSettingsChanged) {
      await _persist();
    }
    _isInitialized = true;
    _startTicker();
    notifyListeners();
    _checkNotifications();
    _checkScheduledMail();
    
    // Listen for app lifecycle changes
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _appInBackground = true;
        // Timer keeps running for notifications, but UI updates are paused
        break;
      case AppLifecycleState.resumed:
        _appInBackground = false;
        // Trigger immediate UI update when returning to foreground
        _now = DateTime.now();
        notifyListeners();
        break;
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        break;
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final newNow = DateTime.now();
      final oldNow = _now;
      _now = newNow;
      
      // Only check notifications every 5 minutes since we have scheduled notifications
      // This is just a backup check for edge cases
      if (newNow.minute % 5 == 0 && newNow.second == 0) {
        debugPrint('🔍 Backup notification check...');
        _checkNotifications();
      }
      
      // Check scheduled mail less frequently
      _checkScheduledMail();
      
      // Only notify UI updates when app is in foreground and time display should update
      // This prevents unnecessary rebuilds when times haven't changed in a user-visible way
      if (!_appInBackground && _shouldNotifyTimeUpdate(newNow, oldNow)) {
        notifyListeners();
      }
    });
    
    // Schedule notifications for all events when ticker starts
    final l10n = _notificationLocalizations;
    unawaited(_notificationScheduler.scheduleAllNotifications(
      events: _events,
      getLastLogForEvent: _getLastLogForEvent,
      notificationsEnabled: _notificationsEnabled,
      titleBuilder: (event) => l10n.notificationDueTitle(event.name),
      bodyBuilder: (_) => l10n.notificationDueBody,
    ));
  }

  bool _shouldNotifyTimeUpdate(DateTime newNow, DateTime oldNow) {
    // Check if any events need second-level precision by checking the actual formatting logic
    final needsSecondPrecision = _events.any((event) {
      final elapsed = elapsedSinceLast(event.id);
      if (elapsed == null) return false;
      
      // Based on formatElapsed logic in time_utils.dart:
      // - Under 60 seconds: shows "30s" (needs second updates)
      // - 1-9 minutes with non-zero seconds: shows "1m 30s" (needs second updates)
      // - 10+ minutes OR exact minutes: shows "10m" (minute updates sufficient)
      // - Hours+: shows "2h 30m" (minute updates sufficient)
      
      if (elapsed.inSeconds < 60) {
        return true; // Shows "30s" format
      }
      
      if (elapsed.inMinutes < 10) {
        final seconds = elapsed.inSeconds % 60;
        return seconds > 0; // Shows "1m 30s" format when seconds > 0
      }
      
      return false; // Shows "10m", "2h 30m" etc. - no seconds displayed
    });
    
    if (needsSecondPrecision) {
      // Update every second when any event shows seconds
      return true;
    } else {
      // Update every minute when all events only show minutes/hours/days
      final oldMinutes = oldNow.millisecondsSinceEpoch ~/ 60000;
      final newMinutes = newNow.millisecondsSinceEpoch ~/ 60000;
      return oldMinutes != newMinutes;
    }
  }

  void _normalizeEventOrder() {
    if (_events.isEmpty) return;
    bool changed = false;
    for (var i = 0; i < _events.length; i++) {
      final event = _events[i];
      if (event.sortOrder != i) {
        _events[i] = event.copyWith(sortOrder: i);
        changed = true;
      }
    }
    if (changed) {
      _cachedEvents = null;
    }
  }

  Future<EventType> createEvent({
    required String name,
    required String iconName,
    required int colorValue,
    Duration? targetInterval,
  }) async {
    final event = EventType(
      id: _uuid.v4(),
      name: name,
      iconName: iconName,
      colorValue: colorValue,
      targetIntervalMinutes: targetInterval?.inMinutes,
      sortOrder: _events.length,
    );
    _events = [..._events, event];
    _cachedEvents = null; // Invalidate cache
    _normalizeEventOrder();
    await _persist();
    notifyListeners();
  _notificationScheduler.clearNotificationTracking(event.id);
    _checkNotifications();
    return event;
  }

  Future<void> updateEvent(EventType updated) async {
    _events = _events.map((event) => event.id == updated.id ? updated : event).toList();
    _cachedEvents = null; // Invalidate cache
    await _persist();
    notifyListeners();
    _checkNotifications();
  }

  Future<void> deleteEvent(String eventId) async {
    _events = _events.where((event) => event.id != eventId).toList();
    _logs = _logs.where((log) => log.eventTypeId != eventId).toList();
    _cachedEvents = null; // Invalidate cache
    _cachedLogsPerEvent = null; // Invalidate logs cache
    _normalizeEventOrder();
    await _persist();
    notifyListeners();
  _notificationScheduler.clearNotificationTracking(eventId);
  }

  Future<EventLog> logEvent(
    String eventId, {
    DateTime? timestamp,
    String? note,
    String? userId,
  }) async {
    final userNameSnapshot = _userNameForId(userId);
    final log = EventLog(
      id: _uuid.v4(),
      eventTypeId: eventId,
      timestamp: timestamp ?? DateTime.now(),
      note: (note?.isNotEmpty ?? false) ? note : null,
      userId: userId,
      userName: userNameSnapshot,
    );
    _logs = [log, ..._logs];
    _cachedLogsPerEvent = null; // Invalidate cache
    await _persist();
    notifyListeners();
    
  // Clear notification tracking when event is logged
  _notificationScheduler.clearNotificationTracking(eventId);
    
    _checkNotifications();
    // Reschedule notifications since due times have changed
    debugPrint('Event logged, scheduling notifications...');
    final l10n = _notificationLocalizations;
    unawaited(_notificationScheduler.scheduleAllNotifications(
      events: _events,
      getLastLogForEvent: _getLastLogForEvent,
      notificationsEnabled: _notificationsEnabled,
      titleBuilder: (event) => l10n.notificationDueTitle(event.name),
      bodyBuilder: (_) => l10n.notificationDueBody,
    ));
    return log;
  }

  Future<void> deleteLog(String logId) async {
    _logs = _logs.where((log) => log.id != logId).toList();
    _cachedLogsPerEvent = null; // Invalidate cache
    await _persist();
    notifyListeners();
    _checkNotifications();
    // Reschedule notifications since due times may have changed
    final l10n = _notificationLocalizations;
    unawaited(_notificationScheduler.scheduleAllNotifications(
      events: _events,
      getLastLogForEvent: _getLastLogForEvent,
      notificationsEnabled: _notificationsEnabled,
      titleBuilder: (event) => l10n.notificationDueTitle(event.name),
      bodyBuilder: (_) => l10n.notificationDueBody,
    ));
  }

  Future<AppUser> addUser(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'User name cannot be empty');
    }
    final user = AppUser(id: _uuid.v4(), name: trimmed);
    _users = [..._users, user];
    _cachedUsers = null; // Invalidate cache when users change
    await _persist();
    notifyListeners();
    return user;
  }

  Future<void> deleteUser(String userId) async {
    _users = _users.where((u) => u.id != userId).toList();
    _logs = _logs
        .map((log) => log.userId == userId ? log.copyWith(userId: null) : log)
        .toList();
    _cachedUsers = null; // Invalidate cache when users change
    _cachedLogsPerEvent = null; // Invalidate logs cache since logs changed
    await _persist();
    notifyListeners();
    _checkNotifications();
  }

  Future<void> setNotificationsEnabled(bool value) async {
    if (_notificationsEnabled == value) return;
    _notificationsEnabled = value;
    if (!_notificationsEnabled) {
      _notificationScheduler.clearAllTracking();
      await LocalNotificationService.instance.cancelAll();
    } else {
      // Reset permission flag so user gets prompted again if they enable notifications
      await LocalNotificationService.instance.resetPermissionAsked();
      final granted = await LocalNotificationService.instance.requestPermissions();
      if (!granted) {
        _notificationsEnabled = false;
        await LocalNotificationService.instance.cancelAll();
      } else {
        // Schedule notifications for all events now that reminders are enabled
        final l10n = _notificationLocalizations;
        unawaited(_notificationScheduler.scheduleAllNotifications(
          events: _events,
          getLastLogForEvent: _getLastLogForEvent,
          notificationsEnabled: _notificationsEnabled,
          titleBuilder: (event) => l10n.notificationDueTitle(event.name),
          bodyBuilder: (_) => l10n.notificationDueBody,
        ));
      }
    }
    await _persist();
    notifyListeners();
    _checkNotifications();
    _checkScheduledMail();
  }

  Future<ImportSummary> importEventsData(List<ImportedEventData> imports) async {
    if (imports.isEmpty) {
      return const ImportSummary.empty();
    }

    final List<EventType> newlyCreatedEvents = [];
    final List<EventLog> newlyCreatedLogs = [];

    for (final data in imports) {
      final existing = _findEventByName(data.name);
      late EventType event;
      if (existing == null) {
        final iconName = _normalizeIconName(data.iconName);
        final colorValue = data.colorValue ?? _pickColor();
        event = EventType(
          id: _uuid.v4(),
          name: data.name,
          iconName: iconName,
          colorValue: colorValue,
          sortOrder: _events.length + newlyCreatedEvents.length,
          targetIntervalMinutes: data.targetIntervalMinutes,
        );
        _events = [..._events, event];
        _cachedEvents = null; // Invalidate cache when adding new events
        newlyCreatedEvents.add(event);
      } else {
        var updatedEvent = existing;
        bool changed = false;
        if (data.colorValue != null && data.colorValue != existing.colorValue) {
          updatedEvent = updatedEvent.copyWith(colorValue: data.colorValue);
          changed = true;
        }
        if (data.iconName != null &&
            data.iconName!.isNotEmpty &&
            data.iconName != existing.iconName) {
          final iconName = _normalizeIconName(data.iconName);
          updatedEvent = updatedEvent.copyWith(iconName: iconName);
          changed = true;
        }
        if (data.targetIntervalMinutes != null &&
            data.targetIntervalMinutes != existing.targetIntervalMinutes) {
          updatedEvent =
              updatedEvent.copyWith(targetIntervalMinutes: data.targetIntervalMinutes);
          changed = true;
        }
        if (changed) {
          _events = _events.map((e) => e.id == existing.id ? updatedEvent : e).toList();
          _cachedEvents = null;
        }
        event = updatedEvent;
      }

      for (final log in data.logs) {
        final userId = _ensureUserId(log.userName);
        final entry = EventLog(
          id: _uuid.v4(),
          eventTypeId: event.id,
          timestamp: log.timestamp,
          note: log.note,
          userId: userId,
          userName: log.userName ?? _userNameForId(userId),
        );
        newlyCreatedLogs.add(entry);
      }
    }

    if (newlyCreatedLogs.isNotEmpty) {
      _logs = [...newlyCreatedLogs, ..._logs]
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    }

    if (newlyCreatedEvents.isNotEmpty || newlyCreatedLogs.isNotEmpty) {
      _normalizeEventOrder();
      await _persist();
      notifyListeners();
      _checkNotifications();
    }

    return ImportSummary(
      eventsAdded: newlyCreatedEvents.length,
      logsAdded: newlyCreatedLogs.length,
      eventNames: imports.map((e) => e.name).toList(),
    );
  }

  List<EventLog> logsForEvent(String eventId) {
    // Use cached logs if available
    _cachedLogsPerEvent ??= {};
    
    return _cachedLogsPerEvent!.putIfAbsent(eventId, () {
      final filtered = _logs.where((log) => log.eventTypeId == eventId).toList();
      filtered.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return List.unmodifiable(filtered);
    });
  }

  EventLog? latestLogForEvent(String eventId) {
    try {
      return _logs.firstWhere((log) => log.eventTypeId == eventId);
    } catch (_) {
      return null;
    }
  }

  Duration? elapsedSinceLast(String eventId) {
    final latest = latestLogForEvent(eventId);
    if (latest == null) return null;
    return _now.difference(latest.timestamp);
  }

  String? dueStatusFor(EventType event, AppLocalizations l10n) {
    final target = event.targetInterval;
    if (target == null) return null;
    final elapsed = elapsedSinceLast(event.id);
    if (elapsed == null) {
      return l10n.dueStatusNotLogged;
    }
    if (elapsed >= target) {
      final overdue = elapsed - target;
      return l10n.dueStatusOverdue(formatElapsed(overdue, l10n));
    }
    final remaining = target - elapsed;
    return l10n.dueStatusRemaining(formatElapsed(remaining, l10n));
  }

  bool isEventOverdue(EventType event) {
    final target = event.targetInterval;
    if (target == null) return false;
    final elapsed = elapsedSinceLast(event.id);
    if (elapsed == null) return false;
    return elapsed >= target;
  }

  EventType? _findEventByName(String name) {
    final target = name.toLowerCase().trim();
    try {
      return _events.firstWhere((event) => event.name.toLowerCase() == target);
    } catch (_) {
      return null;
    }
  }

  String? _ensureUserId(String? name) {
    if (name == null) return null;
    final trimmed = name.trim();
    if (trimmed.isEmpty) return null;
    try {
      return _users.firstWhere((user) => user.name == trimmed).id;
    } catch (_) {
      final user = AppUser(id: _uuid.v4(), name: trimmed);
      _users = [..._users, user];
      _cachedUsers = null; // Invalidate cache when adding new users
      return user.id;
    }
  }

  String? _userNameForId(String? userId) {
    if (userId == null) return null;
    try {
      return _users.firstWhere((user) => user.id == userId).name;
    } catch (_) {
      return null;
    }
  }

  Future<void> reorderEvents(int oldIndex, int newIndex) async {
    if (oldIndex == newIndex) return;
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    final updated = [..._events];
    final moving = updated.removeAt(oldIndex);
    updated.insert(newIndex, moving);
    _events = updated;
    _cachedEvents = null;
    _normalizeEventOrder();
    notifyListeners();
    try {
      await _persist();
    } catch (error) {
      // If persistence fails we keep the in-memory order; caller can surface error.
      debugPrint('Failed to persist reordered events: $error');
    }
  }

  String _normalizeIconName(String? iconName) {
    if (iconName == null || iconName.trim().isEmpty) {
      return kIconOptions.first.name;
    }
    final normalized = iconName.trim().toLowerCase();
    for (final option in kIconOptions) {
      if (option.name.toLowerCase() == normalized) {
        return option.name;
      }
    }
    return kIconOptions.last.name;
  }

  int _pickColor() {
    final used = _events.map((event) => event.colorValue).toSet();
    for (final color in _fallbackColors) {
      if (!used.contains(color)) {
        return color;
      }
    }
    return _fallbackColors[_events.length % _fallbackColors.length];
  }

  Future<void> setDotRange(DotRangeOption range) async {
    if (_dotRange == range) return;
    _dotRange = range;
    await _persist();
    notifyListeners();
  }

  Future<void> setLocale(Locale? locale) async {
    final code = _codeFromLocale(locale);
    final currentCode = _codeFromLocale(_locale);
    if (code == currentCode) return;
    _locale = _localeFromCode(code);
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    _normalizeEventOrder();
    await repository.persist(
      _events,
      _users,
      _logs,
      _dotRange,
      _notificationsEnabled,
      _mailSettings,
      _codeFromLocale(_locale),
    );
  }

  Future<void> saveMailSettings(MailSettings settings) async {
    _mailSettings = _prepareMailSettings(settings);
    await _persist();
    notifyListeners();
    _checkScheduledMail();
  }

  Future<void> clearMailSettings() async {
    if (_mailSettings == null) return;
    _mailSettings = null;
    await _persist();
    notifyListeners();
  }

  Future<void> sendMailTest({MailSettings? tempSettings}) async {
    final l10n = await _loadLocalizations();
    if (kIsWeb) {
      throw UnsupportedError(l10n.mailWebUnsupported);
    }
    if (_mailSendInProgress) {
      throw StateError('Another mail send is still running.');
    }
    final settings = tempSettings ?? _mailSettings;
    if (settings == null || !settings.hasCredentials) {
      throw StateError('Mail configuration is incomplete.');
    }
    _mailSendInProgress = true;
    try {
      await _sendMail(settings, l10n: l10n, isTest: true);
    } finally {
      _mailSendInProgress = false;
    }
  }

  Future<void> _sendScheduledMail(MailSettings settings) async {
    if (kIsWeb) return;
    if (_mailSendInProgress) return;
    _mailSendInProgress = true;
    final scheduledFor = settings.nextMailSendAt;
    debugPrint('📧 Sending scheduled mail export (scheduled for $scheduledFor)');
    try {
      final l10n = await _loadLocalizations();
      await _sendMail(settings, l10n: l10n, isTest: false);
      final sentAt = DateTime.now();
      final nextRun = settings.frequency.nextScheduled(sentAt);
      debugPrint('📧 Mail export sent at $sentAt, next scheduled at $nextRun');
      _mailSettings = settings.copyWith(
        lastSentAt: sentAt,
        nextMailSendAt: nextRun,
      );
      await _persist();
      notifyListeners();
    } catch (error, stackTrace) {
      debugPrint('❌ Scheduled mail export failed: $error');
      debugPrint('$stackTrace');
    } finally {
      _mailSendInProgress = false;
    }
  }

  Future<void> _sendMail(
    MailSettings settings, {
    required bool isTest,
    required AppLocalizations l10n,
  }) async {
    final attachments = const MailExportService().buildAttachments(_events, logsForEvent);
    final frequencyLabel = settings.frequency.localizedLabel(l10n);
    final subject = isTest
        ? l10n.mailSubjectTest
        : l10n.mailSubjectAuto(frequencyLabel);
    final body = StringBuffer()
      ..writeln(l10n.mailBodyGreeting)
      ..writeln()
      ..writeln(
        isTest
            ? l10n.mailBodyTestIntro
            : l10n.mailBodyAutoIntro(frequencyLabel),
      )
      ..writeln()
      ..writeln(l10n.mailBodyGeneratedAt(_now.toIso8601String()));

    if (_events.isEmpty) {
      body.writeln(l10n.mailBodyEventsNone);
    } else {
      body.writeln(l10n.mailBodyEventsIncluded(_events.map((e) => e.name).join(', ')));
    }
    body.writeln();

    await MailService.instance.sendExport(
      settings: settings,
      subject: subject,
      body: body.toString(),
      attachments: attachments,
    );
  }

  Future<AppLocalizations> _loadLocalizations() {
    final platformLocale = WidgetsBinding.instance.platformDispatcher.locale;
    final code = _codeFromLocale(_locale) ?? _codeFromLocale(platformLocale) ?? 'en';
    return AppLocalizations.delegate.load(Locale(code));
  }

  MailSettings _prepareMailSettings(MailSettings settings) {
    if (!settings.canSchedule) {
      if (settings.nextMailSendAt != null) {
        debugPrint('📧 Auto mail disabled or incomplete; clearing scheduled exports');
      }
      return settings.copyWith(clearNextMailSendAt: true);
    }
    if (settings.nextMailSendAt == null) {
      final base = settings.lastSentAt ?? DateTime.now();
      final scheduled = settings.frequency.nextScheduled(base);
      debugPrint('📧 Scheduled next mail export for $scheduled');
      return settings.copyWith(nextMailSendAt: scheduled);
    }
    return settings;
  }

  void _checkScheduledMail() {
    final settings = _mailSettings;
    if (settings == null || !settings.canSchedule) {
      return;
    }
    if (kIsWeb || _mailSendInProgress) {
      return;
    }
    final nextSendAt = settings.nextMailSendAt;
    if (nextSendAt == null) {
      debugPrint('📧 No next mail export scheduled yet.');
      return;
    }
    if (_now.isBefore(nextSendAt)) {
      return;
    }
    debugPrint('📧 Mail export due (scheduled at $nextSendAt, now $_now)');
    unawaited(_sendScheduledMail(settings));
  }

  // Mail attachments are now provided by `MailExportService`.

  Locale? _localeFromCode(String? code) {
    if (code == null) return null;
    if (!_supportedLocaleCodes.contains(code)) return null;
    return Locale(code);
  }

  String? _codeFromLocale(Locale? locale) {
    if (locale == null) return null;
    final code = locale.languageCode;
    return _supportedLocaleCodes.contains(code) ? code : null;
  }

  void _checkNotifications() {
    final l10n = _notificationLocalizations;
    _notificationScheduler.checkNotifications(
      events: _events,
      elapsedSinceLast: elapsedSinceLast,
      notificationsEnabled: _notificationsEnabled,
      titleBuilder: (event) => l10n.notificationDueTitle(event.name),
      bodyBuilder: (_) => l10n.notificationDueBody,
    );
  }

  AppLocalizations get _notificationLocalizations {
    final locale = _effectiveLocale();
    return lookupAppLocalizations(locale);
  }

  Locale _effectiveLocale() {
    final explicit = _locale;
    if (explicit != null) {
      return explicit;
    }
    final systemLocale = ui.PlatformDispatcher.instance.locale;
    final languageCode =
        _supportedLocaleCodes.contains(systemLocale.languageCode) ? systemLocale.languageCode : 'en';
    return Locale(languageCode);
  }

  /// Helper method to get the last log for an event
  EventLog? _getLastLogForEvent(String eventId) {
    for (final log in _logs) {
      if (log.eventTypeId == eventId) {
        return log;
      }
    }
    return null;
  }
}

class ImportSummary {
  const ImportSummary({
    required this.eventsAdded,
    required this.logsAdded,
    required this.eventNames,
  });

  const ImportSummary.empty()
      : eventsAdded = 0,
        logsAdded = 0,
        eventNames = const [];

  final int eventsAdded;
  final int logsAdded;
  final List<String> eventNames;
}
