import 'dart:convert';

import 'package:http/http.dart' as http;

enum CitizenUpdateState { newer, current, older, unavailable }

class CitizenBuildInfo {
  const CitizenBuildInfo(this.version, this.build);

  /// Embedded at compile time, independently of the mutable hosted manifest.
  static const loaded = CitizenBuildInfo(
    String.fromEnvironment('CYBER_UDAY_BUILD_VERSION'),
    String.fromEnvironment('CYBER_UDAY_BUILD_NUMBER'),
  );

  final String version;
  final String build;
  String get label => '$version+$build';

  List<int>? get _parts {
    final match = RegExp(
      r'^(\d{1,9})\.(\d{1,9})\.(\d{1,9})$',
    ).firstMatch(version);
    if (match == null || !RegExp(r'^\d{1,9}$').hasMatch(build)) return null;
    return [
      for (var i = 1; i <= 3; i++) int.parse(match.group(i)!),
      int.parse(build),
    ];
  }

  bool get known => _parts != null;

  CitizenUpdateState compareHosted(CitizenBuildInfo hosted) {
    final current = _parts;
    final next = hosted._parts;
    if (current == null || next == null) return CitizenUpdateState.unavailable;
    for (var i = 0; i < current.length; i++) {
      if (next[i] > current[i]) return CitizenUpdateState.newer;
      if (next[i] < current[i]) return CitizenUpdateState.older;
    }
    return CitizenUpdateState.current;
  }

  static Future<({CitizenUpdateState state, CitizenBuildInfo? hosted})>
  checkWeb({
    CitizenBuildInfo current = loaded,
    Uri? page,
    http.Client? transport,
  }) async {
    final origin = page ?? Uri.base;
    const unavailable = (state: CitizenUpdateState.unavailable, hosted: null);
    if (!current.known ||
        (origin.scheme != 'https' &&
            !(origin.scheme == 'http' &&
                const {'localhost', '127.0.0.1'}.contains(origin.host))) ||
        origin.userInfo.isNotEmpty) {
      return unavailable;
    }

    final client = transport ?? http.Client();
    try {
      final url = origin
          .resolve('/version.json')
          .replace(
            queryParameters: {
              'check': DateTime.now().microsecondsSinceEpoch.toString(),
            },
          );
      final request = http.Request('GET', url)..followRedirects = false;
      final response = await client
          .send(request)
          .timeout(const Duration(seconds: 6));
      if (response.statusCode != 200 || (response.contentLength ?? 0) > 4096) {
        return unavailable;
      }
      final bytes = <int>[];
      await for (final chunk in response.stream.timeout(
        const Duration(seconds: 6),
      )) {
        if (bytes.length + chunk.length > 4096) return unavailable;
        bytes.addAll(chunk);
      }
      final json = jsonDecode(utf8.decode(bytes));
      if (json is! Map<String, dynamic> ||
          json['package_name'] != 'cyberuday' ||
          json['version'] is! String ||
          json['build_number'] is! String) {
        return unavailable;
      }
      final hosted = CitizenBuildInfo(
        json['version'] as String,
        json['build_number'] as String,
      );
      final state = current.compareHosted(hosted);
      return (state: state, hosted: hosted.known ? hosted : null);
    } catch (_) {
      return unavailable;
    } finally {
      if (transport == null) client.close();
    }
  }
}
