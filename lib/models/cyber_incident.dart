import 'threat_analysis.dart';

enum CyberIncidentCategory {
  financial,
  personalSocial,
  technical,
  privacy,
  other,
}

enum CyberIncidentSubtype {
  unknown,
  upiFraud,
  unauthorizedTransaction,
  bankingFraud,
  walletPaymentFraud,
  paymentLinkScam,
  otpSocialEngineering,
  credentialTheft,
  accountCompromise,
  identityMisuse,
  impersonation,
  deepfakeAbuse,
  blackmail,
  sextortion,
  harassment,
  extortion,
  malware,
  phishing,
  maliciousApplication,
  suspiciousFile,
  suspiciousUrl,
  compromisedDevice,
  dataExposure,
  unauthorizedDisclosure,
}

enum CyberIncidentSource {
  scanner,
  urlAnalysis,
  fileAnalysis,
  manualReport,
  bankSecure,
  suspiciousMessage,
  qrScan,
  ocrResult,
  assistantFuture,
  partnerFuture,
}

enum IncidentDetectionMethod {
  localStaticAnalysis,
  userAssertion,
  combinedLocalAndExternal,
  partnerSignal,
  unknown,
}

enum CyberIncidentLifecycleStatus {
  draft,
  created,
  analyzing,
  analysisComplete,
  analysisUnknown,
  analysisPartial,
  analysisFailed,
  actionRequired,
  protectionInProgress,
  reportPrepared,
  reportSubmitted,
  underReview,
  additionalInformationRequired,
  externalConfirmationPending,
  blocked,
  resolved,
  closed,
  closedWithoutConfirmation,
  cancelled,
}

/// Mirrors the analysis outcome without using it to calculate a new score.
enum IncidentAnalysisStatus {
  complete,
  partial,
  unknown,
  error,
  timeout,
  notConfigured,
}

enum IncidentEvidenceType {
  url,
  text,
  image,
  pdf,
  document,
  apk,
  archive,
  message,
  transactionRecord,
  other,
}

enum IncidentEvidenceSource {
  scanner,
  userSubmission,
  manualUpload,
  shareIntent,
  urlAnalysis,
  fileAnalysis,
  qrScan,
  ocrResult,
  partnerFuture,
  other,
}

enum IncidentEvidenceIntegrityStatus {
  present,
  hashMatch,
  hashMismatch,
  expired,
  unavailable,
  unverified,
}

enum IncidentFinancialRiskStatus {
  suspected,
  userReported,
  partnerRequested,
  partnerConfirmed,
  unknown,
}

enum IncidentPaymentChannel {
  upi,
  card,
  wallet,
  bankTransfer,
  paymentLink,
  other,
}

enum IncidentActionType {
  contactBank,
  reviewTransactions,
  secureAccount,
  enableTwoFactorAuthentication,
  preserveEvidence,
  stopContact,
  reportIncident,
  contactSupport,
}

enum IncidentActionStatus {
  recommended,
  accepted,
  inProgress,
  confirmed,
  declined,
  failed,
  unknown,
}

enum IncidentReportingState {
  notStarted,
  preparing,
  ready,
  submissionPending,
  submittedConfirmed,
  submissionUnconfirmed,
  rejected,
}

enum IncidentProtectionState {
  requested,
  accepted,
  inProgress,
  confirmed,
  failed,
  unknown,
}

enum IncidentActorType {
  citizen,
  system,
  support,
  expert,
  bankPartner,
  authority,
  administrator,
}

enum IncidentSensitivity { standard, sensitive, highlySensitive }

enum IncidentRetentionClass { shortLived, standard, caseEvidence, legalHold }

/// A trusted actor category plus an opaque internal reference.
class IncidentActorReference {
  IncidentActorReference({required this.type, required String reference})
    : reference = _requireOpaqueReference(reference, 'actor reference');

  final IncidentActorType type;
  final String reference;

  Map<String, Object?> toMap() => <String, Object?>{
    'type': type.name,
    'reference': reference,
  };
}

