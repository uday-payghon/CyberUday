import '../../l10n/app_localizations.dart';
import '../../models/cyber_incident.dart';
import '../../models/threat_analysis.dart';
import 'team_demo_workspace.dart';

/// Enum presentation mappings only; all translated text lives in existing ARBs.
extension TeamDemoLabels on AppLocalizations {
  String scenario(DemoScenario value) => switch (value) {
    DemoScenario.payment => teamCasePayment,
    DemoScenario.account => teamCaseAccount,
    DemoScenario.document => teamCaseDocument,
    DemoScenario.application => teamCaseApplication,
    DemoScenario.privacy => teamCasePrivacy,
    DemoScenario.link => teamCaseLink,
    DemoScenario.impersonation => teamCaseImpersonation,
  };
  String member(DemoMember? value) => switch (value) {
    DemoMember.analyst => teamAnalyst,
    DemoMember.lead => teamLead,
    DemoMember.administrator => teamAdmin,
    null => portalUnassigned,
  };
  String role(DemoMember value) => switch (value) {
    DemoMember.analyst => teamRoleAnalyst,
    DemoMember.lead => teamRoleLead,
    DemoMember.administrator => teamRoleAdmin,
  };
  String priority(DemoPriority value) => switch (value) {
    DemoPriority.routine => teamRoutine,
    DemoPriority.high => teamPriorityHigh,
    DemoPriority.urgent => teamUrgent,
  };
  String lifecycle(CyberIncidentLifecycleStatus value) => switch (value) {
    CyberIncidentLifecycleStatus.created => teamTriage,
    CyberIncidentLifecycleStatus.underReview => teamReview,
    CyberIncidentLifecycleStatus.additionalInformationRequired => teamNeedsInfo,
    CyberIncidentLifecycleStatus.resolved => teamResolved,
    _ => teamUnknown,
  };
  String verdict(ThreatVerdict value) => switch (value) {
    ThreatVerdict.low => teamLow,
    ThreatVerdict.medium => teamMedium,
    ThreatVerdict.high => teamPriorityHigh,
    ThreatVerdict.critical => teamCritical,
    ThreatVerdict.unknown => teamUnknown,
  };
  String analysis(IncidentAnalysisStatus value) => switch (value) {
    IncidentAnalysisStatus.complete => teamComplete,
    IncidentAnalysisStatus.partial => teamPartial,
    IncidentAnalysisStatus.unknown => teamUnknown,
    IncidentAnalysisStatus.error => teamError,
    IncidentAnalysisStatus.timeout => teamTimeout,
    IncidentAnalysisStatus.notConfigured => teamNotConfigured,
  };
  String category(CyberIncidentCategory value) => switch (value) {
    CyberIncidentCategory.financial => teamFinancial,
    CyberIncidentCategory.personalSocial => teamPersonal,
    CyberIncidentCategory.technical => teamTechnical,
    CyberIncidentCategory.privacy => teamPrivacy,
    CyberIncidentCategory.other => teamOther,
  };
  String activityType(DemoActivityType value) => switch (value) {
    DemoActivityType.created => teamEventCreated,
    DemoActivityType.workflow => teamEventWorkflow,
    DemoActivityType.note => teamEventNote,
    DemoActivityType.escalation => teamEventEscalation,
  };
}
