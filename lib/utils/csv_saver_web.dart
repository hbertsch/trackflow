// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:convert';
import 'dart:html' as html;


Future<void> saveCsvImpl(String filename, String csv,{String? shareTitle,String? shareSubject}) async {
  final sanitized = filename.replaceAll(' ', '_').toLowerCase();
  final bytes = utf8.encode(csv);
  final blob = html.Blob([bytes], 'text/csv');
  final url = html.Url.createObjectUrlFromBlob(blob);
  html.AnchorElement(href: url)
    ..download = '$sanitized.csv'
    ..click();
  html.Url.revokeObjectUrl(url);
}
