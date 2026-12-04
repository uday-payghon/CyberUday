import 'dart:convert';
import 'package:web/web.dart' as web;

Future<String?> readLegacyReportPreference(String key) async {
  // The legacy SharedPreferences web adapter stores a JSON-encoded string.
  final stored = web.window.localStorage.getItem('flutter.$key');
  if (stored == null) return null;
  if (stored.length > 6 * 1024 * 1024) throw const FormatException();
  return jsonDecode(stored) as String;
}
