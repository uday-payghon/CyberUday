import 'dart:math' as math;

import '../models/threat_analysis.dart';
import '../models/threat_intelligence.dart';
import 'share_threat_analysis_service.dart';

/// Pure, deterministic correlation layer that correlates local threat analysis
/// evidence with external threat intelligence results.
///
/// This layer performs NO network operations and holds NO credentials. It consumes
/// only structured [ThreatIntelligenceResult]s and local [ShareThreatAnalysis] evidence.
class ThreatReputationCorrelator {
  const ThreatReputationCorrelator();

  ThreatReputationCorrelation correlate({
    required ThreatAnalysisRequest request,
    required ShareThreatAnalysis analysis,
    required ThreatFeatures features,
    required List<ThreatIntelligenceResult> threatIntelligenceResults,
  }) {
    final List<ThreatEvidenceItem> evidenceItems = <ThreatEvidenceItem>[];

    // 1. Extract local evidence items
    _extractLocalEvidence(analysis, features, evidenceItems);

    // 2. Extract external threat intelligence evidence items
    _extractExternalEvidence(threatIntelligenceResults, evidenceItems);

    // 3. Classify external intelligence results
    final List<ThreatIntelligenceResult> externalMalicious =
        threatIntelligenceResults
            .where(
              (ThreatIntelligenceResult r) =>
                  r.status == ThreatIntelligenceStatus.malicious,
            )
            .toList(growable: false);
    final List<ThreatIntelligenceResult> externalSuspicious =
        threatIntelligenceResults
            .where(
              (ThreatIntelligenceResult r) =>
                  r.status == ThreatIntelligenceStatus.suspicious,
            )
            .toList(growable: false);
    final List<ThreatIntelligenceResult> externalClean =
        threatIntelligenceResults
            .where(
              (ThreatIntelligenceResult r) =>
                  r.status == ThreatIntelligenceStatus.clean,
            )
            .toList(growable: false);
    final List<ThreatIntelligenceResult> externalTimeout =
        threatIntelligenceResults
            .where(
              (ThreatIntelligenceResult r) =>
                  r.status == ThreatIntelligenceStatus.timeout,
            )
            .toList(growable: false);
    final List<ThreatIntelligenceResult> externalError =
        threatIntelligenceResults
            .where(
              (ThreatIntelligenceResult r) =>
                  r.status == ThreatIntelligenceStatus.error,
            )
            .toList(growable: false);
    final List<ThreatIntelligenceResult> externalNotConfigured =
        threatIntelligenceResults
            .where(
              (ThreatIntelligenceResult r) =>
                  r.status == ThreatIntelligenceStatus.notConfigured,
            )
            .toList(growable: false);
    final double maxMaliciousConfidence = externalMalicious.isEmpty
        ? 0.0
        : externalMalicious
              .map(
                (ThreatIntelligenceResult result) => result.confidence ?? 0.85,
              )
              .reduce(math.max);

    final bool isExternalPresent = threatIntelligenceResults.isNotEmpty;
    final bool hasActionableExternal =
        externalMalicious.isNotEmpty || externalSuspicious.isNotEmpty;

    // 4. Classify local analysis posture
    final bool localHasThreats =
        analysis.status == ShareAnalysisStatus.highRisk ||
        analysis.status == ShareAnalysisStatus.suspicious ||
        analysis.risk == ShareThreatRisk.highRisk ||
        analysis.risk == ShareThreatRisk.suspicious ||
        analysis.indicators.isNotEmpty;
    final bool localIsSafe =
        analysis.status == ShareAnalysisStatus.safe &&
        analysis.indicators.isEmpty &&
        analysis.risk == ShareThreatRisk.safe;
    final bool localIsPartial = analysis.status == ShareAnalysisStatus.partial;

    final ReputationCorrelationStatus status;
    final int scoreAdjustment;
    final double confidenceAdjustment;
    final bool hasConflict;
    final String? conflictExplanation;
    final List<String> correlationNotes = <String>[];

    if (localIsPartial) {
      status = ReputationCorrelationStatus.partialUncertain;
      if (externalMalicious.isNotEmpty) {
        scoreAdjustment = maxMaliciousConfidence >= 0.7 ? 85 : 65;
        confidenceAdjustment = 0.10;
        hasConflict = false;
        conflictExplanation = null;
        correlationNotes.add(
          'Partial local analysis reinforced by external malicious threat intelligence.',
        );
      } else if (externalSuspicious.isNotEmpty) {
        scoreAdjustment = 55;
        confidenceAdjustment = 0.05;
        hasConflict = false;
        conflictExplanation = null;
        correlationNotes.add(
          'Partial local analysis accompanied by external suspicious reputation.',
        );
      } else if (externalClean.isNotEmpty) {
        scoreAdjustment = 0;
        confidenceAdjustment = 0.0;
        hasConflict = true;
        conflictExplanation =
            'External intelligence reported clean reputation, but local analysis is incomplete/partial and cannot be declared safe.';
        correlationNotes.add(
          'External intelligence reports clean reputation; however, partial analysis remains uncertain and is not marked safe.',
        );
      } else if (externalTimeout.isNotEmpty || externalError.isNotEmpty) {
        scoreAdjustment = 0;
        confidenceAdjustment = 0.0;
        hasConflict = false;
        conflictExplanation = null;
        correlationNotes.add(
          'Threat intelligence request timed out or encountered an error during partial analysis.',
        );
      } else {
        scoreAdjustment = 0;
        confidenceAdjustment = 0.0;
        hasConflict = false;
        conflictExplanation = null;
        correlationNotes.add(
          'Local analysis is partial; no conclusive safe verdict can be assigned.',
        );
      }
    } else if (localHasThreats) {
      if (externalMalicious.isNotEmpty) {
        status = ReputationCorrelationStatus.confirmedThreat;
        scoreAdjustment = 20;
        confidenceAdjustment = 0.10;
        hasConflict = false;
        conflictExplanation = null;
        correlationNotes.add(
          'Threat indicators independently confirmed by local static analysis and external threat intelligence.',
        );
      } else if (externalSuspicious.isNotEmpty) {
        status = ReputationCorrelationStatus.confirmedThreat;
        scoreAdjustment = 10;
        confidenceAdjustment = 0.05;
        hasConflict = false;
        conflictExplanation = null;
        correlationNotes.add(
          'Local suspicious indicators reinforced by external suspicious reputation.',
        );
      } else if (externalClean.isNotEmpty) {
        status = ReputationCorrelationStatus.conflictingEvidence;
        scoreAdjustment = 0;
        confidenceAdjustment = 0.0;
        hasConflict = true;
        conflictExplanation =
            'External intelligence reported clean reputation, but local analysis identified suspicious indicators. Local indicators take precedence.';
        correlationNotes.add(
          'Conflicting evidence: external reputation is clean, but local analysis discovered active threat indicators. Local findings are preserved.',
        );
      } else if (externalTimeout.isNotEmpty || externalError.isNotEmpty) {
        status = ReputationCorrelationStatus.localThreatPrevalent;
        scoreAdjustment = 0;
        confidenceAdjustment = 0.0;
        hasConflict = false;
        conflictExplanation = null;
        correlationNotes.add(
          'Threat intelligence was unavailable (timeout/error). Strong local threat indicators remain active.',
        );
      } else {
        status = ReputationCorrelationStatus.localThreatPrevalent;
        scoreAdjustment = 0;
        confidenceAdjustment = 0.0;
        hasConflict = false;
        conflictExplanation = null;
        correlationNotes.add(
          'Threat indicators identified through local static analysis.',
        );
      }
    } else if (localIsSafe) {
      if (externalMalicious.isNotEmpty) {
        status = ReputationCorrelationStatus.externalThreatElevated;
        scoreAdjustment = maxMaliciousConfidence >= 0.7 ? 70 : 50;
        confidenceAdjustment = 0.15;
        hasConflict = true;
        conflictExplanation =
            'Local checks found no obvious static threat, but external threat intelligence flagged a malicious reputation.';
        correlationNotes.add(
          'Risk elevated due to confirmed external threat intelligence reputation.',
        );
      } else if (externalSuspicious.isNotEmpty) {
        status = ReputationCorrelationStatus.externalThreatElevated;
        scoreAdjustment = 40;
        confidenceAdjustment = 0.10;
        hasConflict = true;
        conflictExplanation =
            'Local checks found no obvious static threat, but external threat intelligence reported suspicious reputation.';
        correlationNotes.add(
          'Caution advised based on external suspicious reputation signals.',
        );
      } else if (externalClean.isNotEmpty) {
        status = ReputationCorrelationStatus.benignConsensus;
        scoreAdjustment = 0;
        confidenceAdjustment = 0.05;
        hasConflict = false;
        conflictExplanation = null;
        correlationNotes.add(
          'No threats detected by local analyzers or external intelligence.',
        );
      } else {
        status = ReputationCorrelationStatus.unverified;
        scoreAdjustment = 0;
        confidenceAdjustment = 0.0;
        hasConflict = false;
        conflictExplanation = null;
        correlationNotes.add(
          externalNotConfigured.isNotEmpty
              ? 'External threat intelligence is not configured; result is based on local analysis only.'
              : 'Local checks completed with no threat indicators found.',
        );
      }
    } else {
      // localIsUnavailableOrError
      if (externalMalicious.isNotEmpty) {
        status = ReputationCorrelationStatus.externalThreatElevated;
        scoreAdjustment = maxMaliciousConfidence >= 0.7 ? 85 : 65;
        confidenceAdjustment = 0.70;
        hasConflict = false;
        conflictExplanation = null;
        correlationNotes.add(
          'Local analyzer was unavailable, but external intelligence identified known malicious reputation.',
        );
      } else if (externalSuspicious.isNotEmpty) {
        status = ReputationCorrelationStatus.externalThreatElevated;
        scoreAdjustment = 55;
        confidenceAdjustment = 0.55;
        hasConflict = false;
        conflictExplanation = null;
        correlationNotes.add(
          'Local analyzer was unavailable, but external intelligence identified suspicious reputation.',
        );
      } else {
        status = ReputationCorrelationStatus.unverified;
        scoreAdjustment = 0;
        confidenceAdjustment = 0.0;
        hasConflict = false;
        conflictExplanation = null;
        correlationNotes.add(
          'Analysis unavailable or unverified. No safe verdict assigned.',
        );
      }
    }

    if (hasConflict && conflictExplanation != null) {
      evidenceItems.add(
        ThreatEvidenceItem(
          source: 'Reputation Correlation',
          category: EvidenceCategory.reputationCorrelation,
          severity: EvidenceSeverity.medium,
          confidence: 0.85,
          explanation: conflictExplanation,
          isLocal: true,
          correlationContribution: 0,
        ),
      );
    }

    return ThreatReputationCorrelation(
      status: status,
      scoreAdjustment: scoreAdjustment,
      confidenceAdjustment: confidenceAdjustment,
      hasConflict: hasConflict,
      conflictExplanation: conflictExplanation,
      correlationNotes: List<String>.unmodifiable(correlationNotes),
      evidenceItems: List<ThreatEvidenceItem>.unmodifiable(evidenceItems),
      isExternalIntelligencePresent: isExternalPresent,
      hasActionableIntelligence: hasActionableExternal,
    );
  }

