import 'csv_saver_stub.dart' if (dart.library.html) 'csv_saver_web.dart' if (dart.library.io) 'csv_saver_io.dart';

Future<void> saveCsv(String filename, String csv,{String? shareTitle,String? shareSubject}) =>
    saveCsvImpl(filename, csv, shareTitle: shareTitle, shareSubject: shareSubject);
