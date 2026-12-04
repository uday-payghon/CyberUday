import 'dart:typed_data';

Future<void> downloadReportFile(
  String name,
  Uint8List bytes,
  String mime,
) async {
  throw UnsupportedError(
    'Direct file download is available in web browsers only.',
  );
}
