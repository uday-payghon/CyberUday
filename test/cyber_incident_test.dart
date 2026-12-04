import 'package:cyberuday/models/cyber_incident.dart';
import 'package:cyberuday/models/threat_analysis.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final DateTime createdAt = DateTime.utc(2026, 9, 6, 12);

  IncidentActorReference citizenActor() => IncidentActorReference(
    type: IncidentActorType.citizen,
    reference: 'user_123',
  );

  IncidentAnalysisReference completeHighAnalysis() => IncidentAnalysisReference(
    requestId: 'analysis_456',
    analysisReference: 'analysis_456_v1',
    status: IncidentAnalysisStatus.complete,
    severity: ThreatVerdict.high,
    riskScore: 88,
    confidence: 0.91,
    analyzedAt: createdAt,
    sha256: 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
  );

  IncidentEvidenceReference evidence() => IncidentEvidenceReference(
    evidenceId: 'evidence_789',
    type: IncidentEvidenceType.url,
    source: IncidentEvidenceSource.urlAnalysis,
    integrityStatus: IncidentEvidenceIntegrityStatus.hashMatch,
    sha256: 'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb',
    capturedAt: createdAt,
    metadata: IncidentEvidenceMetadata(
      declaredMimeType: 'text/plain',
      detectedMimeType: 'text/plain',
      sizeBytes: 128,
    ),
    storageReference: 'evidence_store_789',
  );

  CyberIncident incident({
    ThreatVerdict severity = ThreatVerdict.high,
    IncidentAnalysisStatus analysisStatus = IncidentAnalysisStatus.complete,
    IncidentAnalysisReference? analysis,
    List<IncidentEvidenceReference>? evidenceReferences,
    CyberIncidentSource source = CyberIncidentSource.scanner,
    double? classificationConfidence,
    bool omitAnalysis = false,
    IncidentProtectionState? protectionState,
    String? protectionReference,
    IncidentReportingReference? reporting,
    String? title,
    String? description,
  }) => CyberIncident(
    incidentId: 'incident_123',
    userReference: 'user_123',
    createdAt: createdAt,
    updatedAt: createdAt,
    createdBy: citizenActor(),
    updatedBy: citizenActor(),
    category: CyberIncidentCategory.technical,
    subtype: CyberIncidentSubtype.phishing,
    source: source,
    detectionMethod: IncidentDetectionMethod.localStaticAnalysis,
    classificationConfidence: classificationConfidence,
    severity: severity,
    analysisStatus: analysisStatus,
    analysis: omitAnalysis ? null : analysis ?? completeHighAnalysis(),
    lifecycleStatus: CyberIncidentLifecycleStatus.actionRequired,
    reporting:
        reporting ??
        IncidentReportingReference(state: IncidentReportingState.notStarted),
    privacy: IncidentPrivacyMetadata(
      sensitivity: IncidentSensitivity.sensitive,
      retentionClass: IncidentRetentionClass.caseEvidence,
      userNarrativeReference: 'narrative_123',
    ),
    sourceEventReference: 'share_event_123',
    idempotencyKey: 'incident_create_123',
    evidenceReferences:
        evidenceReferences ?? <IncidentEvidenceReference>[evidence()],
    recommendedActions: <IncidentActionReference>[
      IncidentActionReference(
        actionId: 'action_123',
        type: IncidentActionType.stopContact,
        status: IncidentActionStatus.recommended,
        requiresUserConfirmation: true,
        requiresExternalConfirmation: false,
        sourceReference: 'policy_1',
      ),
    ],
    protectionState: protectionState,
    protectionReference: protectionReference,
    timelineReferences: const <String>['timeline_1'],
    auditReferences: const <String>['audit_1'],
    title: title,
    description: description,
  );

  test('constructs a stable, typed incident with authoritative analysis', () {
    final CyberIncident result = incident();

    expect(result.incidentId, 'incident_123');
    expect(result.userReference, 'user_123');
    expect(result.category, CyberIncidentCategory.technical);
    expect(result.subtype, CyberIncidentSubtype.phishing);
    expect(result.lifecycleStatus, CyberIncidentLifecycleStatus.actionRequired);
    expect(result.severity, ThreatVerdict.high);
    expect(result.analysis?.requestId, 'analysis_456');
    expect(result.analysis?.riskScore, 88);
    expect(result.analysis?.confidence, 0.91);
  });

  test('keeps severity and lifecycle status independent', () {
    final CyberIncident result = incident();

    expect(result.severity, ThreatVerdict.high);
    expect(result.lifecycleStatus, CyberIncidentLifecycleStatus.actionRequired);
    expect(
      result.lifecycleStatus,
      isNot(CyberIncidentLifecycleStatus.resolved),
    );
  });

  test(
    'preserves unknown and not-configured analysis without low fallback',
    () {
      final IncidentAnalysisReference unknownAnalysis =
          IncidentAnalysisReference(
            requestId: 'analysis_unknown',
            analysisReference: 'analysis_unknown_v1',
            status: IncidentAnalysisStatus.notConfigured,
            severity: ThreatVerdict.unknown,
            analyzedAt: createdAt,
          );
      final CyberIncident result = incident(
        severity: ThreatVerdict.unknown,
        analysisStatus: IncidentAnalysisStatus.notConfigured,
        analysis: unknownAnalysis,
      );

      expect(result.analysisStatus, IncidentAnalysisStatus.notConfigured);
      expect(result.severity, ThreatVerdict.unknown);
      expect(result.severity, isNot(ThreatVerdict.low));
    },
  );

  test('rejects a low severity for incomplete analysis', () {
    expect(
      () => incident(
        severity: ThreatVerdict.low,
        analysisStatus: IncidentAnalysisStatus.timeout,
        analysis: IncidentAnalysisReference(
          requestId: 'analysis_timeout',
          analysisReference: 'analysis_timeout_v1',
          status: IncidentAnalysisStatus.timeout,
          severity: ThreatVerdict.low,
          analyzedAt: createdAt,
        ),
      ),
      throwsArgumentError,
    );
  });

  test('rejects a severity or status that disagrees with analysis', () {
    expect(() => incident(severity: ThreatVerdict.medium), throwsArgumentError);
    expect(
      () => incident(analysisStatus: IncidentAnalysisStatus.partial),
      throwsArgumentError,
    );
  });

  test('enforces production-safe numeric bounds', () {
    expect(
      () => IncidentAnalysisReference(
        requestId: 'analysis_invalid_score',
        status: IncidentAnalysisStatus.complete,
        severity: ThreatVerdict.medium,
        riskScore: 101,
        analyzedAt: createdAt,
      ),
      throwsArgumentError,
    );
    expect(
      () => CyberIncident(
        incidentId: 'incident_invalid_confidence',
        userReference: 'user_123',
        createdAt: createdAt,
        updatedAt: createdAt,
        createdBy: citizenActor(),
        updatedBy: citizenActor(),
        category: CyberIncidentCategory.other,
        source: CyberIncidentSource.manualReport,
        detectionMethod: IncidentDetectionMethod.userAssertion,
        classificationConfidence: 1.1,
        severity: ThreatVerdict.unknown,
        analysisStatus: IncidentAnalysisStatus.notConfigured,
        lifecycleStatus: CyberIncidentLifecycleStatus.draft,
        reporting: IncidentReportingReference(
          state: IncidentReportingState.notStarted,
        ),
        privacy: IncidentPrivacyMetadata(
          sensitivity: IncidentSensitivity.standard,
          retentionClass: IncidentRetentionClass.shortLived,
        ),
        sourceEventReference: 'manual_event_123',
        idempotencyKey: 'incident_create_invalid_confidence',
      ),
      throwsArgumentError,
    );
    expect(
      () => IncidentAnalysisReference(
        requestId: 'analysis_nan_confidence',
        analysisReference: 'analysis_nan_confidence_v1',
        status: IncidentAnalysisStatus.complete,
        severity: ThreatVerdict.medium,
        confidence: double.nan,
        analyzedAt: createdAt,
      ),
      throwsArgumentError,
    );
    expect(
      () => incident(classificationConfidence: double.infinity),
      throwsArgumentError,
    );
  });

  test('preserves evidence references, hashes, and typed metadata', () {
    final IncidentEvidenceReference result = IncidentEvidenceReference(
      evidenceId: 'evidence_sanitized',
      type: IncidentEvidenceType.document,
      source: IncidentEvidenceSource.manualUpload,
      integrityStatus: IncidentEvidenceIntegrityStatus.unverified,
      metadata: IncidentEvidenceMetadata(
        declaredMimeType: 'application/pdf',
        detectedMimeType: 'application/pdf',
        sizeBytes: 512,
      ),
    );
    final CyberIncident model = incident(
      evidenceReferences: <IncidentEvidenceReference>[evidence(), result],
    );

    expect(model.evidenceReferences, hasLength(2));
    expect(model.evidenceHashes, <String>[
      'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb',
    ]);
    expect(result.metadata.detectedMimeType, 'application/pdf');
    expect(
      () => model.evidenceReferences.add(evidence()),
      throwsUnsupportedError,
    );
  });

  test('uses opaque references instead of raw storage paths', () {
    expect(
      () => IncidentEvidenceReference(
        evidenceId: 'evidence_path',
        type: IncidentEvidenceType.pdf,
        source: IncidentEvidenceSource.manualUpload,
        integrityStatus: IncidentEvidenceIntegrityStatus.present,
        storageReference: 'file:///private/document.pdf',
      ),
      throwsArgumentError,
    );
  });

  test('rejects sensitive incident text and arbitrary metadata values', () {
    expect(() => incident(description: 'OTP: 123456'), throwsArgumentError);
    expect(
      () => IncidentEvidenceMetadata(detectedMimeType: 'otp: 123456'),
      throwsArgumentError,
    );
  });

  test('accepts safe bounded incident text and typed evidence metadata', () {
    final CyberIncident result = incident(
      title: 'Suspicious payment link',
      description: 'The sender requested verification through a payment link.',
    );

    expect(result.title, 'Suspicious payment link');
    expect(result.evidenceReferences.single.metadata.sizeBytes, 128);
  });

  test('rejects unmasked transaction-like references', () {
    expect(
      () => IncidentFinancialContext(
        riskStatus: IncidentFinancialRiskStatus.userReported,
        transactionReference: '1234567890123456',
      ),
      throwsArgumentError,
    );
  });

  test('accepts masked and tokenized transaction references', () {
    expect(
      IncidentFinancialContext(
        riskStatus: IncidentFinancialRiskStatus.userReported,
        transactionReference: '****1234',
      ).transactionReference,
      '****1234',
    );
    expect(
      IncidentFinancialContext(
        riskStatus: IncidentFinancialRiskStatus.partnerRequested,
        transactionReference: 'txn_token_abc123',
      ).transactionReference,
      'txn_token_abc123',
    );
  });

  test('requires an authoritative analysis reference for analysis sources', () {
    expect(() => incident(omitAnalysis: true), throwsArgumentError);
    expect(
      () => incident(
        analysis: IncidentAnalysisReference(
          requestId: 'analysis_missing_ref',
          status: IncidentAnalysisStatus.complete,
          severity: ThreatVerdict.high,
          analyzedAt: createdAt,
        ),
      ),
      throwsArgumentError,
    );
    expect(incident().analysis?.analysisReference, 'analysis_456_v1');
  });

  test('preserves every explicit uncertain analysis state', () {
    const List<IncidentAnalysisStatus> statuses = <IncidentAnalysisStatus>[
      IncidentAnalysisStatus.unknown,
      IncidentAnalysisStatus.partial,
      IncidentAnalysisStatus.error,
      IncidentAnalysisStatus.timeout,
      IncidentAnalysisStatus.notConfigured,
    ];

    for (final IncidentAnalysisStatus status in statuses) {
      final CyberIncident result = incident(
        severity: ThreatVerdict.unknown,
        analysisStatus: status,
        analysis: IncidentAnalysisReference(
          requestId: 'analysis_${status.name}',
          analysisReference: 'analysis_${status.name}_v1',
          status: status,
          severity: ThreatVerdict.unknown,
          analyzedAt: createdAt,
        ),
      );

      expect(result.analysisStatus, status);
      expect(result.severity, ThreatVerdict.unknown);
    }
  });

  test(
    'requires authoritative references for confirmed actions and protection',
    () {
      expect(
        () => IncidentActionReference(
          actionId: 'action_confirmed_missing_ref',
          type: IncidentActionType.contactBank,
          status: IncidentActionStatus.confirmed,
          requiresUserConfirmation: true,
          requiresExternalConfirmation: true,
        ),
        throwsArgumentError,
      );
      expect(
        () => incident(protectionState: IncidentProtectionState.confirmed),
        throwsArgumentError,
      );

      final CyberIncident protectedIncident = incident(
        protectionState: IncidentProtectionState.confirmed,
        protectionReference: 'partner_protection_123',
      );
      final IncidentActionReference confirmedAction = IncidentActionReference(
        actionId: 'action_confirmed_ref',
        type: IncidentActionType.contactBank,
        status: IncidentActionStatus.confirmed,
        requiresUserConfirmation: true,
        requiresExternalConfirmation: true,
        authoritativeConfirmationReference: 'partner_action_123',
      );

      expect(protectedIncident.protectionReference, 'partner_protection_123');
      expect(
        confirmedAction.authoritativeConfirmationReference,
        'partner_action_123',
      );
    },
  );

  test(
    'requires an authoritative reference for confirmed report submission',
    () {
      expect(
        () => IncidentReportingReference(
          state: IncidentReportingState.submittedConfirmed,
        ),
        throwsArgumentError,
      );
      final CyberIncident submittedIncident = incident(
        reporting: IncidentReportingReference(
          state: IncidentReportingState.submittedConfirmed,
          authorityReference: 'authority_cybercell',
          submissionReference: 'report_submission_123',
        ),
      );

      expect(
        submittedIncident.reporting.submissionReference,
        'report_submission_123',
      );
    },
  );

  test('copyWith keeps immutable analysis and evidence references', () {
    final CyberIncident original = incident();
    final CyberIncident copied = original.copyWith(
      updatedAt: createdAt.add(const Duration(minutes: 1)),
      lifecycleStatus: CyberIncidentLifecycleStatus.reportPrepared,
      timelineReferences: const <String>['timeline_1', 'timeline_2'],
    );

    expect(copied.incidentId, original.incidentId);
    expect(copied.analysis?.requestId, original.analysis?.requestId);
    expect(copied.evidenceReferences.single.evidenceId, 'evidence_789');
    expect(copied.lifecycleStatus, CyberIncidentLifecycleStatus.reportPrepared);
    expect(copied.timelineReferences, <String>['timeline_1', 'timeline_2']);
  });

  test('serializes references and metadata without raw evidence fields', () {
    final Map<String, Object?> value = incident().toMap();

    expect(value['incidentId'], 'incident_123');
    expect(value['analysisStatus'], 'complete');
    expect(value['severity'], 'high');
    expect(value['evidenceReferences'], isA<List<Object?>>());
    expect(value['protectionReference'], isNull);
    expect(value.containsKey('rawFile'), isFalse);
    expect(value.containsKey('password'), isFalse);
    expect(value.containsKey('otp'), isFalse);
  });
}
