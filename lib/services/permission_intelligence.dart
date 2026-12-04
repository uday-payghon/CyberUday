import 'android_app_inventory.dart';

const _prefix = 'android.permission.';

enum PermissionCategory {
  camera({'CAMERA': 1}),
  microphone({'RECORD_AUDIO': 1}),
  location({'ACCESS_COARSE_LOCATION': 1, 'ACCESS_FINE_LOCATION': 1}),
  backgroundLocation({'ACCESS_BACKGROUND_LOCATION': 29}),
  contacts({'READ_CONTACTS': 1, 'WRITE_CONTACTS': 1, 'GET_ACCOUNTS': 1}),
  calendar({'READ_CALENDAR': 1, 'WRITE_CALENDAR': 1}),
  sms({
    'READ_SMS': 1,
    'SEND_SMS': 1,
    'RECEIVE_SMS': 1,
    'RECEIVE_MMS': 1,
    'RECEIVE_WAP_PUSH': 1,
  }),
  phone({
    'READ_PHONE_STATE': 1,
    'CALL_PHONE': 1,
    'READ_PHONE_NUMBERS': 26,
    'ANSWER_PHONE_CALLS': 26,
    'ACCEPT_HANDOVER': 28,
    'ADD_VOICEMAIL': 14,
    'USE_SIP': 9,
    'PROCESS_OUTGOING_CALLS': 1,
  }),
  callLogs({'READ_CALL_LOG': 16, 'WRITE_CALL_LOG': 16}),
  media({
    'READ_EXTERNAL_STORAGE': 16,
    'WRITE_EXTERNAL_STORAGE': 4,
    'ACCESS_MEDIA_LOCATION': 29,
    'READ_MEDIA_IMAGES': 33,
    'READ_MEDIA_VIDEO': 33,
    'READ_MEDIA_AUDIO': 33,
    'READ_MEDIA_VISUAL_USER_SELECTED': 34,
  }),
  nearby({
    'BLUETOOTH': 1,
    'BLUETOOTH_ADMIN': 1,
    'BLUETOOTH_ADVERTISE': 31,
    'BLUETOOTH_CONNECT': 31,
    'BLUETOOTH_SCAN': 31,
    'NEARBY_WIFI_DEVICES': 33,
    'UWB_RANGING': 31,
  }),
  notifications({'POST_NOTIFICATIONS': 33});

  const PermissionCategory(this._versions);
  final Map<String, int> _versions;

  bool? supportedOn(int? sdk) =>
      sdk == null ? null : _versions.values.any((min) => sdk >= min);

  bool includes(String name, int? sdk) {
    if (!name.startsWith(_prefix)) return false;
    final min = _versions[name.substring(_prefix.length)];
    return min != null && (sdk == null ? min == 1 : sdk >= min);
  }
}

enum PermissionStatus {
  granted,
  notGranted,
  unknown,
  notRequested,
  unsupported,
}

class PermissionApp {
  PermissionApp(this.app, int? sdk)
    : categories = Map.unmodifiable({
        for (final category in PermissionCategory.values)
          category: List<InstalledAppPermission>.unmodifiable(
            app.permissions.where(
              (permission) => category.includes(permission.name, sdk),
            ),
          ),
      }),
      sdk = sdk;

  final InstalledApp app;
  final int? sdk;
  final Map<PermissionCategory, List<InstalledAppPermission>> categories;

  PermissionStatus status(PermissionCategory category) {
    if (category.supportedOn(sdk) == false) return PermissionStatus.unsupported;
    final requested = categories[category]!;
    if (requested.any((p) => p.grant == AppPermissionGrant.granted)) {
      return PermissionStatus.granted;
    }
    if (requested.any((p) => p.grant == AppPermissionGrant.unknown) ||
        (requested.isEmpty && category.supportedOn(sdk) == null)) {
      return PermissionStatus.unknown;
    }
    return requested.isEmpty
        ? PermissionStatus.notRequested
        : PermissionStatus.notGranted;
  }

  Iterable<InstalledAppPermission> get sensitive =>
      categories.values.expand((rows) => rows);
  int get grantedCategories => PermissionCategory.values
      .where((category) => status(category) == PermissionStatus.granted)
      .length;
}

/// A single in-memory Android review. A capped or skipped review remains useful
/// for inspection, but cannot prove that an app has become invisible.
class PermissionReview {
  PermissionReview({
    required this.sdk,
    required this.total,
    required this.limited,
    required this.finishedAt,
    required Iterable<InstalledApp> apps,
  }) : apps = Map.unmodifiable({
         for (final app in apps) app.packageName: PermissionApp(app, sdk),
       });

