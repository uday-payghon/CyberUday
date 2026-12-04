import 'package:shared_preferences/shared_preferences.dart';

Future<String?> readLegacyReportPreference(String key) async =>
    (await SharedPreferences.getInstance()).getString(key);
