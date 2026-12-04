import 'package:flutter/foundation.dart';

import '../../models/cyber_incident.dart';
import '../../models/threat_analysis.dart';
import '../portal_demo/demo_referral_store.dart';
import '../../services/referrals/referral_repository.dart';

/// A local simulation switch, not an authentication or authorization credential.
const bool teamDemoEnabled =
    kDebugMode &&
    bool.fromEnvironment('CYBER_UDAY_TEAM_DEMO', defaultValue: false);

enum DemoScenario {
  payment,
  account,
  document,
  application,
  privacy,
  link,
  impersonation,
}

enum DemoPriority { routine, high, urgent }

enum DemoMember { analyst, lead, administrator }

enum DemoActivityType { created, workflow, note, escalation }

enum DemoMutationResult {
  applied,
  unchanged,
  unavailable,
  invalidTransition,
  invalidNote,
}

enum DemoCaseSort { newest, oldest, priority }

const demoLifecycleStates = [
  CyberIncidentLifecycleStatus.created,
  CyberIncidentLifecycleStatus.underReview,
  CyberIncidentLifecycleStatus.additionalInformationRequired,
  CyberIncidentLifecycleStatus.resolved,
];

/// Only a demo workflow constraint. It grants no role or production permission.
bool validDemoTransition(
  CyberIncidentLifecycleStatus from,
  CyberIncidentLifecycleStatus to,
) =>
    from == to ||
    switch (from) {
      CyberIncidentLifecycleStatus.created =>
        to == CyberIncidentLifecycleStatus.underReview,
      CyberIncidentLifecycleStatus.underReview =>
        to == CyberIncidentLifecycleStatus.additionalInformationRequired ||
            to == CyberIncidentLifecycleStatus.resolved,
      CyberIncidentLifecycleStatus.additionalInformationRequired ||
      CyberIncidentLifecycleStatus.resolved =>
        to == CyberIncidentLifecycleStatus.underReview,
      _ => false,
    };

class DemoTeamCase {
  const DemoTeamCase({
    required this.incident,
    required this.scenario,
    required this.priority,
    this.assignee,
    this.escalated = false,
  });

  final CyberIncident incident;
  final DemoScenario scenario;

  /// Operational priority is independent of the analysis verdict/score.
  final DemoPriority priority;
  final DemoMember? assignee;
  final bool escalated;
}

class DemoTeamActivity {
  const DemoTeamActivity({
    required this.caseId,
    required this.type,
    required this.at,
    this.actor = DemoMember.analyst,
    this.note,
    this.assignee,
    this.status,
    this.priority,
  });
  final String caseId;
  final DemoActivityType type;
  final DateTime at;
  final DemoMember actor;
  final String? note;
  final DemoMember? assignee;
  final CyberIncidentLifecycleStatus? status;
  final DemoPriority? priority;
}

