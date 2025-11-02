class MailAttachment {
  const MailAttachment({
    required this.filename,
    required this.bytes,
    this.mimeType = 'application/octet-stream',
  });

  final String filename;
  final List<int> bytes;
  final String mimeType;
}
