import 'dart:math';

import 'package:flutter/foundation.dart';

enum ReferralSource { demo, apiDisabled, localApi }

enum ReferralLoadState { idle, loading, ready, failed }

enum ReferralFailure {
  notConfigured,
  identityRequired,
  unauthorized,
  forbidden,
  conflict,
  network,
  timeout,
  unavailable,
  invalidRequest,
  invalidResponse,
}

/// Deliberately excludes raw HTTP errors, response bodies, tokens and headers.
class ReferralException implements Exception {
  const ReferralException(this.failure);
  final ReferralFailure failure;
  @override
  String toString() => 'ReferralException(${failure.name})';
}

/// Keep this command, including its key, unchanged when explicitly retrying.
class CreateReferralRequest {
  const CreateReferralRequest(this.incidentId, {required this.idempotencyKey});
  final String incidentId;
  final String idempotencyKey;
}

class ChangeReferralRequest {
  const ChangeReferralRequest(
    this.referralId, {
    required this.expectedVersion,
    required this.idempotencyKey,
  });
  final String referralId;
  final int expectedVersion;
  final String idempotencyKey;
}

/// Shared operations, not shared authorization. The type parameters keep CP2's
/// synthetic identifiers/terminal demo state separate from real API records.
/// Repositories never derive roles or scopes from these commands.
abstract interface class ReferralRepository<R, A> implements Listenable {
  ReferralSource get source;
  ReferralLoadState get loadState;
  ReferralFailure? get failure;
  List<R> get cachedReferrals;
  List<A> get cachedActivity;
  R? cachedReferral(String id);
  Future<R> create(CreateReferralRequest request);
  Future<List<R>> list();
  Future<R> fetch(String id);
  Future<R> startReview(ChangeReferralRequest request);
  Future<R> requestInformation(ChangeReferralRequest request);
  Future<R> recordResponse(ChangeReferralRequest request);
  Future<List<A>> history(String id);
}

String newReferralIdempotencyKey() {
  final random = Random.secure();
  final bytes = List.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 15) | 64;
  bytes[8] = (bytes[8] & 63) | 128;
  final hex = bytes.map((n) => n.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}

bool isReferralUuid(String value) => RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
).hasMatch(value);
