class NotificationService {
  const NotificationService._();

  static const NotificationService instance = NotificationService._();

  Future<void> initialize() async {}

  Future<void> requestPermissions() async {}

  Future<void> showDueNotification(String eventName) async {}

  Future<void> cancelAll() async {}
}
