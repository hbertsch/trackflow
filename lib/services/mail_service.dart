import '../models/mail_settings.dart';
import 'mail_service_interface.dart';
import 'mail_service_stub.dart'
    if (dart.library.io) 'mail_service_native.dart' as impl;

export 'mail_service_interface.dart';

class MailService {
  const MailService._();

  static const MailService instance = MailService._();

  Future<void> sendExport({
    required MailSettings settings,
    required String subject,
    required String body,
    required List<MailAttachment> attachments,
  }) {
    return impl.sendExportImpl(
      settings: settings,
      subject: subject,
      body: body,
      attachments: attachments,
    );
  }
}