  void _extractLocalEvidence(
    ShareThreatAnalysis analysis,
    ThreatFeatures features,
    List<ThreatEvidenceItem> items,
  ) {
    for (final String indicator in analysis.indicators) {
      final String lower = indicator.toLowerCase();
      final EvidenceCategory category;
      final EvidenceSeverity severity;

      if (lower.contains('pdf') ||
          lower.contains('active_content') ||
          lower.contains('javascript') ||
          lower.contains('embedded_file') ||
          lower.contains('launch_action')) {
        category = EvidenceCategory.activeContent;
        severity = EvidenceSeverity.high;
      } else if (lower.contains('apk_perm') ||
          lower.contains('apk_device_admin') ||
          lower.contains('permission')) {
        category = EvidenceCategory.permission;
        severity = EvidenceSeverity.high;
      } else if (lower.contains('apk_accessibility') ||
          lower.contains('apk_persistence') ||
          lower.contains('apk_dynamic') ||
          lower.contains('apk_shell')) {
        category = EvidenceCategory.behavior;
        severity = EvidenceSeverity.high;
      } else if (lower.contains('archive_bomb') ||
          lower.contains('compression_ratio') ||
          lower.contains('archive_nested')) {
        category = EvidenceCategory.structure;
        severity = EvidenceSeverity.high;
      } else if (lower.contains('executable') || lower.contains('apk_source')) {
        category = EvidenceCategory.file;
        severity = EvidenceSeverity.medium;
      } else if (lower.contains('url') ||
          lower.contains('domain') ||
          lower.contains('hostname') ||
          lower.contains('link')) {
        category = EvidenceCategory.url;
        severity = analysis.risk == ShareThreatRisk.highRisk
            ? EvidenceSeverity.high
            : EvidenceSeverity.medium;
      } else if (lower.contains('phishing') ||
          lower.contains('credential') ||
          lower.contains('password') ||
          lower.contains('otp') ||
          lower.contains('urgent')) {
        category = EvidenceCategory.content;
        severity = EvidenceSeverity.high;
      } else {
        category = EvidenceCategory.validation;
        severity = analysis.risk == ShareThreatRisk.highRisk
            ? EvidenceSeverity.high
            : (analysis.risk == ShareThreatRisk.suspicious
                  ? EvidenceSeverity.medium
                  : EvidenceSeverity.info);
      }

      items.add(
        ThreatEvidenceItem(
          source: analysis.analyzerName,
          category: category,
          severity: severity,
          confidence: 0.85,
          explanation: sanitizeThreatEvidenceText(indicator),
          isLocal: true,
        ),
      );
    }
  }

