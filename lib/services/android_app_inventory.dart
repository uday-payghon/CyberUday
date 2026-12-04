import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';

enum AppPermissionGrant { granted, notGranted, unknown }

enum InstalledAppKind { system, user, unknown }

class InstalledAppPermission {
  const InstalledAppPermission(this.name, this.grant);

  final String name;
  final AppPermissionGrant grant;
}

class InstalledApp {
  const InstalledApp({
    required this.packageName,
    this.label,
    this.version,
    this.kind = InstalledAppKind.unknown,
    this.installer,
    this.installedAt,
    this.updatedAt,
    this.permissions = const [],
    this.permissionsIncomplete = false,
    this.icon,
  });

  factory InstalledApp._decode(Map<Object?, Object?> row) {
    final package = row['packageName'];
    if (!_isIdentifier(package)) {
      throw const FormatException('Invalid package identifier');
    }
    final permissions = <String, AppPermissionGrant>{};
    final rawPermissions = row['permissions'];
    var incomplete =
        row['permissionsIncomplete'] == true ||
        rawPermissions is! List ||
        rawPermissions.length > 512;
    if (rawPermissions is List) {
      for (final raw in rawPermissions.take(512)) {
        if (raw case {
          'name': final String name,
          'granted': final Object? grant,
        } when _isIdentifier(name)) {
          final state = switch (grant) {
            true => AppPermissionGrant.granted,
            false => AppPermissionGrant.notGranted,
            _ => AppPermissionGrant.unknown,
          };
          permissions.update(
            name,
            (previous) =>
                previous == state ? state : AppPermissionGrant.unknown,
            ifAbsent: () => state,
          );
        } else {
          incomplete = true;
        }
      }
    }
    final icon = row['icon'];
    return InstalledApp(
      packageName: package as String,
      label: _displayText(row['label'], 150),
      version: _displayText(row['version'], 100),
      kind: switch (row['kind']) {
        'system' => InstalledAppKind.system,
        'user' => InstalledAppKind.user,
        _ => InstalledAppKind.unknown,
      },
      installer: _isIdentifier(row['installer'])
          ? row['installer'] as String
          : null,
      installedAt: _date(row['installedAt']),
      updatedAt: _date(row['updatedAt']),
      icon: icon is Uint8List && icon.length <= 16384 ? icon : null,
      permissionsIncomplete: incomplete,
      permissions: List.unmodifiable([
        for (final entry in permissions.entries)
          InstalledAppPermission(entry.key, entry.value),
      ]),
    );
  }

  final String packageName;
  final String? label;
  final String? version;
  final InstalledAppKind kind;
  final String? installer;
  final DateTime? installedAt;
  final DateTime? updatedAt;
  final Uint8List? icon;
  final List<InstalledAppPermission> permissions;
  final bool permissionsIncomplete;

  String get name => label ?? packageName;
  bool hasPermission(AppPermissionGrant grant) =>
      permissions.any((permission) => permission.grant == grant);

  static final _identifier = RegExp(r'^[A-Za-z0-9_]+(?:\.[A-Za-z0-9_]+)*$');
  static final _displayControls = RegExp(
    r'[\x00-\x1f\x7f-\x9f\u061c\u200e\u200f\u2028-\u202e\u2066-\u2069]',
  );

  static bool _isIdentifier(Object? value) =>
      value is String &&
      value.length <= 255 &&
      _identifier.matchAsPrefix(value)?.end == value.length;

  static String? _displayText(Object? value, int limit) {
    if (value is! String) return null;
    final bounded = String.fromCharCodes(value.runes.take(limit));
    final clean = bounded.replaceAll(_displayControls, ' ').trim();
    return clean.isEmpty ? null : clean;
  }

  static DateTime? _date(Object? value) =>
      value is int && value > 0 && value <= 253402300799999
      ? DateTime.fromMillisecondsSinceEpoch(value)
      : null;
}

/// Native bridge. Production uses the Android channel; tests provide a mock
/// platform response. No persistence, logging, telemetry or network calls.
class AndroidAppInventory {
  const AndroidAppInventory();

  static const channel = MethodChannel('cyberuday/android_app_inventory');
  static bool get available =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<({int total, bool limited, int? sdk})> begin(
    String id, {
    String? retainedReviewId,
  }) async {
    final data = await channel.invokeMapMethod<String, Object?>('begin', {
      'reviewId': id,
      'consented': true,
      'retainedReviewId': ?retainedReviewId,
    });
    return (
      total: data!['total']! as int,
      limited: data['limited'] == true,
      sdk: data['sdk'] as int?,
    );
  }

  Future<({int processed, List<InstalledApp> apps})> next(String id) async {
    final data = await channel.invokeMapMethod<String, Object?>('next', {
      'reviewId': id,
    });
    return (
      processed: data!['processed']! as int,
      apps: [
        for (final row in data['apps']! as List<Object?>)
          InstalledApp._decode(row! as Map<Object?, Object?>),
      ],
    );
  }

  Future<void> clear(String id) =>
      channel.invokeMethod<void>('clear', {'reviewId': id});

  Future<void> openSettings(String id, String packageName) =>
      channel.invokeMethod<void>('settings', {
        'reviewId': id,
        'packageName': packageName,
      });
}