  final int? sdk;
  final int total;
  final bool limited;
  final DateTime finishedAt;
  final Map<String, PermissionApp> apps;

  bool get complete => !limited && apps.length == total;
  int get supportedCategories => PermissionCategory.values
      .where((category) => category.supportedOn(sdk) == true)
      .length;
  int get grantedCategories =>
      apps.values.fold(0, (sum, row) => sum + row.grantedCategories);
  int get unknownFlags => apps.values.fold(
    0,
    (sum, row) =>
        sum +
        row.sensitive
            .where(
              (permission) => permission.grant == AppPermissionGrant.unknown,
            )
            .length,
  );

  PermissionCounts counts(PermissionCategory category) {
    var requested = 0;
    var granted = 0;
    var notGranted = 0;
    var unknown = 0;
    for (final row in apps.values) {
      if (row.categories[category]!.isEmpty) continue;
      requested++;
      switch (row.status(category)) {
        case PermissionStatus.granted:
          granted++;
        case PermissionStatus.notGranted:
          notGranted++;
        case PermissionStatus.unknown:
          unknown++;
        case PermissionStatus.notRequested || PermissionStatus.unsupported:
          break;
      }
    }
    return (
      requested: requested,
      granted: granted,
      notGranted: notGranted,
      unknown: unknown,
    );
  }
}

typedef PermissionCounts = ({
  int requested,
  int granted,
  int notGranted,
  int unknown,
});

enum PermissionChangeKind {
  granted,
  noLongerGranted,
  visible,
  noLongerVisible,
  version,
  informationAvailable,
}

typedef PermissionChange = ({
  PermissionChangeKind kind,
  String packageName,
  String appName,
  String? permission,
});

/// Compare two complete snapshots only. A transition from unknown to known is
/// new information, not evidence that the operating system changed a grant.
List<PermissionChange> comparePermissionReviews(
  PermissionReview older,
  PermissionReview newer,
) {
  if (!older.complete || !newer.complete || older.sdk != newer.sdk) {
    return const [];
  }
  final changes = <PermissionChange>[];
  void record(
    PermissionApp app,
    PermissionChangeKind kind, [
    String? permission,
  ]) => changes.add((
    kind: kind,
    packageName: app.app.packageName,
    appName: app.app.name,
    permission: permission,
  ));

  for (final entry in newer.apps.entries) {
    final current = entry.value;
    final previous = older.apps[entry.key];
    if (previous == null) {
      record(current, PermissionChangeKind.visible);
      continue;
    }
    final before = previous.app;
    final after = current.app;
    if (before.version != null &&
        after.version != null &&
        before.version != after.version) {
      record(current, PermissionChangeKind.version);
    }
    if ((before.version == null && after.version != null) ||
        (before.label == null && after.label != null) ||
        (before.installer == null && after.installer != null) ||
        (before.installedAt == null && after.installedAt != null) ||
        (before.updatedAt == null && after.updatedAt != null) ||
        (before.kind == InstalledAppKind.unknown &&
            after.kind != InstalledAppKind.unknown)) {
      record(current, PermissionChangeKind.informationAvailable);
    }
    if (before.permissionsIncomplete || after.permissionsIncomplete) continue;
    final oldPermissions = {
      for (final p in previous.sensitive) p.name: p.grant,
    };
    final newPermissions = {for (final p in current.sensitive) p.name: p.grant};
    for (final name in {...oldPermissions.keys, ...newPermissions.keys}) {
      final old = oldPermissions[name];
      final now = newPermissions[name];
      if (old == AppPermissionGrant.unknown &&
          now != null &&
          now != AppPermissionGrant.unknown) {
        record(current, PermissionChangeKind.informationAvailable, name);
      } else if ((old == null || old == AppPermissionGrant.notGranted) &&
          now == AppPermissionGrant.granted) {
        record(current, PermissionChangeKind.granted, name);
      } else if (old == AppPermissionGrant.granted &&
          (now == null || now == AppPermissionGrant.notGranted)) {
        record(current, PermissionChangeKind.noLongerGranted, name);
      }
    }
  }
  for (final entry in older.apps.entries) {
    if (!newer.apps.containsKey(entry.key)) {
      record(entry.value, PermissionChangeKind.noLongerVisible);
    }
  }
  return List.unmodifiable(changes);
}
