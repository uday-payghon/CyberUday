import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../services/app_security_assessment.dart';
import 'permission_review_labels.dart';
import 'premium_citizen_style.dart';

String appReviewPriorityLabel(AppLocalizations l, AppReviewPriority priority) =>
    switch (priority) {
      AppReviewPriority.priorityReview => l.securityReviewPriority,
      AppReviewPriority.reviewRecommended => l.securityReviewReview,
      AppReviewPriority.insufficientInformation => l.securityReviewInsufficient,
      AppReviewPriority.noFlaggedIndicators => l.securityReviewNone,
    };

IconData appReviewPriorityIcon(AppReviewPriority priority) =>
    switch (priority) {
      AppReviewPriority.priorityReview => Icons.flag_outlined,
      AppReviewPriority.reviewRecommended => Icons.fact_check_outlined,
      AppReviewPriority.insufficientInformation => Icons.help_outline,
      AppReviewPriority.noFlaggedIndicators => Icons.remove_circle_outline,
    };

class AppSecuritySummary extends StatelessWidget {
  const AppSecuritySummary({
    super.key,
    required this.l,
    required this.report,
    required this.timestamp,
    required this.stale,
    required this.onFilter,
  });

  final AppLocalizations l;
  final AppSecurityReport report;
  final String timestamp;
  final bool stale;
  final ValueChanged<AppReviewPriority> onFilter;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        '${l.securityReviewAssessed}: ${report.assessments.length}',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      Text('${l.securityReviewTime}: $timestamp'),
      const SizedBox(height: 8),
      Text(l.securityReviewScope),
      if (stale || report.partial)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(stale ? l.securityReviewStale : l.securityReviewPartial),
        ),
      const SizedBox(height: 12),
      LayoutBuilder(
        builder: (context, constraints) {
          final columns =
              constraints.maxWidth < 300 ||
                  MediaQuery.textScalerOf(context).scale(12) >= 18
              ? 1
              : 2;
          final width = (constraints.maxWidth - (columns - 1) * 8) / columns;
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final priority in AppReviewPriority.values)
                SizedBox(
                  width: width,
                  child: CitizenSurface(
                    padding: EdgeInsets.zero,
                    child: InkWell(
                      borderRadius: CitizenPalette.radius,
                      onTap: () => onFilter(priority),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 84),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    appReviewPriorityIcon(priority),
                                    size: 19,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${report.counts[priority]}',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(appReviewPriorityLabel(l, priority)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ],
  );
}

class AppSecurityDetails extends StatelessWidget {
  const AppSecurityDetails({
    super.key,
    required this.l,
    required this.assessment,
    required this.stale,
  });

  final AppLocalizations l;
  final AppSecurityAssessment assessment;
  final bool stale;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      CitizenSectionTitle(
        l.securityReviewTitle,
        subtitle: l.securityReviewScope,
      ),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(appReviewPriorityIcon(assessment.priority)),
        title: Text(appReviewPriorityLabel(l, assessment.priority)),
        subtitle: Text(
          '${l.securityReviewFindingCount}: ${assessment.findings.length}',
        ),
      ),
      if (stale) Text(l.securityReviewStale),
      for (final finding in assessment.findings) _finding(context, finding),
      if (assessment.changes.isNotEmpty)
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          leading: const Icon(Icons.history),
          title: Text(l.permissionChanges),
          children: [
            for (final change in assessment.changes)
              ListTile(
                title: Text(permissionChangeLabel(l, change.kind)),
                subtitle: change.permission == null
                    ? null
                    : Text(change.permission!),
              ),
          ],
        ),
      ExpansionTile(
        tilePadding: EdgeInsets.zero,
        leading: const Icon(Icons.info_outline),
        title: Text(l.securityReviewLimitations),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final limitation in assessment.limitations)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(_limitation(limitation)),
            ),
          Text(l.securityReviewNotMeasured),
        ],
      ),
    ],
  );

  Widget _finding(BuildContext context, AppSecurityFinding finding) {
    final (title, why, use, action) = switch (finding.rule) {
      AppSecurityRule.broadAccess => (
        l.securityReviewBroad,
        l.securityReviewBroadWhy,
        l.securityReviewBroadUse,
        l.securityReviewReviewAction,
      ),
      AppSecurityRule.communications => (
        l.securityReviewCommunications,
        l.securityReviewCommunicationsWhy,
        l.securityReviewCommunicationsUse,
        l.securityReviewReviewAction,
      ),
      AppSecurityRule.backgroundLocation => (
        l.securityReviewBackground,
        l.securityReviewBackgroundWhy,
        l.securityReviewBackgroundUse,
        l.securityReviewReviewAction,
      ),
      AppSecurityRule.newGrants => (
        l.securityReviewNew,
        l.securityReviewNewWhy,
        l.securityReviewNewUse,
        l.securityReviewReviewAction,
      ),
      AppSecurityRule.installer => (
        l.securityReviewInstaller,
        l.securityReviewInstallerWhy,
        l.securityReviewInstallerUse,
        l.securityReviewInstallerAction,
      ),
      AppSecurityRule.versionChange => (
        l.securityReviewVersion,
        l.securityReviewVersionWhy,
        l.securityReviewVersionUse,
        l.securityReviewVersionAction,
      ),
      AppSecurityRule.incompletePermissions => (
        l.securityReviewGap,
        l.securityReviewGapWhy,
        l.securityReviewGapUse,
        l.securityReviewGapAction,
      ),
    };
    final observed = [
      for (final category in finding.categories)
        permissionPresentation(l, category).title,
      ...finding.permissions,
      ?finding.observedValue,
    ];
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 8),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      leading: Icon(switch (finding.weight) {
        FindingWeight.priority => Icons.flag_outlined,
        FindingWeight.review => Icons.fact_check_outlined,
        FindingWeight.context => Icons.info_outline,
      }),
      title: Text(title),
      subtitle: Text(
        '${finding.rule.id} · ${l.securityReviewRules} ${finding.ruleVersion}',
      ),
      children: [
        _explanation(
          context,
          l.securityReviewObserved,
          observed.isEmpty
              ? assessment.limitations
                    .where(
                      (value) =>
                          value.index <=
                          AppEvidenceLimitation.unknownGrant.index,
                    )
                    .map(_limitation)
                    .join('\n')
              : observed.join('\n'),
        ),
        _explanation(context, l.securityReviewWhy, why),
        _explanation(context, l.securityReviewLegitimate, use),
        _explanation(context, l.securityReviewAction, action),
        _explanation(
          context,
          l.securityReviewLimitations,
          l.securityReviewNotMeasured,
        ),
      ],
    );
  }

  Widget _explanation(BuildContext context, String title, String body) =>
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleSmall),
            Text(body),
          ],
        ),
      );

  String _limitation(AppEvidenceLimitation limitation) => switch (limitation) {
    AppEvidenceLimitation.partialInventory => l.securityReviewPartial,
    AppEvidenceLimitation.unknownAndroidVersion => l.securityReviewUnknownSdk,
    AppEvidenceLimitation.incompletePermissions =>
      l.securityReviewIncompletePermissions,
    AppEvidenceLimitation.unknownGrant => l.securityReviewUnknownGrant,
    AppEvidenceLimitation.unknownInstaller => l.securityReviewUnknownInstaller,
    AppEvidenceLimitation.unknownVersion => l.securityReviewUnknownVersion,
    AppEvidenceLimitation.noComparison => l.securityReviewNoComparison,
  };
}