/// Preserves an authoritative analysis snapshot without re-running fusion.
class IncidentAnalysisReference {
  IncidentAnalysisReference({
    required String requestId,
    required this.status,
    required this.severity,
    required this.analyzedAt,
    this.riskScore,
    this.confidence,
    String? analysisReference,
    String? sha256,
  }) : requestId = _requireOpaqueReference(requestId, 'analysis request ID'),
       analysisReference = _optionalOpaqueReference(
         analysisReference,
         'analysis reference',
       ),
       sha256 = _optionalSha256(sha256) {
    if (riskScore != null && (riskScore! < 0 || riskScore! > 100)) {
      throw ArgumentError.value(
        riskScore,
        'riskScore',
        'must be between 0 and 100.',
      );
    }
    _requireUnitInterval(confidence, 'confidence');
  }

  final String requestId;
  final IncidentAnalysisStatus status;
  final ThreatVerdict severity;
  final int? riskScore;
  final double? confidence;
  final DateTime analyzedAt;
  final String? analysisReference;
  final String? sha256;

  Map<String, Object?> toMap() => <String, Object?>{
    'requestId': requestId,
    'status': status.name,
    'severity': severity.name,
    'riskScore': riskScore,
    'confidence': confidence,
    'analyzedAt': analyzedAt.toIso8601String(),
    'analysisReference': analysisReference,
    'sha256': sha256,
  };
}

class IncidentEvidenceMetadata {
  IncidentEvidenceMetadata({
    String? declaredMimeType,
    String? detectedMimeType,
    this.sizeBytes,
    this.typeMismatch = false,
  }) : declaredMimeType = _optionalMediaType(
         declaredMimeType,
         'declared MIME type',
       ),
       detectedMimeType = _optionalMediaType(
         detectedMimeType,
         'detected MIME type',
       ) {
    if (sizeBytes != null && sizeBytes! < 0) {
      throw ArgumentError.value(
        sizeBytes,
        'sizeBytes',
        'must not be negative.',
      );
    }
  }

  final String? declaredMimeType;
  final String? detectedMimeType;
  final int? sizeBytes;
  final bool typeMismatch;

  Map<String, Object?> toMap() => <String, Object?>{
    'declaredMimeType': declaredMimeType,
    'detectedMimeType': detectedMimeType,
    'sizeBytes': sizeBytes,
    'typeMismatch': typeMismatch,
  };
}

/// A reference to separately managed evidence. It never holds raw bytes.
class IncidentEvidenceReference {
  IncidentEvidenceReference({
    required String evidenceId,
    required this.type,
    required this.source,
    required this.integrityStatus,
    this.capturedAt,
    String? sha256,
    String? storageReference,
    IncidentEvidenceMetadata? metadata,
    this.retentionClass = IncidentRetentionClass.caseEvidence,
  }) : evidenceId = _requireOpaqueReference(evidenceId, 'evidence ID'),
       sha256 = _optionalSha256(sha256),
       storageReference = _optionalOpaqueReference(
         storageReference,
         'evidence storage reference',
       ),
       metadata = metadata ?? IncidentEvidenceMetadata();

  final String evidenceId;
  final IncidentEvidenceType type;
  final String? sha256;
  final IncidentEvidenceSource source;
  final DateTime? capturedAt;
  final IncidentEvidenceMetadata metadata;
  final String? storageReference;
  final IncidentEvidenceIntegrityStatus integrityStatus;
  final IncidentRetentionClass retentionClass;

  Map<String, Object?> toMap() => <String, Object?>{
    'evidenceId': evidenceId,
    'type': type.name,
    'sha256': sha256,
    'source': source.name,
    'capturedAt': capturedAt?.toIso8601String(),
    'metadata': metadata.toMap(),
    'storageReference': storageReference,
    'integrityStatus': integrityStatus.name,
    'retentionClass': retentionClass.name,
  };
}

