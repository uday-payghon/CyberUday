import 'android_app_inventory.dart';
import 'permission_intelligence.dart';

enum AppReviewPriority {
  priorityReview,
  reviewRecommended,
  insufficientInformation,
  noFlaggedIndicators,
}

enum AppSecurityRule {
  broadAccess('DS03-01'),
  communications('DS03-02'),
  backgroundLocation('DS03-03'),
  newGrants('DS03-04'),
  installer('DS03-05'),
  versionChange('DS03-06'),
  incompletePermissions('DS03-07');

  const AppSecurityRule(this.id);
  final String id;
}

enum AppEvidenceLimitation {
  partialInventory,
  unknownAndroidVersion,
  incompletePermissions,
  unknownGrant,
  unknownInstaller,
  unknownVersion,
  noComparison,
}

enum FindingWeight { priority, review, context }

class AppSecurityFinding {
  AppSecurityFinding(
    this.rule,
    this.weight, {
    Iterable<PermissionCategory> categories = const [],
    Iterable<String> permissions = const [],
    this.observedValue,
  }) : categories = List.unmodifiable(
         categories.toSet().toList()
           ..sort((a, b) => a.index.compareTo(b.index)),
       ),
       permissions = List.unmodifiable(permissions.toSet().toList()..sort());

  final AppSecurityRule rule;
  final FindingWeight weight;
  final List<PermissionCategory> categories;
  final List<String> permissions;
  final String? observedValue;
  String get ruleVersion => AppSecurityAssessmentEngine.version;
}

class AppSecurityAssessment {
  AppSecurityAssessment({
    required this.packageName,
    required this.priority,
    required List<AppSecurityFinding> findings,
    required List<AppEvidenceLimitation> limitations,
    required List<PermissionChange> changes,
    required this.assessedAt,
  }) : findings = List.unmodifiable(findings),
       limitations = List.unmodifiable(limitations),
       changes = List.unmodifiable(changes);

  final String packageName;
  final AppReviewPriority priority;
  final List<AppSecurityFinding> findings;
  final List<AppEvidenceLimitation> limitations;
  final List<PermissionChange> changes;
  final DateTime assessedAt;
}

class AppSecurityReport {
  AppSecurityReport._(
    this.assessedAt,
    this.partial,
    List<AppSecurityAssessment> rows,
  ) : assessments = Map.unmodifiable({
        for (final row in rows) row.packageName: row,
      }),
      counts = Map.unmodifiable({
        for (final priority in AppReviewPriority.values)
          priority: rows.where((row) => row.priority == priority).length,
      });

  final DateTime assessedAt;
  final bool partial;
  final Map<String, AppSecurityAssessment> assessments;
  final Map<AppReviewPriority, int> counts;
}

/// Local review triage. The version identifies the exact rules documented in
/// docs/security/DS-03_APPLICATION_SECURITY_RULES.md.
class AppSecurityAssessmentEngine {
  const AppSecurityAssessmentEngine();

  static const version = '1.0.0';
  static const _reviewCategories = {
    PermissionCategory.camera,
    PermissionCategory.microphone,
    PermissionCategory.location,
    PermissionCategory.backgroundLocation,
    PermissionCategory.contacts,
    PermissionCategory.calendar,
    PermissionCategory.sms,
    PermissionCategory.phone,
    PermissionCategory.callLogs,
    PermissionCategory.media,
  };
  static const _communications = {
    PermissionCategory.sms,
    PermissionCategory.callLogs,
  };
  static const _heightened = {
    ..._communications,
    PermissionCategory.backgroundLocation,
  };

  AppSecurityReport assess(
    PermissionReview snapshot, {
    List<PermissionChange> changes = const [],
    bool compared = false,
  }) {
    final comparable = compared && snapshot.complete;
    final indexed = <String, Set<PermissionChange>>{};
    if (comparable) {
      for (final change in changes) {
        (indexed[change.packageName] ??= {}).add(change);
      }
    }
    final apps = snapshot.apps.values.toList()
      ..sort((a, b) => a.app.packageName.compareTo(b.app.packageName));
    return AppSecurityReport._(snapshot.finishedAt, !snapshot.complete, [
      for (final row in apps)
        _assess(
          row,
          snapshot,
          comparable,
          (indexed[row.app.packageName] ?? {}).toList()..sort((a, b) {
            final kinds = a.kind.index.compareTo(b.kind.index);
            return kinds != 0
                ? kinds
                : (a.permission ?? '').compareTo(b.permission ?? '');
          }),
        ),
    ]);
  }

