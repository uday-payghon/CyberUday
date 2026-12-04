import 'package:flutter/foundation.dart';

import '../../models/cyber_incident.dart';
import '../../services/referrals/referral_repository.dart';

const bool cellDemoEnabled =
    kDebugMode &&
    bool.fromEnvironment('CYBER_UDAY_CELL_DEMO', defaultValue: false);

enum DemoReferralStatus { pending, reviewing, informationRequested, reviewed }

class DemoReferralEvent {
  const DemoReferralEvent(this.incidentId, this.status, this.at);
  final String incidentId;
  final DemoReferralStatus status;
  final DateTime at;
}

class DemoReferral {
  const DemoReferral(
    this.incident,
    this.status,
    this.updatedAt, {
    this.workflowVersion = 1,
  });
  // Synthetic, immutable analysis/evidence references only. Never a real case.
  final CyberIncident incident;
  final DemoReferralStatus status;
  final DateTime updatedAt;
  final int workflowVersion;
}

/// Transient shared simulation data, NOT a trusted resource/authorization source.
/// No disk, network, Firebase, or production repository adapters belong here.
class DemoReferralStore extends ChangeNotifier
    implements ReferralRepository<DemoReferral, DemoReferralEvent> {
  DemoReferralStore({
    DateTime Function()? clock,
    CyberIncident? Function(String)? resolveIncident,
  }) : _clock = clock ?? DateTime.now,
       _resolveIncident = resolveIncident;
  final DateTime Function() _clock;
  final CyberIncident? Function(String)? _resolveIncident;
  ReferralLoadState _state = ReferralLoadState.idle;
  ReferralFailure? _failure;
  @override
  ReferralSource get source => ReferralSource.demo;
  @override
  ReferralLoadState get loadState => _state;
  @override
  ReferralFailure? get failure => _failure;
  @override
  List<DemoReferral> get cachedReferrals => referrals;
  @override
  List<DemoReferralEvent> get cachedActivity => events;
  @override
  DemoReferral? cachedReferral(String id) => find(id);
  final Map<String, DemoReferral> _referrals = {};
  final List<DemoReferralEvent> _events = [];
  List<DemoReferral> get referrals => List.unmodifiable(_referrals.values);
  List<DemoReferralEvent> get events => List.unmodifiable(_events);
  DemoReferral? find(String id) => _referrals[id];

  @override
  Future<DemoReferral> create(CreateReferralRequest request) => _perform(() {
    if (!isReferralUuid(request.idempotencyKey)) {
      throw const ReferralException(ReferralFailure.invalidRequest);
    }
    if (find(request.incidentId) != null) {
      throw const ReferralException(ReferralFailure.conflict);
    }
    final incident = _resolveIncident?.call(request.incidentId);
    if (incident == null || !submit(incident)) {
      throw const ReferralException(ReferralFailure.forbidden);
    }
    return find(request.incidentId)!;
  });
  @override
  Future<List<DemoReferral>> list() => _perform(() => referrals);
  @override
  Future<DemoReferral> fetch(String id) => _perform(() => _required(id));
  @override
  Future<List<DemoReferralEvent>> history(String id) => _perform(() {
    _required(id);
    return List.unmodifiable(events.where((e) => e.incidentId == id));
  });
  @override
  Future<DemoReferral> startReview(ChangeReferralRequest request) =>
      _change(request, DemoReferralStatus.reviewing);
  @override
  Future<DemoReferral> requestInformation(ChangeReferralRequest request) =>
      _change(request, DemoReferralStatus.informationRequested);
  // CP2 has no Team response action yet. Never reinterpret demo completion as
  // the backend's RESPONSE_RECORDED. That integration remains explicitly absent.
  @override
  Future<DemoReferral> recordResponse(ChangeReferralRequest request) =>
      _perform(
        () => throw const ReferralException(ReferralFailure.unavailable),
      );
  Future<DemoReferral> _change(
    ChangeReferralRequest request,
    DemoReferralStatus next,
  ) => _perform(() {
    if (!isReferralUuid(request.idempotencyKey)) {
      throw const ReferralException(ReferralFailure.invalidRequest);
    }
    if (_required(request.referralId).workflowVersion !=
            request.expectedVersion ||
        !transition(request.referralId, next)) {
      throw const ReferralException(ReferralFailure.conflict);
    }
    return find(request.referralId)!;
  });
  DemoReferral _required(String id) =>
      find(id) ?? (throw const ReferralException(ReferralFailure.forbidden));
  Future<T> _perform<T>(T Function() work) async {
    _state = ReferralLoadState.loading;
    _failure = null;
    notifyListeners();
    try {
      if (!cellDemoEnabled) {
        throw const ReferralException(ReferralFailure.notConfigured);
      }
      final value = work();
      _state = ReferralLoadState.ready;
      notifyListeners();
      return value;
    } on ReferralException catch (error) {
      _state = ReferralLoadState.failed;
      _failure = error.failure;
      notifyListeners();
      rethrow;
    }
  }

  bool submit(CyberIncident incident) {
    if (!cellDemoEnabled ||
        !incident.incidentId.startsWith('DEMO-CASE-') ||
        _referrals.containsKey(incident.incidentId) ||
        _referrals.length >= 7 ||
        incident.lifecycleStatus == CyberIncidentLifecycleStatus.resolved) {
      return false;
    }
    _save(incident, DemoReferralStatus.pending);
    return true;
  }

  bool transition(String id, DemoReferralStatus status) {
    final referral = find(id);
    if (!cellDemoEnabled || referral == null) return false;
    final valid = switch (referral.status) {
      DemoReferralStatus.pending => status == DemoReferralStatus.reviewing,
      DemoReferralStatus.reviewing =>
        status == DemoReferralStatus.informationRequested ||
            status == DemoReferralStatus.reviewed,
      DemoReferralStatus.informationRequested =>
        status == DemoReferralStatus.reviewing,
      DemoReferralStatus.reviewed => false,
    };
    if (!valid) return false;
    _save(referral.incident, status);
    return true;
  }

  void _save(CyberIncident incident, DemoReferralStatus status) {
    final at = _clock().toUtc();
    _referrals[incident.incidentId] = DemoReferral(
      incident,
      status,
      at,
      workflowVersion:
          (_referrals[incident.incidentId]?.workflowVersion ?? 0) + 1,
    );
    _events.insert(0, DemoReferralEvent(incident.incidentId, status, at));
    if (_events.length > 200) _events.removeLast();
    notifyListeners();
  }

  void reset() {
    _referrals.clear();
    _events.clear();
    _state = ReferralLoadState.idle;
    _failure = null;
    notifyListeners();
  }
}

