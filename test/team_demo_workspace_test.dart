import 'dart:io';

import 'package:cyberuday/dev/team_portal/team_demo_workspace.dart';
import 'package:cyberuday/models/cyber_incident.dart';
import 'package:cyberuday/models/threat_analysis.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final at = DateTime.utc(2026, 10, 29, 12);
  late TeamDemoWorkspace state;
  setUp(() => state = TeamDemoWorkspace(clock: () => at));
  tearDown(() => state.dispose());

  test('demo gate requires debug AND explicit build flag', () {
    expect(
      teamDemoEnabled,
      kDebugMode && const bool.fromEnvironment('CYBER_UDAY_TEAM_DEMO'),
    );
    expect(state.begin(), teamDemoEnabled);
    expect(state.active, teamDemoEnabled);
    if (!teamDemoEnabled) {
      expect(state.cases, isEmpty);
      expect(state.activity, isEmpty);
      expect(
        state.addNote('DEMO-CASE-001', 'Synthetic review'),
        DemoMutationResult.unavailable,
      );
    }
  });

  test('demo data boundary has no persistence, identity or external clients', () {
    for (final name in ['team_demo_workspace.dart', 'team_demo_screen.dart']) {
      final text = File('lib/dev/team_portal/$name').readAsStringSync();
      expect(
        RegExp(
          r"import .*?(firebase|auth_service|firebase_service|http|shared_preferences)",
        ).hasMatch(text),
        isFalse,
      );
    }
    expect(state.active, isFalse);
    expect(state.findCase('DEMO-CASE-001'), isNull);
  });

  if (!teamDemoEnabled) return;

  group('explicit debug synthetic repository', () {
    setUp(() => state.begin());

    test('fixtures preserve all uncertainty without safe fallbacks', () {
      expect(state.cases, hasLength(7));
      expect(
        state.cases.map((c) => c.incident.analysisStatus).toSet(),
        containsAll(IncidentAnalysisStatus.values),
      );
      for (final item in state.cases) {
        expect(item.incident.incidentId, startsWith('DEMO-CASE-'));
        expect(item.incident.analysis!.severity, item.incident.severity);
        expect(item.incident.analysis!.riskScore, isNull);
        if (item.incident.analysisStatus != IncidentAnalysisStatus.complete) {
          expect(item.incident.severity, ThreatVerdict.unknown);
        }
        expect(item.incident.reporting.submissionReference, isNull);
        expect(
          item.incident.evidenceReferences.single.storageReference,
          isNull,
        );
      }
      expect(() => state.cases.clear(), throwsUnsupportedError);
    });

    test(
      'ID/title search, lifecycle, severity, and assignment filters agree',
      () {
        expect(state.queryCases(query: 'case-001'), hasLength(1));
        expect(
          state.queryCases(
            query: 'localized',
            titleFor: (_) => 'Localized sample',
          ),
          hasLength(7),
        );
        expect(state.queryCases(query: 'absent'), isEmpty);
        expect(state.queryCases(severity: ThreatVerdict.unknown), hasLength(5));
        expect(
          state.queryCases(status: CyberIncidentLifecycleStatus.created),
          hasLength(3),
        );
        expect(state.queryCases(mineOnly: true), hasLength(2));
        expect(state.queryCases(unassignedOnly: true), hasLength(3));
        expect(state.queryCases(assignee: DemoMember.lead), hasLength(1));
      },
    );

    test('date and operational priority sorting never rescore severity', () {
      expect(
        state.queryCases(sort: DemoCaseSort.newest).first.incident.incidentId,
        'DEMO-CASE-007',
      );
      expect(
        state.queryCases(sort: DemoCaseSort.oldest).first.incident.incidentId,
        'DEMO-CASE-001',
      );
      final priority = state.queryCases(sort: DemoCaseSort.priority);
      expect(
        priority.take(2).every((c) => c.priority == DemoPriority.urgent),
        isTrue,
      );
      expect(priority.first.incident.severity, ThreatVerdict.unknown);
    });

    test(
      'one workflow update changes assignments/counts but preserves analysis',
      () {
        final original = state.cases.first;
        expect(
          state.applyWorkflow(
            original.incident.incidentId,
            assignee: DemoMember.analyst,
            status: CyberIncidentLifecycleStatus.underReview,
            priority: DemoPriority.routine,
          ),
          DemoMutationResult.applied,
        );
        final changed = state.findCase(original.incident.incidentId)!;
        expect(state.queryCases(mineOnly: true), hasLength(3));
        expect(
          state.queryCases(status: CyberIncidentLifecycleStatus.created),
          hasLength(2),
        );
        expect(
          identical(changed.incident.analysis, original.incident.analysis),
          isTrue,
        );
        expect(changed.incident.severity, original.incident.severity);
        expect(
          changed.incident.analysisStatus,
          original.incident.analysisStatus,
        );
        expect(state.activity.first.type, DemoActivityType.workflow);
        expect(state.activity.first.actor, DemoMember.analyst);
        expect(state.activity.first.at, at);
      },
    );

    test('invalid transitions or missing assignment are atomic no-ops', () {
      final original = state.cases.first;
      final count = state.activity.length;
      for (final status in [
        CyberIncidentLifecycleStatus.resolved,
        CyberIncidentLifecycleStatus.reportSubmitted,
        CyberIncidentLifecycleStatus.additionalInformationRequired,
      ]) {
        expect(
          state.applyWorkflow(
            original.incident.incidentId,
            assignee: DemoMember.analyst,
            status: status,
            priority: DemoPriority.high,
          ),
          DemoMutationResult.invalidTransition,
        );
      }
      expect(
        state.applyWorkflow(
          original.incident.incidentId,
          assignee: null,
          status: CyberIncidentLifecycleStatus.underReview,
          priority: DemoPriority.high,
        ),
        DemoMutationResult.invalidTransition,
      );
      expect(state.findCase(original.incident.incidentId), same(original));
      expect(state.activity, hasLength(count));
    });

    test('valid review, information, resolution and reopening transitions', () {
      const id = 'DEMO-CASE-001';
      for (final status in [
        CyberIncidentLifecycleStatus.underReview,
        CyberIncidentLifecycleStatus.additionalInformationRequired,
        CyberIncidentLifecycleStatus.underReview,
        CyberIncidentLifecycleStatus.resolved,
        CyberIncidentLifecycleStatus.underReview,
      ]) {
        expect(
          state.applyWorkflow(
            id,
            assignee: DemoMember.lead,
            status: status,
            priority: DemoPriority.urgent,
          ),
          DemoMutationResult.applied,
        );
      }
      expect(
        state.findCase(id)!.incident.reporting.state,
        IncidentReportingState.notStarted,
      );
    });

    test('notes are bounded, local and reject obvious sensitive content', () {
      const id = 'DEMO-CASE-001';
      for (final note in [
        '',
        'x' * 281,
        'name@example.test',
        'https://example.test',
        'otp: sample',
        '123456',
      ]) {
        expect(state.addNote(id, note), DemoMutationResult.invalidNote);
      }
      expect(
        state.addNote(id, 'Synthetic sender review pending'),
        DemoMutationResult.applied,
      );
      expect(state.activity.first.note, 'Synthetic sender review pending');
      expect(state.findCase(id)!.incident.description, isNull);
    });

    test('internal escalation is simulated and repeat requests are no-ops', () {
      const id = 'DEMO-CASE-001';
      expect(state.escalate(id), DemoMutationResult.applied);
      expect(state.escalate(id), DemoMutationResult.unchanged);
      expect(state.findCase(id)!.escalated, isTrue);
      expect(
        state.findCase(id)!.incident.reporting.state,
        IncidentReportingState.notStarted,
      );
      expect(
        state.activity.where((e) => e.type == DemoActivityType.escalation),
        hasLength(1),
      );
    });

    test('reset restores cases and clears local notes/activity changes', () {
      state.addNote('DEMO-CASE-001', 'Synthetic review');
      state.escalate('DEMO-CASE-001');
      state.reset();
      expect(state.cases.first.escalated, isFalse);
      expect(state.cases.first.assignee, isNull);
      expect(
        state.activity.every((e) => e.type == DemoActivityType.created),
        isTrue,
      );
      expect(state.queryCases(mineOnly: true), hasLength(2));
    });

    test(
      'sign-out hides data; workspace survives portal switching until reset',
      () {
        state.addNote('DEMO-CASE-001', 'Synthetic review');
        state.signOut();
        expect(state.active, isFalse);
        expect(state.cases, isEmpty);
        expect(state.activity, isEmpty);
        expect(state.unread, 0);
        expect(state.escalate('DEMO-CASE-001'), DemoMutationResult.unavailable);
        state.begin();
        expect(state.activity.where((e) => e.note != null), hasLength(1));
        state.reset();
        expect(state.activity.where((e) => e.note != null), isEmpty);
      },
    );

    test('notification reads and bounded activity remain local', () {
      state.markActivityRead();
      expect(state.unread, 0);
      for (var i = 0; i < 205; i++) {
        state.addNote('DEMO-CASE-001', 'Synthetic review');
      }
      expect(state.activity, hasLength(TeamDemoWorkspace.maxActivity));
      expect(state.unread, TeamDemoWorkspace.maxActivity);
    });
  });
}
