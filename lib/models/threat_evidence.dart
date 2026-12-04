enum EvidenceCategory {
  url,
  domain,
  ip,
  file,
  structure,
  permission,
  behavior,
  activeContent,
  threatIntelligence,
  metadata,
  validation,
  content,
  reputationCorrelation,
}

enum EvidenceSeverity { info, low, medium, high, critical }

/// A structured evidence item capturing discrete signals from local analyzers,
/// threat intelligence providers, or correlation logic.
class ThreatEvidenceItem {
  ThreatEvidenceItem({
    required String source,
    required this.category,
    required this.severity,
    required this.confidence,
    required String explanation,
    required this.isLocal,
    this.correlationContribution = 0,
    Map<String, String> metadata = const <String, String>{},
  }) : assert(confidence >= 0 && confidence <= 1),
       source = sanitizeThreatEvidenceText(source, maxLength: 96),
       explanation = sanitizeThreatEvidenceText(explanation),
       metadata = Map<String, String>.unmodifiable(
         metadata.map(
           (String key, String value) => MapEntry<String, String>(
             sanitizeThreatEvidenceText(key, maxLength: 48),
             sanitizeThreatEvidenceText(value, maxLength: 96),
           ),
         ),
       );

  final String source;
  final EvidenceCategory category;
  final EvidenceSeverity severity;
  final double confidence;
  final String explanation;
  final bool isLocal;
  final int correlationContribution;

  /// Small, non-sensitive attributes only. Evidence payloads never hold file
  /// bytes, local references, credentials, or a provider request payload.
  final Map<String, String> metadata;

  bool get isExternal => !isLocal;

  Map<String, Object?> toMap() => <String, Object?>{
    'source': source,
    'category': category.name,
    'severity': severity.name,
    'confidence': confidence,
    'explanation': explanation,
    'isLocal': isLocal,
    'correlationContribution': correlationContribution,
    'metadata': metadata,
  };
}

/// Evidence is designed for a citizen-facing result and must not become a
/// secondary channel for local paths, raw references, or credentials.
String sanitizeThreatEvidenceText(String value, {int maxLength = 240}) {
  String sanitized = value.trim();
  sanitized = sanitized.replaceAll(
    RegExp(r'(?:https?|content|file)://\S+', caseSensitive: false),
    '[redacted reference]',
  );
  sanitized = sanitized.replaceAll(
    RegExp(r'(?:/Users/|/tmp/|/data/)[^\s;]+', caseSensitive: false),
    '[redacted path]',
  );
  sanitized = sanitized.replaceAll(
    RegExp(
      r'\b(api[_-]?key|authorization|bearer|token|secret|password)\s*[:=]\s*[^\s;]+',
      caseSensitive: false,
    ),
    r'$1=[redacted]',
  );
  return sanitized.length <= maxLength
      ? sanitized
      : '${sanitized.substring(0, maxLength - 3)}...';
}

enum ReputationCorrelationStatus {
  confirmedThreat,
  externalThreatElevated,
  conflictingEvidence,
  localThreatPrevalent,
  benignConsensus,
  unverified,
  partialUncertain,
}

/// The result of correlating local analysis evidence with threat intelligence
/// reputation lookups.
class ThreatReputationCorrelation {
  const ThreatReputationCorrelation({
    required this.status,
    required this.scoreAdjustment,
    required this.confidenceAdjustment,
    required this.hasConflict,
    required this.correlationNotes,
    required this.evidenceItems,
    required this.isExternalIntelligencePresent,
    required this.hasActionableIntelligence,
    this.conflictExplanation,
  });

  final ReputationCorrelationStatus status;
  final int scoreAdjustment;
  final double confidenceAdjustment;
  final bool hasConflict;
  final String? conflictExplanation;
  final List<String> correlationNotes;
  final List<ThreatEvidenceItem> evidenceItems;
  final bool isExternalIntelligencePresent;
  final bool hasActionableIntelligence;
}