/// One transient demo repository/session. No Firebase identity, token, role,
/// persistence adapter, HTTP client, or server authorization model is held here.
/// Production must use a separate API adapter with server-authorized resources;
/// never feed these fixtures into that adapter as trusted metadata.
class TeamDemoWorkspace extends ChangeNotifier {
  TeamDemoWorkspace({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now {
    referrals = DemoReferralStore(
      clock: clock,
      resolveIncident: (id) => findCase(id)?.incident,
    );
    referrals.addListener(notifyListeners);
  }
  static final instance = TeamDemoWorkspace();
  static const routeName = '/team/demo';
  static const maxNoteLength = 280;
  static const maxActivity = 200;

  final DateTime Function() _clock;
  late final DemoReferralStore referrals;
  ReferralRepository<DemoReferral, DemoReferralEvent> get referralRepository =>
      referrals;
  bool _active = false;
  List<DemoTeamCase> _cases = [];
  final List<DemoTeamActivity> _activity = [];
  int _unread = 0;

  bool get active => teamDemoEnabled && _active;
  List<DemoTeamCase> get cases => active ? List.unmodifiable(_cases) : const [];
  List<DemoTeamActivity> get activity =>
      active ? List.unmodifiable(_activity) : const [];
  int get unread => active ? _unread : 0;

  bool begin() {
    if (!teamDemoEnabled) return false;
    _active = true;
    if (_cases.isEmpty) _seed();
    notifyListeners();
    return true;
  }

  void signOut() {
    _active = false;
    // Hide session data, but keep the synthetic workspace for portal switching.
    // A page reload or explicit reset discards it; no persistence is used.
    notifyListeners();
  }

  void reset() {
    if (!active) return;
    _seed();
    referrals.reset();
    notifyListeners();
  }

  DemoMutationResult referToCell(String id) {
    final item = findCase(id);
    if (item == null || !cellDemoEnabled) return DemoMutationResult.unavailable;
    if (referrals.find(id) != null) return DemoMutationResult.unchanged;
    return referrals.submit(item.incident)
        ? DemoMutationResult.applied
        : DemoMutationResult.invalidTransition;
  }

  @override
  void dispose() {
    referrals.removeListener(notifyListeners);
    referrals.dispose();
    super.dispose();
  }

  void markActivityRead() {
    if (!active || _unread == 0) return;
    _unread = 0;
    notifyListeners();
  }

  DemoTeamCase? findCase(String id) {
    if (!active) return null;
    for (final item in _cases) {
      if (item.incident.incidentId == id) return item;
    }
    return null;
  }

  List<DemoTeamCase> queryCases({
    String query = '',
    String Function(DemoScenario)? titleFor,
    CyberIncidentLifecycleStatus? status,
    ThreatVerdict? severity,
    DemoMember? assignee,
    bool unassignedOnly = false,
    bool mineOnly = false,
    DemoCaseSort sort = DemoCaseSort.newest,
  }) {
    final term = query.trim().toLowerCase();
    final result = cases.where((item) {
      final matchesText =
          term.isEmpty ||
          item.incident.incidentId.toLowerCase().contains(term) ||
          (titleFor?.call(item.scenario) ?? item.scenario.name)
              .toLowerCase()
              .contains(term);
      return matchesText &&
          (status == null || item.incident.lifecycleStatus == status) &&
          (severity == null || item.incident.severity == severity) &&
          (assignee == null || item.assignee == assignee) &&
          (!unassignedOnly || item.assignee == null) &&
          (!mineOnly || item.assignee == DemoMember.analyst);
    }).toList();
    result.sort((a, b) {
      if (sort == DemoCaseSort.priority) {
        final priority = b.priority.index.compareTo(a.priority.index);
        if (priority != 0) return priority;
      }
      final order = a.incident.createdAt.compareTo(b.incident.createdAt);
      return sort == DemoCaseSort.oldest ? order : -order;
    });
    return List.unmodifiable(result);
  }

  DemoMutationResult applyWorkflow(
    String id, {
    required DemoMember? assignee,
    required CyberIncidentLifecycleStatus status,
    required DemoPriority priority,
  }) {
    final current = findCase(id);
    if (current == null) return DemoMutationResult.unavailable;
    if (!validDemoTransition(current.incident.lifecycleStatus, status) ||
        (status != CyberIncidentLifecycleStatus.created && assignee == null)) {
      return DemoMutationResult.invalidTransition;
    }
    if (current.assignee == assignee &&
        current.incident.lifecycleStatus == status &&
        current.priority == priority) {
      return DemoMutationResult.unchanged;
    }
    final at = _clock().toUtc();
    _replace(
      current,
      assignee: assignee,
      status: status,
      priority: priority,
      at: at,
    );
    _record(
      DemoTeamActivity(
        caseId: id,
        type: DemoActivityType.workflow,
        at: at,
        assignee: assignee,
        status: status,
        priority: priority,
      ),
    );
    return DemoMutationResult.applied;
  }

  DemoMutationResult addNote(String id, String input) {
    final current = findCase(id);
    if (current == null) return DemoMutationResult.unavailable;
    final note = input.trim();
    // Reject obvious personal/secret content even in this non-persistent demo.
    // This is not a comprehensive DLP system; the UI instructs synthetic text only.
    if (note.isEmpty ||
        note.length > maxNoteLength ||
        RegExp(
          r'https?://|@|\d{5,}|-----BEGIN|\b(password|otp|token|secret|pin|cvv)\b',
          caseSensitive: false,
        ).hasMatch(note)) {
      return DemoMutationResult.invalidNote;
    }
    final at = _clock().toUtc();
    _replace(
      current,
      assignee: current.assignee,
      status: current.incident.lifecycleStatus,
      priority: current.priority,
      at: at,
    );
    _record(
      DemoTeamActivity(
        caseId: id,
        type: DemoActivityType.note,
        at: at,
        note: note,
      ),
    );
    return DemoMutationResult.applied;
  }

  DemoMutationResult escalate(String id) {
    final current = findCase(id);
    if (current == null) return DemoMutationResult.unavailable;
    if (current.escalated) return DemoMutationResult.unchanged;
    if (current.incident.lifecycleStatus ==
        CyberIncidentLifecycleStatus.resolved) {
      return DemoMutationResult.invalidTransition;
    }
    final at = _clock().toUtc();
    _replace(
      current,
      assignee: current.assignee,
      status: current.incident.lifecycleStatus,
      priority: current.priority,
      at: at,
      escalated: true,
    );
    _record(
      DemoTeamActivity(caseId: id, type: DemoActivityType.escalation, at: at),
    );
    return DemoMutationResult.applied;
  }

  void _replace(
    DemoTeamCase item, {
    required DemoMember? assignee,
    required CyberIncidentLifecycleStatus status,
    required DemoPriority priority,
    required DateTime at,
    bool? escalated,
  }) {
    final index = _cases.indexOf(item);
    _cases[index] = DemoTeamCase(
      scenario: item.scenario,
      priority: priority,
      assignee: assignee,
      escalated: escalated ?? item.escalated,
      incident: item.incident.copyWith(
        updatedAt: at,
        lifecycleStatus: status,
        updatedBy: IncidentActorReference(
          type: IncidentActorType.support,
          reference: 'demo-analyst-a',
        ),
      ),
    );
  }

  void _record(DemoTeamActivity event) {
    _activity.insert(0, event);
    if (_activity.length > maxActivity) _activity.removeLast();
    _unread = (_unread + 1).clamp(0, maxActivity);
    notifyListeners();
  }

  void _seed() {
    _activity.clear();
    _cases = List.generate(DemoScenario.values.length, (i) {
      final id = 'DEMO-CASE-${(i + 1).toString().padLeft(3, '0')}';
      final at = _clock().toUtc().subtract(Duration(hours: 12 - i));
      final outcome = [
        IncidentAnalysisStatus.complete,
        IncidentAnalysisStatus.complete,
        IncidentAnalysisStatus.partial,
        IncidentAnalysisStatus.error,
        IncidentAnalysisStatus.timeout,
        IncidentAnalysisStatus.notConfigured,
        IncidentAnalysisStatus.unknown,
      ][i];
      final verdict = i == 0
          ? ThreatVerdict.high
          : i == 1
          ? ThreatVerdict.medium
          : ThreatVerdict.unknown;
      final status = [
        CyberIncidentLifecycleStatus.created,
        CyberIncidentLifecycleStatus.underReview,
        CyberIncidentLifecycleStatus.additionalInformationRequired,
        CyberIncidentLifecycleStatus.created,
        CyberIncidentLifecycleStatus.created,
        CyberIncidentLifecycleStatus.underReview,
        CyberIncidentLifecycleStatus.resolved,
      ][i];
      final analyst = [
        null,
        DemoMember.analyst,
        DemoMember.lead,
        null,
        null,
        DemoMember.analyst,
        DemoMember.administrator,
      ][i];
      final actor = IncidentActorReference(
        type: IncidentActorType.system,
        reference: 'demo-fixture',
      );
      final incident = CyberIncident(
        incidentId: id,
        userReference: 'demo-citizen-${i + 1}',
        createdAt: at,
        updatedAt: at,
        createdBy: actor,
        updatedBy: actor,
        category: [
          CyberIncidentCategory.financial,
          CyberIncidentCategory.personalSocial,
          CyberIncidentCategory.technical,
          CyberIncidentCategory.technical,
          CyberIncidentCategory.privacy,
          CyberIncidentCategory.technical,
          CyberIncidentCategory.personalSocial,
        ][i],
        subtype: [
          CyberIncidentSubtype.paymentLinkScam,
          CyberIncidentSubtype.accountCompromise,
          CyberIncidentSubtype.suspiciousFile,
          CyberIncidentSubtype.maliciousApplication,
          CyberIncidentSubtype.dataExposure,
          CyberIncidentSubtype.suspiciousUrl,
          CyberIncidentSubtype.impersonation,
        ][i],
        source: CyberIncidentSource.manualReport,
        detectionMethod: IncidentDetectionMethod.unknown,
        severity: verdict,
        analysisStatus: outcome,
        lifecycleStatus: status,
        analysis: IncidentAnalysisReference(
          requestId: 'demo-analysis-${i + 1}',
          status: outcome,
          severity: verdict,
          analyzedAt: at,
          analysisReference: 'demo-snapshot-${i + 1}',
        ),
        evidenceReferences: [
          IncidentEvidenceReference(
            evidenceId: 'DEMO-EVIDENCE-${i + 1}',
            type: i == 2
                ? IncidentEvidenceType.pdf
                : IncidentEvidenceType.message,
            source: IncidentEvidenceSource.other,
            integrityStatus: IncidentEvidenceIntegrityStatus.unverified,
            capturedAt: at,
            retentionClass: IncidentRetentionClass.shortLived,
          ),
        ],
        reporting: IncidentReportingReference(
          state: IncidentReportingState.notStarted,
        ),
        privacy: IncidentPrivacyMetadata(
          sensitivity: IncidentSensitivity.standard,
          retentionClass: IncidentRetentionClass.shortLived,
        ),
        sourceEventReference: 'demo-event-${i + 1}',
        idempotencyKey: 'demo-local-${i + 1}',
      );
      _activity.insert(
        0,
        DemoTeamActivity(caseId: id, type: DemoActivityType.created, at: at),
      );
      return DemoTeamCase(
        incident: incident,
        scenario: DemoScenario.values[i],
        priority: i == 0 || i == 4
            ? DemoPriority.urgent
            : i == 1
            ? DemoPriority.high
            : DemoPriority.routine,
        assignee: analyst,
      );
    });
    _unread = _activity.length;
  }
}