/// Optional financial context. References must be masked or tokenized upstream.
class IncidentFinancialContext {
  IncidentFinancialContext({
    required this.riskStatus,
    this.estimatedAmountMinorUnits,
    this.currency,
    String? transactionReference,
    String? institutionReference,
    this.transactionTime,
    this.paymentChannel,
  }) : transactionReference = _optionalTransactionReference(
         transactionReference,
       ),
       institutionReference = _optionalOpaqueReference(
         institutionReference,
         'financial institution reference',
       ) {
    if (estimatedAmountMinorUnits != null && estimatedAmountMinorUnits! < 0) {
      throw ArgumentError.value(
        estimatedAmountMinorUnits,
        'estimatedAmountMinorUnits',
        'must not be negative.',
      );
    }
    if (estimatedAmountMinorUnits != null &&
        (currency == null || !RegExp(r'^[A-Z]{3}$').hasMatch(currency!))) {
      throw ArgumentError.value(
        currency,
        'currency',
        'must be an ISO 4217 code when an amount is present.',
      );
    }
  }

  final IncidentFinancialRiskStatus riskStatus;
  final int? estimatedAmountMinorUnits;
  final String? currency;
  final String? transactionReference;
  final String? institutionReference;
  final DateTime? transactionTime;
  final IncidentPaymentChannel? paymentChannel;

  Map<String, Object?> toMap() => <String, Object?>{
    'riskStatus': riskStatus.name,
    'estimatedAmountMinorUnits': estimatedAmountMinorUnits,
    'currency': currency,
    'transactionReference': transactionReference,
    'institutionReference': institutionReference,
    'transactionTime': transactionTime?.toIso8601String(),
    'paymentChannel': paymentChannel?.name,
  };
}

/// Coarse, optional jurisdiction context. Precise location is deliberately absent.
class IncidentJurisdictionContext {
  IncidentJurisdictionContext({
    this.countryCode,
    String? stateOrRegion,
    String? city,
    String? jurisdictionReference,
  }) : stateOrRegion = _optionalBoundedText(stateOrRegion, maxLength: 96),
       city = _optionalBoundedText(city, maxLength: 96),
       jurisdictionReference = _optionalOpaqueReference(
         jurisdictionReference,
         'jurisdiction reference',
       ) {
    if (countryCode != null && !RegExp(r'^[A-Z]{2}$').hasMatch(countryCode!)) {
      throw ArgumentError.value(
        countryCode,
        'countryCode',
        'must be an ISO 3166-1 alpha-2 code.',
      );
    }
  }

  final String? countryCode;
  final String? stateOrRegion;
  final String? city;
  final String? jurisdictionReference;

  Map<String, Object?> toMap() => <String, Object?>{
    'countryCode': countryCode,
    'stateOrRegion': stateOrRegion,
    'city': city,
    'jurisdictionReference': jurisdictionReference,
  };
}

/// A policy-created action reference. It cannot execute the action itself.
class IncidentActionReference {
  IncidentActionReference({
    required String actionId,
    required this.type,
    required this.status,
    required this.requiresUserConfirmation,
    required this.requiresExternalConfirmation,
    String? sourceReference,
    String? authoritativeConfirmationReference,
    this.createdAt,
  }) : actionId = _requireOpaqueReference(actionId, 'action ID'),
       sourceReference = _optionalOpaqueReference(
         sourceReference,
         'action source reference',
       ),
       authoritativeConfirmationReference = _optionalOpaqueReference(
         authoritativeConfirmationReference,
         'action confirmation reference',
       ) {
    if (status == IncidentActionStatus.confirmed &&
        requiresExternalConfirmation &&
        authoritativeConfirmationReference == null) {
      throw ArgumentError.value(
        authoritativeConfirmationReference,
        'authoritativeConfirmationReference',
        'is required for an externally confirmed action.',
      );
    }
  }

  final String actionId;
  final IncidentActionType type;
  final IncidentActionStatus status;
  final bool requiresUserConfirmation;
  final bool requiresExternalConfirmation;
  final String? sourceReference;
  final String? authoritativeConfirmationReference;
  final DateTime? createdAt;

  Map<String, Object?> toMap() => <String, Object?>{
    'actionId': actionId,
    'type': type.name,
    'status': status.name,
    'requiresUserConfirmation': requiresUserConfirmation,
    'requiresExternalConfirmation': requiresExternalConfirmation,
    'sourceReference': sourceReference,
    'authoritativeConfirmationReference': authoritativeConfirmationReference,
    'createdAt': createdAt?.toIso8601String(),
  };
}

