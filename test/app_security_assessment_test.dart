import 'package:cyberuday/services/android_app_inventory.dart';
import 'package:cyberuday/services/app_security_assessment.dart';
import 'package:cyberuday/services/permission_intelligence.dart';
import 'package:flutter_test/flutter_test.dart';

const engine = AppSecurityAssessmentEngine();
const grant = AppPermissionGrant.granted;
const denial = AppPermissionGrant.notGranted;
const unknown = AppPermissionGrant.unknown;

InstalledApp fixture(
  String id,
  Map<String, AppPermissionGrant> permissions, {
  String? name,
  String? installer,
  String? version = '1',
  InstalledAppKind kind = InstalledAppKind.user,
  bool incomplete = false,
}) => InstalledApp(
  packageName: id,
  label: name,
  version: version,
  installer: installer,
  kind: kind,
  permissionsIncomplete: incomplete,
  permissions: [
    for (final permission in permissions.entries)
      InstalledAppPermission(
        'android.permission.${permission.key}',
        permission.value,
      ),
  ],
);

PermissionReview review(
  List<InstalledApp> apps, {
  bool capped = false,
  int? sdk = 35,
  int? total,
}) => PermissionReview(
  sdk: sdk,
  total: total ?? apps.length,
  limited: capped,
  finishedAt: DateTime(2026, 12, 3),
  apps: apps,
);

