import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;

Future<void> downloadReportFile(
  String name,
  Uint8List bytes,
  String mime,
) async {
  final safe = name
      .split(RegExp(r'[/\\]'))
      .last
      .replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
  if (safe.isEmpty ||
      bytes.isEmpty ||
      !const {'image/png', 'application/pdf', 'text/plain'}.contains(mime)) {
    throw ArgumentError('Invalid export');
  }
  final body = web.document.body;
  if (body == null) throw StateError('Download unavailable');
  final blob = web.Blob(
    [bytes.toJS].toJS,
    web.BlobPropertyBag(type: 'application/octet-stream'),
  );
  final url = web.URL.createObjectURL(blob);
  final anchor = web.HTMLAnchorElement();
  try {
    anchor
      ..href = url
      ..download = safe
      ..style.display = 'none';
    body.append(anchor);
    anchor.click();
  } finally {
    anchor.remove();
    // Allow the browser to start the user-initiated download before release.
    Timer(const Duration(seconds: 1), () => web.URL.revokeObjectURL(url));
  }
}