/// Reporting metadata only. Submission references are never generated here.
class IncidentReportingReference {
  IncidentReportingReference({
    required this.state,
    String? authorityReference,
    String? submissionReference,
  }) : authorityReference = _optionalOpaqueReference(
         authorityReference,
         'authority reference',
       ),
       submissionReference = _optionalOpaqueReference(
         submissionReference,
         'submission reference',
       ) {
    if (state == IncidentReportingState.submittedConfirmed &&
        submissionReference == null) {
      throw ArgumentError.value(
        submissionReference,
        'submissionReference',
        'is required for a confirmed report submission.',
      );
    }
  }

  final IncidentReportingState state;
  final String? authorityReference;
  final String? submissionReference;

  Map<String, Object?> toMap() => <String, Object?>{
    'state': state.name,
    'authorityReference': authorityReference,
    'submissionReference': submissionReference,
  };
}

/// Labels the incident's sensitivity and retention without storing raw secrets.
class IncidentPrivacyMetadata {
  IncidentPrivacyMetadata({
    required this.sensitivity,
    required this.retentionClass,
    String? userNarrativeReference,
  }) : userNarrativeReference = _optionalOpaqueReference(
         userNarrativeReference,
         'user narrative reference',
       );

  final IncidentSensitivity sensitivity;
  final IncidentRetentionClass retentionClass;
  final String? userNarrativeReference;

  Map<String, Object?> toMap() => <String, Object?>{
    'sensitivity': sensitivity.name,
    'retentionClass': retentionClass.name,
    'userNarrativeReference': userNarrativeReference,
  };
}

/// Inert domain state for a citizen-owned cyber incident.
///
/// This type intentionally does not perform threat analysis, persistence,
/// network calls, external actions, or evidence handling.
class CyberIncident {
  CyberIncident({
    required String incidentId,
    required String userReference,
    required this.createdAt,
    required this.updatedAt,
    required this.createdBy,
    required this.updatedBy,
    required this.category,
    required this.source,
    required this.detectionMethod,
    required this.severity,
    required this.analysisStatus,
    required this.lifecycleStatus,
    required this.reporting,
    required this.privacy,
    required String sourceEventReference,
    required String idempotencyKey,
    this.subtype = CyberIncidentSubtype.unknown,
    this.classificationConfidence,
    this.analysis,
    List<IncidentEvidenceReference> evidenceReferences =
        const <IncidentEvidenceReference>[],
    this.financialContext,
    this.jurisdiction,
    List<IncidentActionReference> recommendedActions =
        const <IncidentActionReference>[],
    this.protectionState,
    String? protectionReference,
    List<String> timelineReferences = const <String>[],
    List<String> auditReferences = const <String>[],
    String? title,
    String? description,
  }) : incidentId = _requireOpaqueReference(incidentId, 'incident ID'),
       userReference = _requireOpaqueReference(userReference, 'user reference'),
       sourceEventReference = _requireOpaqueReference(
         sourceEventReference,
         'source event reference',
       ),
       idempotencyKey = _requireOpaqueReference(
         idempotencyKey,
         'idempotency key',
       ),
       protectionReference = _optionalOpaqueReference(
         protectionReference,
         'protection reference',
       ),
       title = _optionalSafeIncidentText(title, maxLength: 160),
       description = _optionalSafeIncidentText(description, maxLength: 500),
       evidenceReferences = List<IncidentEvidenceReference>.unmodifiable(
         evidenceReferences,
       ),
       recommendedActions = List<IncidentActionReference>.unmodifiable(
         recommendedActions,
       ),
       timelineReferences = _opaqueReferenceList(
         timelineReferences,
         'timeline reference',
       ),
       auditReferences = _opaqueReferenceList(
         auditReferences,
         'audit reference',
       ) {
    _requireUnitInterval(classificationConfidence, 'classificationConfidence');
    _requireAnalysisReferenceForSource(source, analysis);
    if (analysis != null && analysis!.severity != severity) {
      throw ArgumentError.value(
        severity,
        'severity',
        'must preserve the authoritative analysis severity.',
      );
    }
    if (analysis != null && analysis!.status != analysisStatus) {
      throw ArgumentError.value(
        analysisStatus,
        'analysisStatus',
        'must preserve the authoritative analysis status.',
      );
    }
    if (_isUncertainAnalysisStatus(analysisStatus) &&
        severity == ThreatVerdict.low) {
      throw ArgumentError.value(
        severity,
        'severity',
        'uncertain analysis cannot be represented as low risk.',
      );
    }
    if (protectionState == IncidentProtectionState.confirmed &&
        protectionReference == null) {
      throw ArgumentError.value(
        protectionReference,
        'protectionReference',
        'is required for confirmed protection.',
      );
    }
  }

