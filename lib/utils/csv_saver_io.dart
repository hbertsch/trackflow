import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

Future<void> saveCsvImpl(String filename, String csv, {String? shareTitle, String? shareSubject}) async {
  final directory = await getTemporaryDirectory();
  final sanitized = filename.replaceAll(' ', '_').toLowerCase();
  final file = File('${directory.path}/$sanitized.csv');
  await file.writeAsString(csv);
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path)],
      text: shareTitle,
      subject: shareSubject,
    ),
  );
}