  void _extractExternalEvidence(
    List<ThreatIntelligenceResult> results,
    List<ThreatEvidenceItem> items,
  ) {
    for (final ThreatIntelligenceResult result in results) {
      final EvidenceSeverity severity = switch (result.status) {
        ThreatIntelligenceStatus.malicious => EvidenceSeverity.high,
        ThreatIntelligenceStatus.suspicious => EvidenceSeverity.medium,
        ThreatIntelligenceStatus.clean => EvidenceSeverity.low,
        _ => EvidenceSeverity.info,
      };

      final int contribution = switch (result.status) {
        ThreatIntelligenceStatus.malicious =>
          (result.confidence ?? 0.85) >= 0.7 ? 20 : 10,
        ThreatIntelligenceStatus.suspicious => 8,
        _ => 0,
      };

      final String evidence = result.matchedEvidence
          .map(sanitizeThreatEvidenceText)
          .where((String value) => value.isNotEmpty)
          .join('; ');
      final String explanation = sanitizeThreatEvidenceText(
        'Threat intelligence (${result.providerName}): '
        '${result.status.name.toUpperCase()}${evidence.isNotEmpty ? ' - $evidence' : ''}',
      );

      items.add(
        ThreatEvidenceItem(
          source: result.providerName,
          category: EvidenceCategory.threatIntelligence,
          severity: severity,
          confidence:
              result.confidence ??
              (result.status == ThreatIntelligenceStatus.malicious
                  ? 0.85
                  : (result.status == ThreatIntelligenceStatus.suspicious
                        ? 0.60
                        : 0.50)),
          explanation: explanation,
          isLocal: false,
          correlationContribution: contribution,
          metadata: <String, String>{
            'indicatorType': result.indicatorType.name,
            'status': result.status.name,
            'fromCache': result.fromCache.toString(),
          },
        ),
      );
    }
  }
}