  final String incidentId;
  final String userReference;
  final DateTime createdAt;
  final DateTime updatedAt;
  final IncidentActorReference createdBy;
  final IncidentActorReference updatedBy;
  final CyberIncidentCategory category;
  final CyberIncidentSubtype subtype;
  final CyberIncidentSource source;
  final IncidentDetectionMethod detectionMethod;
  final double? classificationConfidence;
  final ThreatVerdict severity;
  final IncidentAnalysisStatus analysisStatus;
  final IncidentAnalysisReference? analysis;
  final CyberIncidentLifecycleStatus lifecycleStatus;
  final String? title;
  final String? description;
  final List<IncidentEvidenceReference> evidenceReferences;
  final IncidentFinancialContext? financialContext;
  final IncidentJurisdictionContext? jurisdiction;
  final List<IncidentActionReference> recommendedActions;
  final IncidentProtectionState? protectionState;
  final String? protectionReference;
  final IncidentReportingReference reporting;
  final List<String> timelineReferences;
  final List<String> auditReferences;
  final IncidentPrivacyMetadata privacy;
  final String sourceEventReference;
  final String idempotencyKey;

  /// Hashes are exposed only from existing evidence references; no content is
  /// copied into the incident.
  List<String> get evidenceHashes => List<String>.unmodifiable(
    evidenceReferences
        .map((IncidentEvidenceReference evidence) => evidence.sha256)
        .whereType<String>(),
  );

  CyberIncident copyWith({
    DateTime? updatedAt,
    IncidentActorReference? updatedBy,
    CyberIncidentLifecycleStatus? lifecycleStatus,
    List<IncidentActionReference>? recommendedActions,
    IncidentProtectionState? protectionState,
    String? protectionReference,
    IncidentReportingReference? reporting,
    List<String>? timelineReferences,
    List<String>? auditReferences,
  }) => CyberIncident(
    incidentId: incidentId,
    userReference: userReference,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    createdBy: createdBy,
    updatedBy: updatedBy ?? this.updatedBy,
    category: category,
    subtype: subtype,
    source: source,
    detectionMethod: detectionMethod,
    classificationConfidence: classificationConfidence,
    severity: severity,
    analysisStatus: analysisStatus,
    analysis: analysis,
    lifecycleStatus: lifecycleStatus ?? this.lifecycleStatus,
    title: title,
    description: description,
    evidenceReferences: evidenceReferences,
    financialContext: financialContext,
    jurisdiction: jurisdiction,
    recommendedActions: recommendedActions ?? this.recommendedActions,
    protectionState: protectionState ?? this.protectionState,
    protectionReference: protectionReference ?? this.protectionReference,
    reporting: reporting ?? this.reporting,
    timelineReferences: timelineReferences ?? this.timelineReferences,
    auditReferences: auditReferences ?? this.auditReferences,
    privacy: privacy,
    sourceEventReference: sourceEventReference,
    idempotencyKey: idempotencyKey,
  );

