import 'package:cyberuday/services/android_app_inventory.dart';
import 'package:cyberuday/services/permission_intelligence.dart';
import 'package:flutter_test/flutter_test.dart';

const _granted = AppPermissionGrant.granted;
const _denied = AppPermissionGrant.notGranted;
const _unknown = AppPermissionGrant.unknown;
const _camera = PermissionCategory.camera;

InstalledAppPermission permission(String name, AppPermissionGrant grant) =>
    InstalledAppPermission('android.permission.$name', grant);

InstalledApp app(
  String name,
  List<InstalledAppPermission> permissions, {
  String? version,
}) =>
    InstalledApp(packageName: name, version: version, permissions: permissions);

PermissionReview review(
  List<InstalledApp> apps, {
  int? total,
  int? sdk = 35,
  bool capped = false,
}) => PermissionReview(
  sdk: sdk,
  total: total ?? apps.length,
  limited: capped,
  finishedAt: DateTime(2026, 12, 3),
  apps: apps,
);

void main() {
  test('counts apps once per category, not rows or manifest aliases', () {
    final location = app('location', [
      permission('ACCESS_COARSE_LOCATION', _granted),
      permission('ACCESS_FINE_LOCATION', _denied),
      permission('ACCESS_BACKGROUND_LOCATION', _unknown),
    ]);
    final snapshot = review([
      location,
      location,
      app('no.location', []),
    ], total: 2);
    expect(snapshot.apps.length, 2);
    expect(snapshot.counts(PermissionCategory.location), (
      requested: 1,
      granted: 1,
      notGranted: 0,
      unknown: 0,
    ));
    expect(snapshot.counts(PermissionCategory.backgroundLocation), (
      requested: 1,
      granted: 0,
      notGranted: 0,
      unknown: 1,
    ));
    expect(snapshot.grantedCategories, 1);
    expect(snapshot.unknownFlags, 1);
  });

  test('distinguishes denied, unknown, not requested and unsupported', () {
    final snapshot = review([
      app('unknown', [permission('CAMERA', _unknown)]),
      app('denied', [permission('CAMERA', _denied)]),
      app('unrelated', [
        const InstalledAppPermission('fixture.permission.CAMERA', _granted),
      ]),
    ], sdk: 28);
    expect(snapshot.counts(_camera), (
      requested: 2,
      granted: 0,
      notGranted: 1,
      unknown: 1,
    ));
    expect(
      snapshot.apps['unrelated']!.status(_camera),
      PermissionStatus.notRequested,
    );
    expect(
      snapshot.apps['denied']!.status(PermissionCategory.notifications),
      PermissionStatus.unsupported,
    );
    expect(
      snapshot.apps['unknown']!.status(PermissionCategory.backgroundLocation),
      PermissionStatus.unsupported,
    );
    expect(snapshot.supportedCategories, 10);
  });

  test(
    'legacy storage and Bluetooth coexist with new Android permission names',
    () {
      final fixture = app('legacy', [
        permission('READ_EXTERNAL_STORAGE', _granted),
        permission('READ_MEDIA_IMAGES', _denied),
        permission('READ_MEDIA_VISUAL_USER_SELECTED', _granted),
        permission('MANAGE_EXTERNAL_STORAGE', _granted),
        permission('BLUETOOTH', _granted),
        permission('BLUETOOTH_CONNECT', _denied),
      ]);
      final older = review([fixture], sdk: 30).apps['legacy']!;
      final newer = review([fixture]).apps['legacy']!;
      expect(older.categories[PermissionCategory.nearby]!.length, 1);
      expect(newer.categories[PermissionCategory.nearby]!.length, 2);
      expect(older.categories[PermissionCategory.media]!.length, 1);
      expect(newer.categories[PermissionCategory.media]!.length, 3);
      expect(newer.grantedCategories, 2);
    },
  );

  test(
    'reports raw permission grant and removal without collapsing location flags',
    () {
      final before = review([
        app('fixture', [
          permission('CAMERA', _denied),
          permission('ACCESS_COARSE_LOCATION', _granted),
          permission('ACCESS_FINE_LOCATION', _granted),
        ]),
      ]);
      final after = review([
        app('fixture', [
          permission('CAMERA', _granted),
          permission('ACCESS_COARSE_LOCATION', _granted),
          permission('ACCESS_FINE_LOCATION', _denied),
        ]),
      ]);
      expect(
        comparePermissionReviews(
          before,
          after,
        ).map((c) => (c.kind, c.permission)),
        unorderedEquals([
          (PermissionChangeKind.granted, 'android.permission.CAMERA'),
          (
            PermissionChangeKind.noLongerGranted,
            'android.permission.ACCESS_FINE_LOCATION',
          ),
        ]),
      );
    },
  );

  test(
    'unknown-to-known is not a new grant and known-to-unknown is not a revocation',
    () {
      final before = review([
        app('a', [
          permission('CAMERA', _unknown),
          permission('RECORD_AUDIO', _granted),
        ]),
      ]);
      final after = review([
        app('a', [
          permission('CAMERA', _granted),
          permission('RECORD_AUDIO', _unknown),
        ], version: '1'),
      ]);
      final changes = comparePermissionReviews(before, after);
      expect(
        changes.map((c) => c.kind),
        everyElement(PermissionChangeKind.informationAvailable),
      );
      expect(
        changes.map((c) => c.permission),
        unorderedEquals([null, 'android.permission.CAMERA']),
      );
    },
  );

  test(
    'visibility and version changes require complete comparable reviews',
    () {
      final before = review([
        app('gone', []),
        app('changed', [], version: '1'),
      ]);
      final after = review([app('new', []), app('changed', [], version: '2')]);
      expect(
        comparePermissionReviews(
          before,
          after,
        ).map((c) => (c.packageName, c.kind)),
        unorderedEquals([
          ('new', PermissionChangeKind.visible),
          ('gone', PermissionChangeKind.noLongerVisible),
          ('changed', PermissionChangeKind.version),
        ]),
      );
      expect(comparePermissionReviews(before, review([], total: 2)), isEmpty);
      expect(
        comparePermissionReviews(before, review([], capped: true)),
        isEmpty,
      );
      expect(comparePermissionReviews(before, review([], sdk: 34)), isEmpty);
    },
  );
}