  AppSecurityAssessment _assess(
    PermissionApp row,
    PermissionReview review,
    bool compared,
    List<PermissionChange> changes,
  ) {
    final app = row.app;
    final uniqueStates = <String, AppPermissionGrant>{};
    for (final permission in row.sensitive) {
      uniqueStates.update(
        permission.name,
        (previous) => previous == permission.grant
            ? previous
            : AppPermissionGrant.unknown,
        ifAbsent: () => permission.grant,
      );
    }
    final grants = <PermissionCategory, List<String>>{};
    for (final category in _reviewCategories) {
      final names = <String>{
        for (final p in row.categories[category]!)
          if (uniqueStates[p.name] == AppPermissionGrant.granted &&
              p.name != 'android.permission.GET_ACCOUNTS')
            p.name,
      };
      if (names.isNotEmpty) grants[category] = names.toList();
    }
    final unknown = uniqueStates.entries
        .where((e) => e.value == AppPermissionGrant.unknown)
        .map((e) => e.key)
        .toList();
    final limitations = [
      if (!review.complete) AppEvidenceLimitation.partialInventory,
      if (review.sdk == null) AppEvidenceLimitation.unknownAndroidVersion,
      if (app.permissionsIncomplete)
        AppEvidenceLimitation.incompletePermissions,
      if (unknown.isNotEmpty) AppEvidenceLimitation.unknownGrant,
      if (app.installer == null) AppEvidenceLimitation.unknownInstaller,
      if (app.version == null) AppEvidenceLimitation.unknownVersion,
      if (!compared) AppEvidenceLimitation.noComparison,
    ];
    final findings = <AppSecurityFinding>[];
    final breadth = _groupCount(grants.keys);
    if (breadth >= 3) {
      findings.add(
        AppSecurityFinding(
          AppSecurityRule.broadAccess,
          breadth >= 4 && grants.keys.any(_heightened.contains)
              ? FindingWeight.priority
              : FindingWeight.review,
          categories: grants.keys,
          permissions: grants.values.expand((names) => names),
        ),
      );
    } else {
      final communications = grants.keys.where(_communications.contains);
      if (communications.isNotEmpty) {
        findings.add(
          AppSecurityFinding(
            AppSecurityRule.communications,
            FindingWeight.review,
            categories: communications,
            permissions: communications.expand((key) => grants[key]!),
          ),
        );
      }
      if (grants[PermissionCategory.backgroundLocation] case final names?) {
        findings.add(
          AppSecurityFinding(
            AppSecurityRule.backgroundLocation,
            FindingWeight.review,
            categories: [PermissionCategory.backgroundLocation],
            permissions: names,
          ),
        );
      }
    }

    final newlyGranted = {
      for (final change in changes)
        if (change.kind == PermissionChangeKind.granted) ?change.permission,
    };
    final newCategories = grants.keys
        .where((category) => grants[category]!.any(newlyGranted.contains))
        .toList();
    if (newCategories.isNotEmpty) {
      findings.add(
        AppSecurityFinding(
          AppSecurityRule.newGrants,
          _groupCount(newCategories) >= 2
              ? FindingWeight.priority
              : FindingWeight.review,
          categories: newCategories,
          permissions: newCategories
              .expand((category) => grants[category]!)
              .where(newlyGranted.contains),
        ),
      );
    }
    if (app.installer case final source?) {
      findings.add(
        AppSecurityFinding(
          AppSecurityRule.installer,
          FindingWeight.context,
          observedValue: source,
        ),
      );
    }
    if (app.version != null &&
        changes.any((change) => change.kind == PermissionChangeKind.version)) {
      findings.add(
        AppSecurityFinding(
          AppSecurityRule.versionChange,
          FindingWeight.context,
          observedValue: app.version,
        ),
      );
    }
    final incomplete =
        !review.complete ||
        review.sdk == null ||
        app.permissionsIncomplete ||
        unknown.isNotEmpty;
    if (incomplete) {
      findings.add(
        AppSecurityFinding(
          AppSecurityRule.incompletePermissions,
          FindingWeight.context,
          permissions: unknown,
        ),
      );
    }
    findings.sort((a, b) {
      final weight = a.weight.index.compareTo(b.weight.index);
      return weight != 0 ? weight : a.rule.index.compareTo(b.rule.index);
    });
    final priority = findings.any((f) => f.weight == FindingWeight.priority)
        ? AppReviewPriority.priorityReview
        : findings.any((f) => f.weight == FindingWeight.review)
        ? AppReviewPriority.reviewRecommended
        : incomplete
        ? AppReviewPriority.insufficientInformation
        : AppReviewPriority.noFlaggedIndicators;
    return AppSecurityAssessment(
      packageName: app.packageName,
      priority: priority,
      findings: findings,
      limitations: limitations,
      changes: changes,
      assessedAt: review.finishedAt,
    );
  }

  static int _groupCount(Iterable<PermissionCategory> categories) => {
    for (final category in categories)
      category == PermissionCategory.backgroundLocation
          ? PermissionCategory.location
          : category,
  }.length;
}
