class NotificationService {
  const NotificationService._();

  static const NotificationService instance = NotificationService._();

  Future<void> initialize() async {}

  Future<bool> requestPermissions() async => true;

  Future<bool> areNotificationsEnabled() async => true;

  Future<bool> hasAskedForPermissions() async => false;

  Future<void> markPermissionAsked() async {}

  Future<void> resetPermissionAsked() async {}

  Future<void> checkAndRequestPermissionsOnStartup() async {}

  Future<void> showDueNotification(String eventName) async {}

  Future<void> cancelAll() async {}
}
