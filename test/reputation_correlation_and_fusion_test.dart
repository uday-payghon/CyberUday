import 'package:cyberuday/models/cyber_risk_signal.dart';
import 'package:cyberuday/models/incoming_share_payload.dart';
import 'package:cyberuday/models/threat_analysis.dart';
import 'package:cyberuday/models/threat_intelligence.dart';
import 'package:cyberuday/services/share_threat_analysis_service.dart';
import 'package:cyberuday/services/threat_analysis_engine.dart';
import 'package:cyberuday/services/threat_reputation_correlator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const ThreatFusionEngine fusion = ThreatFusionEngine();
  const ThreatReputationCorrelator correlator = ThreatReputationCorrelator();

  final ThreatAnalysisRequest sampleRequest = ThreatAnalysisRequest.fromPayload(
    IncomingSharePayload.fromPlatformMap(<Object?, Object?>{
      'id': 'req-1',
      'receivedAt': 1,
      'text': 'https://example.com/check',
      'items': const <Object?>[],
    }),
  );

  const ShareThreatAnalysis strongLocalHighAnalysis = ShareThreatAnalysis(
    risk: ShareThreatRisk.highRisk,
    status: ShareAnalysisStatus.highRisk,
    title: 'Phishing Alert',
    message: 'Multiple credential theft indicators detected.',
    indicators: <String>[
      'Phishing credential capture form detected',
      'Suspicious urgency keyword pattern found',
    ],
    recommendations: <String>['Do not enter credentials.'],
    analyzerName: 'URL Threat Analysis',
  );

  const ThreatFeatures strongLocalFeatures = ThreatFeatures(
    suspiciousDomain: true,
    phishingIndicator: true,
    suspiciousUrl: true,
    impersonationIndicator: false,
    urgencyIndicator: true,
    credentialTheftIndicator: true,
    suspiciousFileType: false,
    knownThreat: false,
    unknownRisk: false,
  );

  const ShareThreatAnalysis safeLocalAnalysis = ShareThreatAnalysis(
    risk: ShareThreatRisk.safe,
    status: ShareAnalysisStatus.safe,
    title: 'No Threat Detected',
    message: 'No local suspicious indicators found.',
    indicators: <String>[],
    recommendations: <String>['Continue with normal caution.'],
    analyzerName: 'Safe Analyzer',
  );

  const ThreatFeatures safeFeatures = ThreatFeatures(
    suspiciousDomain: false,
    phishingIndicator: false,
    suspiciousUrl: false,
    impersonationIndicator: false,
    urgencyIndicator: false,
    credentialTheftIndicator: false,
    suspiciousFileType: false,
    knownThreat: false,
    unknownRisk: false,
  );

  const ShareThreatAnalysis unknownUnavailableAnalysis = ShareThreatAnalysis(
    risk: ShareThreatRisk.error,
    status: ShareAnalysisStatus.analysisUnavailable,
    title: 'Analysis Unavailable',
    message: 'Local analysis could not establish a conclusive verdict.',
    indicators: <String>[],
    recommendations: <String>['Keep item closed.'],
    analyzerName: 'Stub Analyzer',
  );

  const ThreatFeatures unknownFeatures = ThreatFeatures(
    suspiciousDomain: false,
    phishingIndicator: false,
    suspiciousUrl: false,
    impersonationIndicator: false,
    urgencyIndicator: false,
    credentialTheftIndicator: false,
    suspiciousFileType: false,
    knownThreat: false,
    unknownRisk: true,
  );

  const ShareThreatAnalysis partialSafeAnalysis = ShareThreatAnalysis(
    risk: ShareThreatRisk.safe,
    status: ShareAnalysisStatus.partial,
    title: 'Partial Inspection',
    message: 'Document structure partially read; parser reached boundary.',
    indicators: <String>['Partial document scan completed'],
    recommendations: <String>['Review content with caution.'],
    analyzerName: 'Document Safety Intake',
  );

  ThreatIntelligenceResult createTiResult({
    required ThreatIntelligenceStatus status,
    double? confidence,
    List<String> evidence = const <String>[],
    String providerName = 'test-provider',
    ThreatIntelligenceIndicatorType indicatorType =
        ThreatIntelligenceIndicatorType.url,
  }) => ThreatIntelligenceResult(
    indicatorType: indicatorType,
    status: status,
    providerName: providerName,
    confidence: confidence,
    matchedEvidence: evidence,
    lookupDurationMs: 10,
    lookedUpAt: DateTime.utc(2026, 1, 1),
    privacy: ThreatIntelligencePrivacyMetadata(
      providerConfigured: status != ThreatIntelligenceStatus.notConfigured,
      indicatorType: indicatorType,
      transmittedValueType: status == ThreatIntelligenceStatus.notConfigured
          ? ThreatIntelligenceTransmittedValueType.none
          : ThreatIntelligenceTransmittedValueType.normalizedUrl,
      privacyMode: status == ThreatIntelligenceStatus.notConfigured
          ? ThreatIntelligencePrivacyMode.noExternalTransmission
          : ThreatIntelligencePrivacyMode.indicatorOnly,
    ),
  );

  group('Phase 1C.3 — Required Test Cases', () {
    test(
      '1. local strong + intelligence CLEAN preserves strong local HIGH',
      () {
        final ThreatAnalysisResult result = fusion.fuse(
          request: sampleRequest,
          analysis: strongLocalHighAnalysis,
          features: strongLocalFeatures,
          durationMs: 5,
          threatIntelligenceResults: <ThreatIntelligenceResult>[
            createTiResult(status: ThreatIntelligenceStatus.clean),
          ],
        );

        expect(result.verdict, ThreatVerdict.high);
        expect(result.riskScore, greaterThanOrEqualTo(85));
        expect(result.correlation?.hasConflict, isTrue);
        expect(
          result.correlation?.conflictExplanation,
          contains('Local indicators take precedence'),
        );
        expect(CyberRiskSignal.fromResult(result).level, CyberRiskLevel.high);
      },
    );

    test(
      '2. local weak/safe + intelligence MALICIOUS escalates to HIGH (not critical)',
      () {
        final ThreatAnalysisResult result = fusion.fuse(
          request: sampleRequest,
          analysis: safeLocalAnalysis,
          features: safeFeatures,
          durationMs: 5,
          threatIntelligenceResults: <ThreatIntelligenceResult>[
            createTiResult(
              status: ThreatIntelligenceStatus.malicious,
              confidence: 0.90,
              evidence: <String>['Identified in verified threat campaign'],
            ),
          ],
        );

        expect(result.verdict, ThreatVerdict.high);
        expect(result.verdict, isNot(ThreatVerdict.critical));
        expect(result.riskScore, greaterThanOrEqualTo(85));
        expect(result.features.knownThreat, isTrue);
        expect(CyberRiskSignal.fromResult(result).level, CyberRiskLevel.high);
      },
    );

    test(
      '3. local UNKNOWN + intelligence NOT_CONFIGURED remains UNKNOWN (never LOW)',
      () {
        final ThreatAnalysisResult result = fusion.fuse(
          request: sampleRequest,
          analysis: unknownUnavailableAnalysis,
          features: unknownFeatures,
          durationMs: 5,
          threatIntelligenceResults: <ThreatIntelligenceResult>[
            createTiResult(
              status: ThreatIntelligenceStatus.notConfigured,
              providerName: 'not-configured',
            ),
          ],
        );

        expect(result.status, ThreatResultStatus.analysisUnavailable);
        expect(result.verdict, ThreatVerdict.unknown);
        expect(result.riskScore, 0);
        expect(
          CyberRiskSignal.fromResult(result).level,
          CyberRiskLevel.unknown,
        );
      },
    );

    test('4. local strong + intelligence TIMEOUT preserves local evidence', () {
      final ThreatAnalysisResult result = fusion.fuse(
        request: sampleRequest,
        analysis: strongLocalHighAnalysis,
        features: strongLocalFeatures,
        durationMs: 5,
        threatIntelligenceResults: <ThreatIntelligenceResult>[
          createTiResult(status: ThreatIntelligenceStatus.timeout),
        ],
      );

      expect(result.verdict, ThreatVerdict.high);
      expect(result.riskScore, greaterThanOrEqualTo(85));
      expect(
        result.correlation?.status,
        ReputationCorrelationStatus.localThreatPrevalent,
      );
      expect(CyberRiskSignal.fromResult(result).level, CyberRiskLevel.high);
    });

    test(
      '5. local PARTIAL + intelligence CLEAN remains PARTIAL/uncertain (never safe)',
      () {
        final ThreatAnalysisResult result = fusion.fuse(
          request: sampleRequest,
          analysis: partialSafeAnalysis,
          features: unknownFeatures,
          durationMs: 5,
          threatIntelligenceResults: <ThreatIntelligenceResult>[
            createTiResult(status: ThreatIntelligenceStatus.clean),
          ],
        );

        expect(result.status, ThreatResultStatus.partial);
        expect(result.verdict, ThreatVerdict.unknown);
        expect(result.riskScore, 0);
        expect(result.correlation?.hasConflict, isTrue);
        expect(
          CyberRiskSignal.fromResult(result).level,
          CyberRiskLevel.unknown,
        );
      },
    );

    test(
      '6. multiple independent strong indicators reach CRITICAL when complete',
      () {
        const ThreatFeatures multiSignalFeatures = ThreatFeatures(
          suspiciousDomain: true,
          phishingIndicator: true,
          suspiciousUrl: true,
          impersonationIndicator: true,
          urgencyIndicator: true,
          credentialTheftIndicator: true,
          suspiciousFileType: false,
          knownThreat: false,
          unknownRisk: false,
          activeContentIndicator: true,
          embeddedFileIndicator: true,
          launchActionIndicator: true,
          javascriptIndicator: true,
        );

        final ThreatAnalysisResult result = fusion.fuse(
          request: sampleRequest,
          analysis: const ShareThreatAnalysis(
            risk: ShareThreatRisk.highRisk,
            status: ShareAnalysisStatus.highRisk,
            title: 'Multiple Strong Exploits',
            message: 'Active content, JS payload, and launch actions detected.',
            indicators: <String>[
              'PDF_JAVASCRIPT_INDICATOR',
              'PDF_LAUNCH_ACTION_INDICATOR',
              'PDF_EMBEDDED_FILE_INDICATOR',
            ],
            recommendations: <String>['Isolate and do not open.'],
            analyzerName: 'Document Intelligence',
          ),
          features: multiSignalFeatures,
          durationMs: 10,
          threatIntelligenceResults: <ThreatIntelligenceResult>[
            createTiResult(
              status: ThreatIntelligenceStatus.malicious,
              confidence: 0.95,
            ),
          ],
        );

        expect(result.status, ThreatResultStatus.complete);
        expect(result.verdict, ThreatVerdict.critical);
        expect(result.riskScore, 100);
        expect(result.confidence, greaterThanOrEqualTo(0.90));
        expect(
          CyberRiskSignal.fromResult(result).level,
          CyberRiskLevel.critical,
        );
      },
    );

    test(
      '7. conflicting local/external evidence flags conflict and preserves local findings',
      () {
        final ThreatReputationCorrelation correlation = correlator.correlate(
          request: sampleRequest,
          analysis: strongLocalHighAnalysis,
          features: strongLocalFeatures,
          threatIntelligenceResults: <ThreatIntelligenceResult>[
            createTiResult(status: ThreatIntelligenceStatus.clean),
          ],
        );

        expect(correlation.hasConflict, isTrue);
        expect(
          correlation.status,
          ReputationCorrelationStatus.conflictingEvidence,
        );
        expect(correlation.conflictExplanation, isNotNull);
        expect(
          correlation.conflictExplanation,
          contains('Local indicators take precedence'),
        );
        expect(correlation.scoreAdjustment, 0); // No downgrade
      },
    );

    test(
      '8. malicious intelligence with low confidence escalates to MEDIUM / CAUTION',
      () {
        final ThreatAnalysisResult result = fusion.fuse(
          request: sampleRequest,
          analysis: safeLocalAnalysis,
          features: safeFeatures,
          durationMs: 5,
          threatIntelligenceResults: <ThreatIntelligenceResult>[
            createTiResult(
              status: ThreatIntelligenceStatus.malicious,
              confidence: 0.40, // Low confidence
              evidence: <String>['Single unverified heuristic match'],
            ),
          ],
        );

        expect(result.verdict, ThreatVerdict.medium);
        expect(result.riskScore, 65);
        expect(
          CyberRiskSignal.fromResult(result).level,
          CyberRiskLevel.caution,
        );
      },
    );

    test(
      '9. malicious intelligence with high confidence escalates to HIGH',
      () {
        final ThreatAnalysisResult result = fusion.fuse(
          request: sampleRequest,
          analysis: safeLocalAnalysis,
          features: safeFeatures,
          durationMs: 5,
          threatIntelligenceResults: <ThreatIntelligenceResult>[
            createTiResult(
              status: ThreatIntelligenceStatus.malicious,
              confidence: 0.92, // High confidence
              evidence: <String>['Multiple antivirus engine detections'],
            ),
          ],
        );

        expect(result.verdict, ThreatVerdict.high);
        expect(result.riskScore, greaterThanOrEqualTo(85));
        expect(CyberRiskSignal.fromResult(result).level, CyberRiskLevel.high);
      },
    );

    test(
      'external suspicious intelligence elevates a clean local result to caution',
      () {
        final ThreatAnalysisResult result = fusion.fuse(
          request: sampleRequest,
          analysis: safeLocalAnalysis,
          features: safeFeatures,
          durationMs: 5,
          threatIntelligenceResults: <ThreatIntelligenceResult>[
            createTiResult(status: ThreatIntelligenceStatus.suspicious),
          ],
        );

        expect(result.verdict, ThreatVerdict.medium);
        expect(result.riskScore, 55);
        expect(
          result.correlation?.status,
          ReputationCorrelationStatus.externalThreatElevated,
        );
      },
    );

    test(
      '10. NOT_CONFIGURED never becomes LOW across all analysis statuses',
      () {
        final List<ShareAnalysisStatus> testStatuses = <ShareAnalysisStatus>[
          ShareAnalysisStatus.analysisUnavailable,
          ShareAnalysisStatus.error,
          ShareAnalysisStatus.partial,
        ];

        for (final ShareAnalysisStatus status in testStatuses) {
          final ThreatAnalysisResult result = fusion.fuse(
            request: sampleRequest,
            analysis: ShareThreatAnalysis(
              risk: ShareThreatRisk.unsupported,
              status: status,
              title: 'Test',
              message: 'Test',
              indicators: const <String>[],
              recommendations: const <String>[],
              analyzerName: 'Test Analyzer',
            ),
            features: unknownFeatures,
            durationMs: 1,
            threatIntelligenceResults: <ThreatIntelligenceResult>[
              createTiResult(status: ThreatIntelligenceStatus.notConfigured),
            ],
          );

          expect(result.verdict, isNot(ThreatVerdict.low));
          expect(result.verdict, ThreatVerdict.unknown);
          expect(result.riskScore, 0);
        }
      },
    );

    test('11. ERROR status never becomes LOW', () {
      final ThreatAnalysisResult result = fusion.fuse(
        request: sampleRequest,
        analysis: const ShareThreatAnalysis(
          risk: ShareThreatRisk.error,
          status: ShareAnalysisStatus.error,
          title: 'Error',
          message: 'An error occurred.',
          indicators: <String>['Internal error'],
          recommendations: <String>[],
          analyzerName: 'Error Analyzer',
        ),
        features: unknownFeatures,
        durationMs: 1,
        threatIntelligenceResults: <ThreatIntelligenceResult>[
          createTiResult(status: ThreatIntelligenceStatus.clean),
        ],
      );

      expect(result.status, ThreatResultStatus.error);
      expect(result.verdict, ThreatVerdict.unknown);
      expect(result.riskScore, 0);
      expect(CyberRiskSignal.fromResult(result).level, CyberRiskLevel.unknown);
    });

    test('12. TIMEOUT status never becomes LOW', () {
      final ThreatAnalysisResult result = ThreatAnalysisResult(
        requestId: 'timeout-req',
        status: ThreatResultStatus.timeout,
        verdict: ThreatVerdict.unknown,
        riskScore: 0,
        confidence: 0,
        detectedThreats: const <String>[],
        evidence: const <String>['Timeout reached'],
        recommendedActions: const <String>[],
        analyzedAt: DateTime.now(),
        analyzerResults: const <String>[],
        durationMs: 5000,
        features: unknownFeatures,
      );

      expect(result.verdict, ThreatVerdict.unknown);
      expect(result.riskScore, 0);
      expect(CyberRiskSignal.fromResult(result).level, CyberRiskLevel.unknown);
    });

    test(
      '13. CRITICAL strictly requires complete analysis, score >= 95, and 3+ strong signals',
      () {
        // Partial analysis with high score cannot be CRITICAL
        final ThreatAnalysisResult partialResult = fusion.fuse(
          request: sampleRequest,
          analysis: const ShareThreatAnalysis(
            risk: ShareThreatRisk.highRisk,
            status: ShareAnalysisStatus.partial,
            title: 'Partial',
            message: 'Partial',
            indicators: <String>['indicator 1', 'indicator 2'],
            recommendations: <String>[],
            analyzerName: 'Partial Analyzer',
          ),
          features: strongLocalFeatures,
          durationMs: 1,
          threatIntelligenceResults: <ThreatIntelligenceResult>[
            createTiResult(
              status: ThreatIntelligenceStatus.malicious,
              confidence: 0.99,
            ),
          ],
        );
        expect(partialResult.verdict, isNot(ThreatVerdict.critical));
        expect(partialResult.status, ThreatResultStatus.partial);

        // Malicious TI alone with safe local cannot be CRITICAL
        final ThreatAnalysisResult tiAloneResult = fusion.fuse(
          request: sampleRequest,
          analysis: safeLocalAnalysis,
          features: safeFeatures,
          durationMs: 1,
          threatIntelligenceResults: <ThreatIntelligenceResult>[
            createTiResult(
              status: ThreatIntelligenceStatus.malicious,
              confidence: 0.99,
            ),
          ],
        );
        expect(tiAloneResult.verdict, ThreatVerdict.high);
        expect(tiAloneResult.verdict, isNot(ThreatVerdict.critical));
      },
    );

    test(
      '14. No raw file bytes or secrets in evidence items or structured metadata',
      () {
        final ThreatAnalysisResult result = fusion.fuse(
          request: sampleRequest,
          analysis: strongLocalHighAnalysis,
          features: strongLocalFeatures,
          durationMs: 5,
          threatIntelligenceResults: <ThreatIntelligenceResult>[
            createTiResult(
              status: ThreatIntelligenceStatus.malicious,
              evidence: <String>['Detection matching reputation feed'],
            ),
          ],
        );

        for (final ThreatEvidenceItem item in result.evidenceItems) {
          expect(item.explanation, isNot(contains('/tmp/')));
          expect(item.explanation, isNot(contains('quarantine/')));
          expect(item.explanation, isNot(contains('api_key')));
          expect(item.explanation, isNot(contains('x-apikey')));
        }

        final String combinedEvidence = result.evidence.join(' ');
        expect(combinedEvidence, isNot(contains('/tmp/')));
        expect(combinedEvidence, isNot(contains('quarantine/')));
        expect(combinedEvidence, isNot(contains('api_key')));
        expect(combinedEvidence, isNot(contains('x-apikey')));
      },
    );

    test('15. Deterministic score and result for identical inputs', () {
      final ThreatAnalysisResult run1 = fusion.fuse(
        request: sampleRequest,
        analysis: strongLocalHighAnalysis,
        features: strongLocalFeatures,
        durationMs: 5,
        threatIntelligenceResults: <ThreatIntelligenceResult>[
          createTiResult(
            status: ThreatIntelligenceStatus.malicious,
            confidence: 0.85,
            evidence: <String>['Match 1'],
          ),
        ],
      );

      final ThreatAnalysisResult run2 = fusion.fuse(
        request: sampleRequest,
        analysis: strongLocalHighAnalysis,
        features: strongLocalFeatures,
        durationMs: 5,
        threatIntelligenceResults: <ThreatIntelligenceResult>[
          createTiResult(
            status: ThreatIntelligenceStatus.malicious,
            confidence: 0.85,
            evidence: <String>['Match 1'],
          ),
        ],
      );

      expect(run1.riskScore, equals(run2.riskScore));
      expect(run1.verdict, equals(run2.verdict));
      expect(run1.confidence, equals(run2.confidence));
      expect(run1.evidence.length, equals(run2.evidence.length));
      expect(run1.evidenceItems.length, equals(run2.evidenceItems.length));
      expect(run1.correlation?.status, equals(run2.correlation?.status));
      expect(
        run1.correlation?.scoreAdjustment,
        equals(run2.correlation?.scoreAdjustment),
      );
    });

    test(
      'provider evidence is bounded and strips private references and secrets',
      () {
        final ThreatAnalysisResult result = fusion.fuse(
          request: sampleRequest,
          analysis: safeLocalAnalysis,
          features: safeFeatures,
          durationMs: 5,
          threatIntelligenceResults: <ThreatIntelligenceResult>[
            createTiResult(
              status: ThreatIntelligenceStatus.malicious,
              evidence: <String>[
                'https://untrusted.example/check '
                    'file:///tmp/quarantine/item.apk token=not-a-real-secret',
              ],
            ),
          ],
        );

        final String explanation = result.evidenceItems
            .firstWhere((ThreatEvidenceItem item) => !item.isLocal)
            .explanation;
        expect(explanation, isNot(contains('file:///')));
        expect(explanation, isNot(contains('https://untrusted.example')));
        expect(explanation, isNot(contains('/tmp/')));
        expect(explanation, isNot(contains('not-a-real-secret')));
        expect(result.evidence.join(' '), isNot(contains('file:///')));
        expect(result.evidence.join(' '), isNot(contains('/tmp/')));
        expect(result.evidence.join(' '), isNot(contains('not-a-real-secret')));
      },
    );
  });
}