  Map<String, Object?> toMap() => <String, Object?>{
    'incidentId': incidentId,
    'userReference': userReference,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'createdBy': createdBy.toMap(),
    'updatedBy': updatedBy.toMap(),
    'category': category.name,
    'subtype': subtype.name,
    'source': source.name,
    'detectionMethod': detectionMethod.name,
    'classificationConfidence': classificationConfidence,
    'severity': severity.name,
    'analysisStatus': analysisStatus.name,
    'analysis': analysis?.toMap(),
    'lifecycleStatus': lifecycleStatus.name,
    'title': title,
    'description': description,
    'evidenceReferences': evidenceReferences
        .map((IncidentEvidenceReference evidence) => evidence.toMap())
        .toList(growable: false),
    'financialContext': financialContext?.toMap(),
    'jurisdiction': jurisdiction?.toMap(),
    'recommendedActions': recommendedActions
        .map((IncidentActionReference action) => action.toMap())
        .toList(growable: false),
    'protectionState': protectionState?.name,
    'protectionReference': protectionReference,
    'reporting': reporting.toMap(),
    'timelineReferences': timelineReferences,
    'auditReferences': auditReferences,
    'privacy': privacy.toMap(),
    'sourceEventReference': sourceEventReference,
    'idempotencyKey': idempotencyKey,
  };
}

bool _isUncertainAnalysisStatus(IncidentAnalysisStatus status) =>
    switch (status) {
      IncidentAnalysisStatus.complete => false,
      IncidentAnalysisStatus.partial ||
      IncidentAnalysisStatus.unknown ||
      IncidentAnalysisStatus.error ||
      IncidentAnalysisStatus.timeout ||
      IncidentAnalysisStatus.notConfigured => true,
    };

final RegExp _opaqueReferenceExpression = RegExp(
  r'^[A-Za-z0-9][A-Za-z0-9._:-]{0,159}$',
);
final RegExp _sha256Expression = RegExp(r'^[a-fA-F0-9]{64}$');
final RegExp _mediaTypeExpression = RegExp(
  r'^[a-z0-9][a-z0-9.+-]{0,63}/[a-z0-9][a-z0-9.+-]{0,63}$',
);
final RegExp _sensitiveLabeledValueExpression = RegExp(
  r'\b(?:otp|one[ -]?time(?:[ -]?password)?|password|passcode|pin|cvv|cvc|api[ _-]?key|access[ _-]?token|authorization|bearer|secret)\b\s*(?:code\s*)?(?:is|:|=)\s*\S+',
  caseSensitive: false,
);
final RegExp _cardLikeNumberExpression = RegExp(r'\b(?:\d[ -]?){12,18}\d\b');
final RegExp _accountLikeTextExpression = RegExp(
  r'\b(?:bank\s+)?account(?:\s+(?:number|no\.?))?\s*(?:is|:|=)?\s*\d(?:[ -]?\d){8,17}\b',
  caseSensitive: false,
);
final RegExp _emailAddressExpression = RegExp(
  r'\b[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}\b',
  caseSensitive: false,
);
final RegExp _phoneNumberExpression = RegExp(
  r'(?<!\d)(?:\+?\d[ -]?){9,13}\d(?!\d)',
);
final RegExp _maskedTransactionReferenceExpression = RegExp(
  r'^[*Xx]{4,}[A-Za-z0-9._:-]{0,32}$',
);
final RegExp _numericTransactionReferenceExpression = RegExp(r'^\d{9,19}$');
final RegExp _labeledNumericTransactionReferenceExpression = RegExp(
  r'^(?:account|acct|card|iban|pan)[._:-]?\d{6,}$',
  caseSensitive: false,
);
final RegExp _credentialReferenceExpression = RegExp(
  r'(?:password|passcode|otp|pin|cvv|cvc|secret|(?:auth|access)[._:-]?token)',
  caseSensitive: false,
);

String _requireOpaqueReference(String value, String fieldName) {
  final String normalized = value.trim();
  if (!_opaqueReferenceExpression.hasMatch(normalized)) {
    throw ArgumentError.value(
      value,
      fieldName,
      'must be a bounded opaque reference.',
    );
  }
  return normalized;
}

String? _optionalOpaqueReference(String? value, String fieldName) {
  if (value == null || value.trim().isEmpty) return null;
  return _requireOpaqueReference(value, fieldName);
}

String? _optionalSha256(String? value) {
  if (value == null || value.trim().isEmpty) return null;
  final String normalized = value.trim().toLowerCase();
  if (!_sha256Expression.hasMatch(normalized)) {
    throw ArgumentError.value(value, 'sha256', 'must be a SHA-256 hex digest.');
  }
  return normalized;
}

