import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

import '../models/mail_settings.dart';
import 'mail_service_interface.dart';

Future<void> sendExportImpl({
  required MailSettings settings,
  required String subject,
  required String body,
  required List<MailAttachment> attachments,
}) async {
  final username = settings.username.trim().isEmpty ? null : settings.username.trim();
  final password = settings.password.trim().isEmpty ? null : settings.password;

  final server = SmtpServer(
    settings.smtpHost,
    port: settings.smtpPort,
    username: username,
    password: password,
    ssl: settings.useTls,
    ignoreBadCertificate: false,
  );

  final message = Message()
    ..from = Address(settings.fromAddress)
    ..recipients.add(settings.toAddress)
    ..subject = subject
    ..text = body;

  for (final attachment in attachments) {
    message.attachments.add(
      StringAttachment(
        String.fromCharCodes(attachment.bytes),
        contentType: attachment.mimeType,
        fileName: attachment.filename,
      ),
    );
  }

  try {
    await send(message, server);
  } on MailerException catch (error) {
    final details = error.problems.map((p) => '${p.code}: ${p.msg}').join('; ');
    throw Exception(details.isEmpty ? 'Mailer error' : details);
  }
}
