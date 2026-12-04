import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../models/api_referral.dart';
import 'referral_api_transport.dart';
import 'referral_repository.dart';

/// Not registered in application startup or any demo session. S4.2 provides no
/// production activation switch or real privileged session provider.
class ReferralApiRepository extends ChangeNotifier
    implements ReferralRepository<ApiReferral, ApiReferralActivity> {
  ReferralApiRepository.unconfigured()
    : _endpoint = null,
      _transport = null,
      _sessions = const UnavailableReferralSessionProvider();

  /// Explicit local contract seam for mock transport tests/future local identity
  /// integration. Only debug + literal loopback is accepted, never production.
  ReferralApiRepository.localContract({
    required Uri endpoint,
    required ReferralApiTransport transport,
    required ReferralSessionProvider sessions,
  }) : _endpoint = endpoint,
       _transport = transport,
       _sessions = sessions;

  final Uri? _endpoint;
  final ReferralApiTransport? _transport;
  final ReferralSessionProvider _sessions;
  final Map<String, ApiReferral> _records = {};
  final Map<String, List<ApiReferralActivity>> _history = {};
  ReferralLoadState _state = ReferralLoadState.idle;
  ReferralFailure? _failure;
  bool _disposed = false;
  bool _busy = false;
  int _sessionEpoch = 0;

  /// Future identity adapters must call this on sign-out/account/scope changes,
  /// before exposing a different session. Never persist this cache across users.
  void invalidateSession() {
    _sessionEpoch++;
    _records.clear();
    _history.clear();
    _state = ReferralLoadState.idle;
    _failure = null;
    _notify();
  }

  @override
  ReferralSource get source =>
      _endpoint != null &&
          isLocalReferralEndpoint(_endpoint) &&
          (_endpoint.path.isEmpty || _endpoint.path == '/') &&
          _transport != null
      ? ReferralSource.localApi
      : ReferralSource.apiDisabled;
  @override
  ReferralLoadState get loadState => _state;
  @override
  ReferralFailure? get failure => _failure;
  @override
  List<ApiReferral> get cachedReferrals => List.unmodifiable(_records.values);
  @override
  List<ApiReferralActivity> get cachedActivity =>
      List.unmodifiable(_history.values.expand((items) => items));
  @override
  ApiReferral? cachedReferral(String id) => _records[id.toLowerCase()];

  Future<ApiReferralAccess> access() => _run(
    () async =>
        ApiReferralAccess.fromJson(_object(await _exchange('GET', '/session'))),
  );

  @override
  Future<ApiReferral> create(CreateReferralRequest request) => _run(() async {
    _requireUuid(request.incidentId);
    _requireUuid(request.idempotencyKey);
    final referral = ApiReferral.fromJson(
      _object(
        await _exchange(
          'POST',
          '',
          body: {'incidentId': request.incidentId.toLowerCase()},
          key: request.idempotencyKey,
        ),
      ),
    );
    if (referral.incidentId.toLowerCase() != request.incidentId.toLowerCase()) {
      _invalid();
    }
    _records[referral.referralId.toLowerCase()] = referral;
    return referral;
  });

  @override
  Future<List<ApiReferral>> list() => _run(() async {
    final records = _array(
      await _exchange('GET', ''),
    ).map((v) => ApiReferral.fromJson(_object(v))).toList();
    if (records.map((r) => r.referralId.toLowerCase()).toSet().length !=
        records.length) {
      _invalid();
    }
    _records.clear();
    _history.clear();
    _records.addEntries(
      records.map((r) => MapEntry(r.referralId.toLowerCase(), r)),
    );
    return List.unmodifiable(records);
  });

  @override
  Future<ApiReferral> fetch(String id) => _run(() async {
    _requireUuid(id);
    final referral = ApiReferral.fromJson(
      _object(await _exchange('GET', '/${id.toLowerCase()}')),
    );
    if (referral.referralId.toLowerCase() != id.toLowerCase()) _invalid();
    _records[id.toLowerCase()] = referral;
    return referral;
  });

  @override
  Future<ApiReferral> startReview(ChangeReferralRequest request) =>
      _change(request, 'START_REVIEW');
  @override
  Future<ApiReferral> requestInformation(ChangeReferralRequest request) =>
      _change(request, 'REQUEST_INFORMATION');
  @override
  Future<ApiReferral> recordResponse(ChangeReferralRequest request) =>
      _change(request, 'RECORD_RESPONSE');
  Future<ApiReferral> _change(
    ChangeReferralRequest request,
    String action,
  ) => _run(() async {
    _requireUuid(request.referralId);
    _requireUuid(request.idempotencyKey);
    if (request.expectedVersion < 1 ||
        request.expectedVersion >= 9007199254740991) {
      throw const ReferralException(ReferralFailure.invalidRequest);
    }
    final referral = ApiReferral.fromJson(
      _object(
        await _exchange(
          'POST',
          '/${request.referralId.toLowerCase()}/actions',
          body: {'action': action, 'expectedVersion': request.expectedVersion},
          key: request.idempotencyKey,
        ),
      ),
    );
    // An exact replay may return a newer current record, but never a stale one.
    if (referral.referralId.toLowerCase() != request.referralId.toLowerCase() ||
        referral.workflowVersion <= request.expectedVersion) {
      _invalid();
    }
    _records[referral.referralId.toLowerCase()] = referral;
    return referral;
  });

  @override
  Future<List<ApiReferralActivity>> history(String id) => _run(() async {
    _requireUuid(id);
    final records = _array(
      await _exchange('GET', '/${id.toLowerCase()}/activity'),
    ).map((v) => ApiReferralActivity.fromJson(_object(v))).toList();
    if (records.any((r) => r.referralId.toLowerCase() != id.toLowerCase()) ||
        records.map((r) => r.eventId).toSet().length != records.length) {
      _invalid();
    }
    _history[id.toLowerCase()] = List.unmodifiable(records);
    return List.unmodifiable(records);
  });

  Future<dynamic> _exchange(
    String method,
    String suffix, {
    Map<String, Object>? body,
    String? key,
  }) async {
    ReferralSession? session;
    try {
      session = await _sessions.currentSession().timeout(
        const Duration(seconds: 10),
      );
    } on TimeoutException {
      throw const ReferralException(ReferralFailure.timeout);
    } catch (_) {
      throw const ReferralException(ReferralFailure.identityRequired);
    }
    if (session == null ||
        !session.expiresAt.isAfter(DateTime.now()) ||
        session.accessToken.isEmpty ||
        session.accessToken.length > 8192 ||
        RegExp(r'\s').hasMatch(session.accessToken)) {
      throw const ReferralException(ReferralFailure.identityRequired);
    }
    final response = await _transport!
        .send(
          ReferralHttpRequest(
            method,
            _endpoint!.replace(path: '/api/referrals$suffix'),
            Map.unmodifiable({
              'Authorization': 'Bearer ${session.accessToken}',
              'Accept': 'application/json',
              if (body != null) 'Content-Type': 'application/json',
              'Idempotency-Key': ?key,
            }),
            body == null ? null : Map.unmodifiable(body),
          ),
        )
        .timeout(const Duration(seconds: 10));
    if (_disposed || !session.expiresAt.isAfter(DateTime.now())) {
      throw const ReferralException(ReferralFailure.identityRequired);
    }
    final error = switch (response.statusCode) {
      200 => null,
      401 => ReferralFailure.unauthorized,
      403 => ReferralFailure.forbidden,
      409 => ReferralFailure.conflict,
      400 => ReferralFailure.invalidRequest,
      503 => ReferralFailure.unavailable,
      _ => ReferralFailure.invalidResponse,
    };
    if (error != null) throw ReferralException(error);
    if (response.body.length > 512 * 1024) _invalid();
    try {
      return jsonDecode(response.body);
    } catch (_) {
      throw const ReferralException(ReferralFailure.invalidResponse);
    }
  }

  Future<T> _run<T>(Future<T> Function() work) async {
    // One client request at a time prevents a late response from repopulating a
    // cache after another request has invalidated the organizational session.
    if (_busy) throw const ReferralException(ReferralFailure.unavailable);
    _busy = true;
    final epoch = _sessionEpoch;
    _state = ReferralLoadState.loading;
    _failure = null;
    _notify();
    try {
      if (source == ReferralSource.apiDisabled || _disposed) {
        throw const ReferralException(ReferralFailure.notConfigured);
      }
      final value = await work();
      if (epoch != _sessionEpoch || _disposed) {
        throw const ReferralException(ReferralFailure.identityRequired);
      }
      _state = ReferralLoadState.ready;
      _notify();
      return value;
    } catch (error) {
      _failure = error is ReferralException
          ? error.failure
          : error is TimeoutException
          ? ReferralFailure.timeout
          : ReferralFailure.network;
      if ({
        ReferralFailure.unauthorized,
        ReferralFailure.forbidden,
        ReferralFailure.identityRequired,
        ReferralFailure.notConfigured,
      }.contains(_failure)) {
        _records.clear();
        _history.clear();
      }
      _state = ReferralLoadState.failed;
      _notify();
      throw ReferralException(_failure!);
    } finally {
      _busy = false;
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _records.clear();
    _history.clear();
    super.dispose();
  }
}

void _requireUuid(String value) {
  if (!isReferralUuid(value)) {
    throw const ReferralException(ReferralFailure.invalidRequest);
  }
}

Never _invalid() =>
    throw const ReferralException(ReferralFailure.invalidResponse);
Map<String, dynamic> _object(dynamic value) =>
    value is Map<String, dynamic> ? value : _invalid();
List<dynamic> _array(dynamic value) =>
    value is List && value.length <= 100 ? value : _invalid();