String? _optionalMediaType(String? value, String fieldName) {
  if (value == null || value.trim().isEmpty) return null;
  final String normalized = value.trim().toLowerCase();
  if (!_mediaTypeExpression.hasMatch(normalized)) {
    throw ArgumentError.value(
      value,
      fieldName,
      'must be a controlled MIME type.',
    );
  }
  return normalized;
}

String? _optionalTransactionReference(String? value) {
  if (value == null || value.trim().isEmpty) return null;
  final String normalized = value.trim();
  if (_maskedTransactionReferenceExpression.hasMatch(normalized)) {
    return normalized;
  }
  final String reference = _requireOpaqueReference(
    normalized,
    'transaction reference',
  );
  final String digitsOnly = reference.replaceAll(RegExp(r'[-_.:]'), '');
  if (_numericTransactionReferenceExpression.hasMatch(digitsOnly) ||
      _labeledNumericTransactionReferenceExpression.hasMatch(reference) ||
      _credentialReferenceExpression.hasMatch(reference)) {
    throw ArgumentError.value(
      value,
      'transactionReference',
      'must be a masked or tokenized reference, not account or credential data.',
    );
  }
  return reference;
}

String _boundedSanitizedText(String value, {required int maxLength}) {
  final String sanitized = sanitizeThreatEvidenceText(
    value,
    maxLength: maxLength,
  );
  if (sanitized.isEmpty) {
    throw ArgumentError.value(value, 'text', 'must not be empty.');
  }
  return sanitized;
}

String? _optionalBoundedText(String? value, {required int maxLength}) {
  if (value == null || value.trim().isEmpty) return null;
  return _boundedSanitizedText(value, maxLength: maxLength);
}

String? _optionalSafeIncidentText(String? value, {required int maxLength}) {
  if (value == null || value.trim().isEmpty) return null;
  final String sanitized = _boundedSanitizedText(value, maxLength: maxLength);
  if (_containsSensitiveIncidentValue(sanitized)) {
    throw ArgumentError.value(
      value,
      'incident text',
      'must not contain personal, financial, or authentication secrets.',
    );
  }
  return sanitized;
}

bool _containsSensitiveIncidentValue(String value) =>
    _sensitiveLabeledValueExpression.hasMatch(value) ||
    _cardLikeNumberExpression.hasMatch(value) ||
    _accountLikeTextExpression.hasMatch(value) ||
    _emailAddressExpression.hasMatch(value) ||
    _phoneNumberExpression.hasMatch(value);

void _requireUnitInterval(double? value, String fieldName) {
  if (value != null && (!value.isFinite || value < 0 || value > 1)) {
    throw ArgumentError.value(value, fieldName, 'must be between 0 and 1.');
  }
}

void _requireAnalysisReferenceForSource(
  CyberIncidentSource source,
  IncidentAnalysisReference? analysis,
) {
  if (!_isAnalysisDerivedSource(source)) return;
  if (analysis == null || analysis.analysisReference == null) {
    throw ArgumentError.value(
      analysis?.analysisReference,
      'analysis',
      'analysis-derived incidents require an authoritative analysis reference.',
    );
  }
}

bool _isAnalysisDerivedSource(CyberIncidentSource source) => switch (source) {
  CyberIncidentSource.scanner ||
  CyberIncidentSource.urlAnalysis ||
  CyberIncidentSource.fileAnalysis ||
  CyberIncidentSource.qrScan ||
  CyberIncidentSource.ocrResult => true,
  CyberIncidentSource.manualReport ||
  CyberIncidentSource.bankSecure ||
  CyberIncidentSource.suspiciousMessage ||
  CyberIncidentSource.assistantFuture ||
  CyberIncidentSource.partnerFuture => false,
};

List<String> _opaqueReferenceList(List<String> values, String fieldName) {
  if (values.length > 128) {
    throw ArgumentError.value(
      values,
      fieldName,
      'must contain at most 128 references.',
    );
  }
  return List<String>.unmodifiable(
    values.map((String value) => _requireOpaqueReference(value, fieldName)),
  );
}
