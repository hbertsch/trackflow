import '../models/mail_settings.dart';
import 'mail_service_interface.dart';

Future<void> sendExportImpl({
  required MailSettings settings,
  required String subject,
  required String body,
  required List<MailAttachment> attachments,
}) async {
  throw UnsupportedError('Mail sending is not supported on this platform.');
}
