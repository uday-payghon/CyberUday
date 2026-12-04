import '../services/referrals/referral_repository.dart';
import 'cyber_incident.dart';
import 'threat_analysis.dart';

enum ApiReferralStatus {
  submitted,
  underReview,
  informationRequested,
  responseRecorded,
}

enum ReferralPriority { routine, high, urgent }

enum ApiReferralAction {
  create,
  startReview,
  requestInformation,
  recordResponse,
}

/// Server-derived display capabilities; never an authorization decision cache.
class ApiReferralAccess {
  ApiReferralAccess.fromJson(Map<String, dynamic> json)
    : actorUid = _actor(json['actorUid']),
      teamIncidents = _incidentIds(json['teamIncidents']),
      reviewerIncidents = _incidentIds(json['reviewerIncidents']);
  final String actorUid;
  final List<String> teamIncidents, reviewerIncidents;
}

List<String> _incidentIds(dynamic value) {
  if (value is! List || value.length > 100) _invalid();
  final ids = value.map(_uuid).toList();
  if (ids.toSet().length != ids.length) _invalid();
  return List.unmodifiable(ids);
}

/// S4.1 metadata snapshot. No demo-state coercion or new risk scoring.
class ApiReferral {
  ApiReferral.fromJson(Map<String, dynamic> json)
    : referralId = _uuid(json['referralId']),
      incidentId = _uuid(json['incidentId']),
      teamOrganization = _uuid(json['teamOrganization']),
      receivingOrganization = _uuid(json['receivingOrganization']),
      status = _status(json['status']),
      analysisStatus = _analysis(json['analysisStatus']),
      severity = _severity(json['severity']),
      priority = _priority(json['priority']),
      requestingActor = _actor(json['requestingActor']),
      createdAt = _time(json['createdAt']),
      updatedAt = _time(json['updatedAt']),
      workflowVersion = _version(json['workflowVersion']),
      evidenceReferences = _evidence(json['evidenceReferences']) {
    if (updatedAt.isBefore(createdAt) ||
        (analysisStatus != IncidentAnalysisStatus.complete &&
            severity == ThreatVerdict.low)) {
      throw const ReferralException(ReferralFailure.invalidResponse);
    }
  }
  final String referralId,
      incidentId,
      teamOrganization,
      receivingOrganization,
      requestingActor;
  final ApiReferralStatus status;
  final IncidentAnalysisStatus analysisStatus;
  final ThreatVerdict severity;
  final ReferralPriority priority;
  final DateTime createdAt, updatedAt;
  final List<String> evidenceReferences;
  final int workflowVersion;
}

class ApiReferralActivity {
  ApiReferralActivity.fromJson(Map<String, dynamic> json)
    : eventId = _uuid(json['eventId']),
      referralId = _uuid(json['referralId']),
      action = _action(json['action']),
      actorUid = _actor(json['actorUid']),
      status = _status(json['status']),
      workflowVersion = _version(json['workflowVersion']),
      occurredAt = _time(json['occurredAt']),
      correlationId = _uuid(json['correlationId']);
  final String eventId, referralId, actorUid, correlationId;
  final ApiReferralAction action;
  final ApiReferralStatus status;
  final int workflowVersion;
  final DateTime occurredAt;
}

Never _invalid() =>
    throw const ReferralException(ReferralFailure.invalidResponse);
String _uuid(dynamic value) =>
    value is String && isReferralUuid(value) ? value : _invalid();
String _actor(dynamic value) =>
    value is String && RegExp(r'^[A-Za-z0-9:_-]{1,128}$').hasMatch(value)
    ? value
    : _invalid();
int _version(dynamic value) =>
    value is int && value >= 1 && value <= 9007199254740991
    ? value
    : _invalid();
DateTime _time(dynamic value) {
  if (value is! String || !RegExp(r'(Z|[+-]\d{2}:\d{2})$').hasMatch(value)) {
    _invalid();
  }
  return DateTime.tryParse(value)?.toUtc() ?? _invalid();
}

List<String> _evidence(dynamic value) {
  if (value is! List || value.length > 16) _invalid();
  return List.unmodifiable(value.map(_uuid));
}

ApiReferralStatus _status(dynamic value) => switch (value) {
  'SUBMITTED' => ApiReferralStatus.submitted,
  'UNDER_REVIEW' => ApiReferralStatus.underReview,
  'INFORMATION_REQUESTED' => ApiReferralStatus.informationRequested,
  'RESPONSE_RECORDED' => ApiReferralStatus.responseRecorded,
  _ => _invalid(),
};
IncidentAnalysisStatus _analysis(dynamic value) => switch (value) {
  'COMPLETE' => IncidentAnalysisStatus.complete,
  'UNKNOWN' => IncidentAnalysisStatus.unknown,
  'PARTIAL' => IncidentAnalysisStatus.partial,
  'ERROR' => IncidentAnalysisStatus.error,
  'TIMEOUT' => IncidentAnalysisStatus.timeout,
  'NOT_CONFIGURED' => IncidentAnalysisStatus.notConfigured,
  _ => _invalid(),
};
ThreatVerdict _severity(dynamic value) => switch (value) {
  'LOW' => ThreatVerdict.low,
  'MEDIUM' => ThreatVerdict.medium,
  'HIGH' => ThreatVerdict.high,
  'CRITICAL' => ThreatVerdict.critical,
  'UNKNOWN' => ThreatVerdict.unknown,
  _ => _invalid(),
};
ReferralPriority _priority(dynamic value) => switch (value) {
  'ROUTINE' => ReferralPriority.routine,
  'HIGH' => ReferralPriority.high,
  'URGENT' => ReferralPriority.urgent,
  _ => _invalid(),
};
ApiReferralAction _action(dynamic value) => switch (value) {
  'CREATE' => ApiReferralAction.create,
  'START_REVIEW' => ApiReferralAction.startReview,
  'REQUEST_INFORMATION' => ApiReferralAction.requestInformation,
  'RECORD_RESPONSE' => ApiReferralAction.recordResponse,
  _ => _invalid(),
};