/// Separate demo session; a citizen/Team session cannot satisfy this gate.
class CellDemoSession extends ChangeNotifier {
  CellDemoSession(this.store);
  final DemoReferralStore store;
  ReferralRepository<DemoReferral, DemoReferralEvent> get repository => store;
  bool _active = false;
  bool get active => cellDemoEnabled && _active;
  bool begin() {
    if (!cellDemoEnabled) return false;
    _active = true;
    notifyListeners();
    return true;
  }

  bool review(String id, DemoReferralStatus status) =>
      active && store.transition(id, status);

  Future<void> reviewUsingRepository(
    String id,
    DemoReferralStatus status,
  ) async {
    if (!active) {
      throw const ReferralException(ReferralFailure.identityRequired);
    }
    // This action belongs solely to CP2; no corresponding server endpoint exists.
    if (status == DemoReferralStatus.reviewed) {
      if (!review(id, status)) {
        throw const ReferralException(ReferralFailure.conflict);
      }
      return;
    }
    final current = repository.cachedReferral(id);
    if (current == null) {
      throw const ReferralException(ReferralFailure.forbidden);
    }
    final command = ChangeReferralRequest(
      id,
      expectedVersion: current.workflowVersion,
      idempotencyKey: newReferralIdempotencyKey(),
    );
    if (status == DemoReferralStatus.reviewing) {
      await repository.startReview(command);
    } else if (status == DemoReferralStatus.informationRequested) {
      await repository.requestInformation(command);
    } else {
      throw const ReferralException(ReferralFailure.invalidRequest);
    }
  }

  void signOut() {
    _active = false;
    notifyListeners();
  }
}