AppSecurityAssessment assess(InstalledApp app) =>
    engine.assess(review([app])).assessments[app.packageName]!;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'denied declarations for SMS and background location are not grants',
    () {
      final status = assess(
        fixture('fixture.messages', {
          'READ_SMS': denial,
          'ACCESS_BACKGROUND_LOCATION': denial,
          'CAMERA': grant,
        }),
      );
      expect(status.priority, AppReviewPriority.noFlaggedIndicators);
      expect(status.findings, isEmpty);
    },
  );

  test(
    'a system label, unknown installer and an old version do not imply risk or trust',
    () {
      for (final kind in InstalledAppKind.values) {
        final row = assess(
          fixture(
            'fixture.app',
            {},
            name: 'Flashlight',
            version: '0.1',
            kind: kind,
          ),
        );
        expect(row.priority, AppReviewPriority.noFlaggedIndicators);
        expect(row.findings, isEmpty);
        expect(
          row.limitations,
          contains(AppEvidenceLimitation.unknownInstaller),
        );
      }
      final systemMessages = assess(
        fixture(
          'fixture.messages',
          {'READ_SMS': grant},
          kind: InstalledAppKind.system,
          name: 'Trusted-looking title',
        ),
      );
      expect(systemMessages.priority, AppReviewPriority.reviewRecommended);
      expect(
        systemMessages.findings.single.rule,
        AppSecurityRule.communications,
      );
    },
  );

  test('a recorded installer is context only, not APK provenance', () {
    final assessment = assess(
      fixture('fixture.app', {}, installer: 'com.android.shell'),
    );
    expect(assessment.priority, AppReviewPriority.noFlaggedIndicators);
    expect(assessment.findings.single.weight, FindingWeight.context);
    expect(assessment.findings.single.observedValue, 'com.android.shell');
  });

  test(
    'combining four independent areas with communications raises priority once',
    () {
      final row = assess(
        fixture('fixture.combined', {
          'CAMERA': grant,
          'RECORD_AUDIO': grant,
          'READ_SMS': grant,
          'ACCESS_FINE_LOCATION': grant,
          'ACCESS_COARSE_LOCATION': grant,
          'ACCESS_BACKGROUND_LOCATION': grant,
        }),
      );
      expect(row.priority, AppReviewPriority.priorityReview);
      expect(row.findings.single.rule, AppSecurityRule.broadAccess);
      expect(row.findings.single.permissions.length, 6);
      expect(row.findings.single.ruleVersion, '1.0.0');
      expect(row.findings.single.rule.id, 'DS03-01');
    },
  );

  test(
    'foreground and background location do not count as independent priority groups',
    () {
      final row = assess(
        fixture('fixture.location', {
          'CAMERA': grant,
          'READ_SMS': grant,
          'ACCESS_BACKGROUND_LOCATION': grant,
          'ACCESS_FINE_LOCATION': grant,
          'ACCESS_COARSE_LOCATION': grant,
        }),
      );
      expect(row.priority, AppReviewPriority.reviewRecommended);
      expect(row.findings.single.rule, AppSecurityRule.broadAccess);
      final twoAreas = assess(
        fixture('fixture.travel', {
          'READ_SMS': grant,
          'ACCESS_BACKGROUND_LOCATION': grant,
        }),
      );
      expect(twoAreas.findings.map((finding) => finding.rule), [
        AppSecurityRule.communications,
        AppSecurityRule.backgroundLocation,
      ]);
    },
  );

  test(
    'unknown and conflicting permission states do not become denials or grants',
    () {
      final row = assess(
        const InstalledApp(
          packageName: 'fixture.ambiguous',
          permissions: [
            InstalledAppPermission('android.permission.READ_SMS', grant),
            InstalledAppPermission('android.permission.READ_SMS', denial),
            InstalledAppPermission(
              'android.permission.ACCESS_BACKGROUND_LOCATION',
              unknown,
            ),
          ],
        ),
      );
      expect(row.priority, AppReviewPriority.insufficientInformation);
      expect(row.limitations, contains(AppEvidenceLimitation.unknownGrant));
      expect(row.findings.single.rule, AppSecurityRule.incompletePermissions);
      expect(row.findings.single.permissions, hasLength(2));
    },
  );

  test(
    'partial coverage and missing SDK never yield an unqualified no-flag result',
    () {
      final app = fixture('fixture.app', {});
      for (final input in [
        review([app], total: 2),
        review([app], capped: true),
        review([app], sdk: null),
        review([fixture('fixture.app', {}, incomplete: true)]),
      ]) {
        final report = engine.assess(input);
        expect(
          report.assessments.values.single.priority,
          AppReviewPriority.insufficientInformation,
        );
      }
      final empty = engine.assess(review([]));
      expect(empty.assessments, isEmpty);
      expect(empty.counts.values.every((count) => count == 0), isTrue);
    },
  );

  test(
    'new grants use completed comparisons and disappear after a confirmed revocation',
    () {
      const id = 'fixture.camera';
      final before = review([
        fixture(id, {'CAMERA': denial}),
      ]);
      final after = review([
        fixture(id, {'CAMERA': grant}, version: '2'),
      ]);
      final changes = comparePermissionReviews(before, after);
      final row = engine
          .assess(after, changes: [...changes, ...changes], compared: true)
          .assessments[id]!;
      expect(row.priority, AppReviewPriority.reviewRecommended);
      expect(row.findings.map((f) => f.rule), [
        AppSecurityRule.newGrants,
        AppSecurityRule.versionChange,
      ]);
      expect(row.findings.first.permissions, ['android.permission.CAMERA']);
      expect(row.changes.length, changes.length);
      final partial = engine
          .assess(
            review([
              fixture(id, {'CAMERA': grant}),
            ], capped: true),
            changes: changes,
            compared: true,
          )
          .assessments[id]!;
      expect(
        partial.findings.any((f) => f.rule == AppSecurityRule.newGrants),
        isFalse,
      );
      final undone = review([
        fixture(id, {'CAMERA': denial}, version: '2'),
      ]);
      final rescanned = engine
          .assess(
            undone,
            compared: true,
            changes: comparePermissionReviews(after, undone),
          )
          .assessments[id]!;
      expect(rescanned.priority, AppReviewPriority.noFlaggedIndicators);
      expect(rescanned.findings, isEmpty);
      expect(
        rescanned.changes.single.kind,
        PermissionChangeKind.noLongerGranted,
      );
    },
  );

  test(
    'distinct new grants can raise priority; unknown becoming known does not',
    () {
      const id = 'fixture.capture';
      final before = review([
        fixture(id, {
          'CAMERA': denial,
          'RECORD_AUDIO': denial,
          'READ_SMS': unknown,
        }),
      ]);
      final after = review([
        fixture(id, {
          'CAMERA': grant,
          'RECORD_AUDIO': grant,
          'READ_SMS': grant,
        }),
      ]);
      final row = engine
          .assess(
            after,
            compared: true,
            changes: comparePermissionReviews(before, after),
          )
          .assessments[id]!;
      expect(row.priority, AppReviewPriority.priorityReview);
      expect(row.findings.first.permissions, [
        'android.permission.CAMERA',
        'android.permission.RECORD_AUDIO',
      ]);
      expect(
        row.changes.any(
          (change) => change.kind == PermissionChangeKind.informationAvailable,
        ),
        isTrue,
      );
    },
  );

  test('report totals reconcile and iteration order is deterministic', () {
    final apps = [
      fixture('fixture.b', {'READ_SMS': grant}),
      fixture('fixture.a', {
        'CAMERA': grant,
        'RECORD_AUDIO': grant,
        'READ_SMS': grant,
        'READ_CONTACTS': grant,
      }),
      fixture('fixture.c', {'CAMERA': unknown}),
      fixture('fixture.d', {}),
    ];
    final first = engine.assess(review(apps));
    final second = engine.assess(review(apps.reversed.toList()));
    expect(first.assessments.keys, orderedEquals(second.assessments.keys));
    expect(first.counts, second.counts);
    expect(first.counts.values, everyElement(1));
    expect(first.assessedAt, review(apps).finishedAt);
  });

  test(
    'bridge bounds hostile display text and discards invalid permission evidence',
    () async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      addTearDown(
        () => messenger.setMockMethodCallHandler(
          AndroidAppInventory.channel,
          null,
        ),
      );
      messenger.setMockMethodCallHandler(
        AndroidAppInventory.channel,
        (call) async => {
          'processed': 1,
          'apps': [
            {
              'packageName': 'fixture.hostile',
              'label': 'Test\u202e\n${'x' * 200}',
              'installer': 'https://example.test/installer',
              'permissions': [
                {'name': 'android.permission.CAMERA\n', 'granted': true},
                {'name': 'android.permission.READ_SMS', 'granted': true},
                {'name': 'android.permission.READ_SMS', 'granted': false},
              ],
            },
          ],
        },
      );
      final app = (await const AndroidAppInventory().next(
        'fixture',
      )).apps.single;
      expect(app.name.length, lessThanOrEqualTo(150));
      expect(app.name, isNot(contains(RegExp(r'[\u202e\n]'))));
      expect(app.installer, isNull);
      expect(app.permissionsIncomplete, isTrue);
      expect(app.permissions.single.grant, AppPermissionGrant.unknown);
      expect(assess(app).priority, AppReviewPriority.insufficientInformation);
    },
  );
}
