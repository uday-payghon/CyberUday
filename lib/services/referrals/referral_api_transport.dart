import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'referral_repository.dart';

/// Future implementations must obtain a fresh session only after trusted-server
/// staff/external identity verification. Citizen Firebase/demo sessions are NOT
/// implementations of this boundary. The server still authorizes every request.
abstract interface class ReferralSessionProvider {
  Future<ReferralSession?> currentSession();
}

class ReferralSession {
  const ReferralSession({required this.accessToken, required this.expiresAt});
  final String accessToken;
  final DateTime expiresAt;
  @override
  String toString() => 'ReferralSession(<redacted>)';
}

class UnavailableReferralSessionProvider implements ReferralSessionProvider {
  const UnavailableReferralSessionProvider();
  @override
  Future<ReferralSession?> currentSession() async => null;
}

class ReferralHttpRequest {
  const ReferralHttpRequest(
    this.method,
    this.endpoint,
    this.headers,
    this.body,
  );
  final String method;
  final Uri endpoint;
  final Map<String, String> headers;
  final Map<String, Object>? body;
  @override
  String toString() => 'ReferralHttpRequest($method, <redacted>)';
}

class ReferralHttpResponse {
  const ReferralHttpResponse(this.statusCode, this.body);
  final int statusCode;
  final String body;
  @override
  String toString() => 'ReferralHttpResponse($statusCode, <redacted>)';
}

abstract interface class ReferralApiTransport {
  Future<ReferralHttpResponse> send(ReferralHttpRequest request);
}

/// Local/test-only transport in S4.2. No HTTPS/staging/production activation is
/// configured. Literal loopback addresses avoid DNS rebinding; redirects never
/// receive bearer credentials. An endpoint alone never grants a server role.
bool isLocalReferralEndpoint(Uri uri) =>
    kDebugMode &&
    uri.scheme == 'http' &&
    (uri.host == '127.0.0.1' || uri.host == '::1') &&
    uri.userInfo.isEmpty &&
    uri.query.isEmpty &&
    uri.fragment.isEmpty;

class LocalReferralHttpTransport implements ReferralApiTransport {
  LocalReferralHttpTransport({
    required http.Client client,
    this.timeout = const Duration(seconds: 10),
    this.maxResponseBytes = 512 * 1024,
  }) : _client = client;
  final http.Client _client;
  final Duration timeout;
  final int maxResponseBytes;
  @override
  Future<ReferralHttpResponse> send(ReferralHttpRequest request) async {
    if (!isLocalReferralEndpoint(request.endpoint) ||
        timeout <= Duration.zero ||
        maxResponseBytes < 1) {
      throw const ReferralException(ReferralFailure.notConfigured);
    }
    try {
      // No automatic retries, redirects, or fallback to a demo source.
      return await _send(request).timeout(timeout);
    } on ReferralException {
      rethrow;
    } on TimeoutException {
      throw const ReferralException(ReferralFailure.timeout);
    } catch (_) {
      throw const ReferralException(ReferralFailure.network);
    }
  }

  Future<ReferralHttpResponse> _send(ReferralHttpRequest input) async {
    final clock = Stopwatch()..start();
    final request = http.Request(input.method, input.endpoint)
      ..followRedirects = false
      ..headers.addAll(input.headers);
    if (input.body != null) request.body = jsonEncode(input.body);
    final response = await _client.send(request).timeout(timeout);
    final bytes = BytesBuilder(copy: false);
    final subscription = response.stream.listen(null);
    final result = Completer<ReferralHttpResponse>();
    final remaining = timeout - clock.elapsed;
    if (remaining <= Duration.zero) {
      await subscription.cancel();
      throw const ReferralException(ReferralFailure.timeout);
    }
    final timer = Timer(remaining, () {
      subscription.cancel();
      if (!result.isCompleted) {
        result.completeError(const ReferralException(ReferralFailure.timeout));
      }
    });
    subscription.onData((data) {
      if (bytes.length + data.length > maxResponseBytes) {
        subscription.cancel();
        if (!result.isCompleted) {
          result.completeError(
            const ReferralException(ReferralFailure.invalidResponse),
          );
        }
      } else {
        bytes.add(data);
      }
    });
    subscription.onError((Object error, StackTrace stack) {
      if (!result.isCompleted) {
        result.completeError(const ReferralException(ReferralFailure.network));
      }
    });
    subscription.onDone(() {
      if (!result.isCompleted) {
        try {
          result.complete(
            ReferralHttpResponse(
              response.statusCode,
              utf8.decode(bytes.takeBytes()),
            ),
          );
        } catch (_) {
          result.completeError(
            const ReferralException(ReferralFailure.invalidResponse),
          );
        }
      }
    });
    try {
      return await result.future;
    } finally {
      timer.cancel();
    }
  }
}
