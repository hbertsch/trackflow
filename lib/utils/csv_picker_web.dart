import 'dart:async';

// ignore_for_file: deprecated_member_use
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

Future<String?> pickCsvFile() async {
  final input = html.FileUploadInputElement()
    ..accept = '.csv,text/csv'
    ..multiple = false;

  final completer = Completer<String?>();

  void handleFile(html.Event _) {
    final files = input.files;
    if (files == null || files.isEmpty) {
      completer.complete(null);
      return;
    }
    final reader = html.FileReader();
    reader.readAsText(files.first);
    reader.onError.listen((event) {
      completer.completeError(reader.error ?? 'Failed to read file');
    });
    reader.onLoadEnd.listen((event) {
      completer.complete(reader.result?.toString());
    });
  }

  input.onChange.listen(handleFile);
  input.click();

  return completer.future;
}
