import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cyberuday/dev/portal_demo/demo_referral_store.dart';
import 'package:cyberuday/dev/team_portal/team_demo_workspace.dart';
import 'package:cyberuday/models/api_referral.dart';
import 'package:cyberuday/models/cyber_incident.dart';
import 'package:cyberuday/models/threat_analysis.dart';
import 'package:cyberuday/services/referrals/referral_api_repository.dart';
import 'package:cyberuday/services/referrals/referral_api_transport.dart';
import 'package:cyberuday/services/referrals/referral_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const referralId = '10000000-0000-4000-8000-000000000001';
const incidentId = '10000000-0000-4000-8000-000000000002';
const key = '60000000-0000-4000-8000-000000000001';
final fixture =
    jsonDecode(
          File(
            'services/trusted-api/src/test/resources/contracts/referral.json',
          ).readAsStringSync(),
        )
        as Map<String, dynamic>;
Map<String, dynamic> referral([Map<String, Object> values = const {}]) => {
  ...fixture['referral'] as Map<String, dynamic>,
  ...values,
};
Matcher failure(ReferralFailure value) =>
    isA<ReferralException>().having((e) => e.failure, 'safe failure', value);

class TestSessions implements ReferralSessionProvider {
  ReferralSession? session = ReferralSession(
    accessToken: 'opaque-contract-test-value',
    expiresAt: DateTime.now().add(const Duration(minutes: 5)),
  );
  @override
  Future<ReferralSession?> currentSession() async => session;
}

class FakeTransport implements ReferralApiTransport {
  final List<ReferralHttpRequest> requests = [];
  Future<ReferralHttpResponse> Function(ReferralHttpRequest)? handler;
  Object? body = referral();
  int status = 200;
  @override
  Future<ReferralHttpResponse> send(ReferralHttpRequest request) async {
    requests.add(request);
    return handler?.call(request) ??
        ReferralHttpResponse(status, jsonEncode(body));
  }
}

void main() {
  late TestSessions sessions;
  late FakeTransport transport;
  late ReferralApiRepository repository;
  setUp(() {
    sessions = TestSessions();
    transport = FakeTransport();
    repository = ReferralApiRepository.localContract(
      endpoint: Uri.parse('http://127.0.0.1:18080'),
      transport: transport,
      sessions: sessions,
    );
  });
  tearDown(() => repository.dispose());

  test(
    'shared Spring fixture maps uncertainty, separate priority and opaque metadata',
    () {
      final value = ApiReferral.fromJson(referral());
      expect(value.referralId, referralId);
      expect(value.incidentId, incidentId);
      expect(value.analysisStatus, IncidentAnalysisStatus.partial);
      expect(value.severity, ThreatVerdict.unknown);
      expect(value.priority, ReferralPriority.urgent);
      expect(value.status, ApiReferralStatus.submitted);
      expect(value.workflowVersion, 1);
      expect(() => value.evidenceReferences.clear(), throwsUnsupportedError);
      final activity = ApiReferralActivity.fromJson(
        Map<String, dynamic>.from(fixture['activity']),
      );
      expect(activity.referralId, referralId);
      expect(activity.action, ApiReferralAction.create);
    },
  );

  test(
    'all server status/analysis values preserved; unsupported demo status never coerced',
    () {
      for (final name in [
        'COMPLETE',
        'UNKNOWN',
        'PARTIAL',
        'ERROR',
        'TIMEOUT',
        'NOT_CONFIGURED',
      ]) {
        final model = ApiReferral.fromJson(referral({'analysisStatus': name}));
        expect(model.severity, ThreatVerdict.unknown);
      }
      for (final name in [
        'SUBMITTED',
        'UNDER_REVIEW',
        'INFORMATION_REQUESTED',
        'RESPONSE_RECORDED',
      ]) {
        expect(
          ApiReferral.fromJson(referral({'status': name})).status,
          isA<ApiReferralStatus>(),
        );
      }
      for (final values in <Map<String, Object>>[
        {'status': 'REVIEWED'},
        {'analysisStatus': 'SAFE'},
        {'severity': 'SAFE'},
        {'priority': 'CRITICAL'},
        {'severity': 'LOW'},
        {'referralId': 'DEMO-CASE-001'},
        {
          'evidenceReferences': ['https://invalid.example'],
        },
        {'evidenceReferences': List.filled(17, referralId)},
        {'workflowVersion': 0},
        {'createdAt': '2026-11-06'},
        {'requestingActor': 'private@example.invalid'},
        {'updatedAt': '2020-01-01T00:00:00Z'},
      ]) {
        expect(
          () => ApiReferral.fromJson(referral(values)),
          throwsA(failure(ReferralFailure.invalidResponse)),
          reason: values.keys.join(','),
        );
      }
    },
  );

  test(
    'create sends only incident reference and stable idempotency header',
    () async {
      final states = <ReferralLoadState>[];
      repository.addListener(() => states.add(repository.loadState));
      final command = CreateReferralRequest(incidentId, idempotencyKey: key);
      final created = await repository.create(command);
      final replay = await repository.create(command);
      expect(created.referralId, replay.referralId);
      expect(states, [
        ReferralLoadState.loading,
        ReferralLoadState.ready,
        ReferralLoadState.loading,
        ReferralLoadState.ready,
      ]);
      for (final request in transport.requests) {
        expect(request.method, 'POST');
        expect(request.endpoint.path, '/api/referrals');
        expect(request.body, fixture['create']);
        expect(request.headers['Idempotency-Key'], key);
        expect(
          request.headers['Authorization'],
          'Bearer ${sessions.session!.accessToken}',
        );
        expect(request.body!.containsKey('role'), isFalse);
      }
      expect(repository.source, ReferralSource.localApi);
      expect(repository.cachedReferrals, hasLength(1));
    },
  );

  test(
    'scoped list/detail/history use exact paths and no client role or organization query',
    () async {
      transport.body = [referral()];
      expect(await repository.list(), hasLength(1));
      transport.body = referral();
      expect((await repository.fetch(referralId)).incidentId, incidentId);
      transport.body = [fixture['activity']];
      expect(await repository.history(referralId), hasLength(1));
      expect(transport.requests.map((r) => r.endpoint.path), [
        '/api/referrals',
        '/api/referrals/$referralId',
        '/api/referrals/$referralId/activity',
      ]);
      expect(
        transport.requests.every(
          (r) =>
              r.method == 'GET' && r.body == null && r.endpoint.query.isEmpty,
        ),
        isTrue,
      );
      expect(repository.cachedActivity, hasLength(1));
      transport.body = [];
      expect(await repository.list(), isEmpty);
      expect(repository.cachedReferrals, isEmpty);
      expect(repository.cachedActivity, isEmpty);
    },
  );

  test(
    'all typed actions send backend action vocabulary and expected workflow version',
    () async {
      final commands = [
        repository.startReview,
        repository.requestInformation,
        repository.recordResponse,
      ];
      final actions = [
        'START_REVIEW',
        'REQUEST_INFORMATION',
        'RECORD_RESPONSE',
      ];
      final statuses = [
        'UNDER_REVIEW',
        'INFORMATION_REQUESTED',
        'RESPONSE_RECORDED',
      ];
      for (var i = 0; i < commands.length; i++) {
        transport.body = referral({
          'workflowVersion': i + 2,
          'status': statuses[i],
        });
        await commands[i](
          ChangeReferralRequest(
            referralId,
            expectedVersion: i + 1,
            idempotencyKey: key,
          ),
        );
        final sent = transport.requests.last;
        expect(sent.endpoint.path, '/api/referrals/$referralId/actions');
        expect(sent.body, {'action': actions[i], 'expectedVersion': i + 1});
        expect(sent.headers['Idempotency-Key'], key);
      }
    },
  );

  test(
    'unconfigured and nonlocal endpoints never request tokens or network',
    () async {
      final off = ReferralApiRepository.unconfigured();
      expect(off.source, ReferralSource.apiDisabled);
      await expectLater(
        off.list(),
        throwsA(failure(ReferralFailure.notConfigured)),
      );
      off.dispose();
      for (final url in [
        'https://api.example.invalid',
        'http://localhost:8080',
        'http://127.0.0.1:8080/api',
        'http://127.0.0.1:8080?x=y',
        'http://127.0.0.1:8080/#x',
        'http://user:pass@127.0.0.1',
      ]) {
        final blocked = ReferralApiRepository.localContract(
          endpoint: Uri.parse(url),
          transport: transport,
          sessions: sessions,
        );
        await expectLater(
          blocked.list(),
          throwsA(failure(ReferralFailure.notConfigured)),
        );
        blocked.dispose();
      }
      expect(transport.requests, isEmpty);
    },
  );

  test(
    'missing expired or malformed organizational session fails before HTTP',
    () async {
      for (final session in [
        null,
        ReferralSession(accessToken: 'opaque', expiresAt: DateTime(2020)),
        ReferralSession(
          accessToken: 'bad\nheader',
          expiresAt: DateTime.now().add(const Duration(minutes: 1)),
        ),
        ReferralSession(
          accessToken: '',
          expiresAt: DateTime.now().add(const Duration(minutes: 1)),
        ),
      ]) {
        sessions.session = session;
        await expectLater(
          repository.list(),
          throwsA(failure(ReferralFailure.identityRequired)),
        );
      }
      expect(transport.requests, isEmpty);
      expect(repository.cachedReferrals, isEmpty);
    },
  );

  test(
    '401 and 403 clear privileged cache and never expose backend body',
    () async {
      for (final entry in {
        401: ReferralFailure.unauthorized,
        403: ReferralFailure.forbidden,
      }.entries) {
        transport.status = 200;
        transport.body = referral();
        await repository.fetch(referralId);
        transport.status = entry.key;
        transport.body = {'error': 'internal confidential response'};
        await expectLater(
          repository.fetch(referralId),
          throwsA(failure(entry.value)),
        );
        expect(repository.cachedReferrals, isEmpty);
        expect(repository.failure, entry.value);
        expect(repository.loadState, ReferralLoadState.failed);
      }
    },
  );

  test(
    'conflict invalid transition and unavailable responses never mutate or retry',
    () async {
      await repository.fetch(referralId);
      for (final entry in {
        409: ReferralFailure.conflict,
        400: ReferralFailure.invalidRequest,
        503: ReferralFailure.unavailable,
        302: ReferralFailure.invalidResponse,
      }.entries) {
        transport.status = entry.key;
        final before = transport.requests.length;
        await expectLater(
          repository.startReview(
            const ChangeReferralRequest(
              referralId,
              expectedVersion: 1,
              idempotencyKey: key,
            ),
          ),
          throwsA(failure(entry.value)),
        );
        expect(transport.requests.length, before + 1);
        expect(repository.cachedReferral(referralId)!.workflowVersion, 1);
        expect(repository.loadState, ReferralLoadState.failed);
      }
    },
  );

  test(
    'network and timeout are inconclusive; caller retains same command for retry',
    () async {
      final command = CreateReferralRequest(incidentId, idempotencyKey: key);
      transport.handler = (_) async =>
          throw TimeoutException('private backend detail');
      await expectLater(
        repository.create(command),
        throwsA(failure(ReferralFailure.timeout)),
      );
      transport.handler = (_) async =>
          throw StateError('private network detail');
      await expectLater(
        repository.create(command),
        throwsA(failure(ReferralFailure.network)),
      );
      transport.handler = null;
      transport.body = referral();
      await repository.create(command);
      expect(
        transport.requests.map((r) => r.headers['Idempotency-Key']).toSet(),
        {key},
      );
      expect(repository.cachedReferrals, hasLength(1));
    },
  );

  test(
    'synthetic IDs invalid keys and stale returned versions fail without success',
    () async {
      await expectLater(
        repository.create(
          const CreateReferralRequest('DEMO-CASE-001', idempotencyKey: key),
        ),
        throwsA(failure(ReferralFailure.invalidRequest)),
      );
      await expectLater(
        repository.create(
          const CreateReferralRequest(incidentId, idempotencyKey: 'invalid'),
        ),
        throwsA(failure(ReferralFailure.invalidRequest)),
      );
      expect(transport.requests, isEmpty);
      await expectLater(
        repository.startReview(
          const ChangeReferralRequest(
            referralId,
            expectedVersion: 1,
            idempotencyKey: key,
          ),
        ),
        throwsA(failure(ReferralFailure.invalidResponse)),
      );
      expect(repository.cachedReferrals, isEmpty);
    },
  );

  test(
    'malformed responses mismatched resource identities and overlarge lists are rejected atomically',
    () async {
      for (final body in [
        null,
        {},
        [referral()],
        referral({'referralId': incidentId}),
      ]) {
        transport.body = body;
        await expectLater(
          repository.fetch(referralId),
          throwsA(failure(ReferralFailure.invalidResponse)),
        );
      }
      transport.body = List.filled(101, referral());
      await expectLater(
        repository.list(),
        throwsA(failure(ReferralFailure.invalidResponse)),
      );
      transport.body = [referral(), referral()];
      await expectLater(
        repository.list(),
        throwsA(failure(ReferralFailure.invalidResponse)),
      );
      expect(repository.cachedReferrals, isEmpty);
    },
  );

  test(
    'busy requests cannot race a forbidden response to repopulate the cache',
    () async {
      final pending = Completer<ReferralHttpResponse>();
      transport.handler = (_) => pending.future;
      final request = repository.list();
      await Future<void>.delayed(Duration.zero);
      await expectLater(
        repository.fetch(referralId),
        throwsA(failure(ReferralFailure.unavailable)),
      );
      pending.complete(const ReferralHttpResponse(403, 'internal response'));
      await expectLater(request, throwsA(failure(ReferralFailure.forbidden)));
      expect(repository.cachedReferrals, isEmpty);
    },
  );

  test('idempotency UUID generation is bounded unique and credential free', () {
    final keys = List.generate(100, (_) => newReferralIdempotencyKey());
    expect(keys.every(isReferralUuid), isTrue);
    expect(keys.toSet(), hasLength(100));
    expect(
      sessions.session.toString(),
      isNot(contains(sessions.session!.accessToken)),
    );
  });

  test(
    'sign-out invalidation discards pending results and never reports connected success',
    () async {
      final pending = Completer<ReferralHttpResponse>();
      transport.handler = (_) => pending.future;
      final request = repository.fetch(referralId);
      await Future<void>.delayed(Duration.zero);
      repository.invalidateSession();
      sessions.session = null;
      pending.complete(ReferralHttpResponse(200, jsonEncode(referral())));
      await expectLater(
        request,
        throwsA(failure(ReferralFailure.identityRequired)),
      );
      expect(repository.cachedReferrals, isEmpty);
      expect(repository.loadState, ReferralLoadState.failed);
    },
  );

  test(
    'HTTP transport preserves JSON disables redirects and bounds response',
    () async {
      final calls = <http.Request>[];
      final client = MockClient((r) async {
        calls.add(r);
        return http.Response(jsonEncode(referral()), 200);
      });
      final adapter = LocalReferralHttpTransport(client: client);
      final response = await adapter.send(
        ReferralHttpRequest(
          'POST',
          Uri.parse('http://127.0.0.1:18080/api/referrals'),
          {'Idempotency-Key': key},
          {'incidentId': incidentId},
        ),
      );
      expect(response.statusCode, 200);
      expect(calls.single.followRedirects, isFalse);
      expect(jsonDecode(calls.single.body), fixture['create']);
      final small = LocalReferralHttpTransport(
        client: client,
        maxResponseBytes: 5,
      );
      await expectLater(
        small.send(
          ReferralHttpRequest(
            'GET',
            Uri.parse('http://127.0.0.1:18080/api/referrals'),
            {},
            null,
          ),
        ),
        throwsA(failure(ReferralFailure.invalidResponse)),
      );
      client.close();
    },
  );

  test(
    'HTTP timeout and nonlocal transport never leak raw error details',
    () async {
      var calls = 0;
      final client = MockClient((r) async {
        calls++;
        await Future<void>.delayed(const Duration(milliseconds: 30));
        return http.Response('[]', 200);
      });
      final adapter = LocalReferralHttpTransport(
        client: client,
        timeout: const Duration(milliseconds: 5),
      );
      await expectLater(
        adapter.send(
          ReferralHttpRequest(
            'GET',
            Uri.parse('http://127.0.0.1:18080/api/referrals'),
            {},
            null,
          ),
        ),
        throwsA(failure(ReferralFailure.timeout)),
      );
      await expectLater(
        adapter.send(
          ReferralHttpRequest(
            'GET',
            Uri.parse('https://api.example.invalid/api/referrals'),
            {},
            null,
          ),
        ),
        throwsA(failure(ReferralFailure.notConfigured)),
      );
      expect(calls, 1);
      await Future<void>.delayed(const Duration(milliseconds: 40));
      client.close();
    },
  );

  test('demo is never an API identity source or network fallback', () async {
    final state = TeamDemoWorkspace();
    addTearDown(state.dispose);
    expect(state.referralRepository.source, ReferralSource.demo);
    expect(state.begin(), teamDemoEnabled);
    transport.status = 403;
    final before = state.referrals.referrals.length;
    await expectLater(
      repository.create(
        const CreateReferralRequest(incidentId, idempotencyKey: key),
      ),
      throwsA(failure(ReferralFailure.forbidden)),
    );
    expect(state.referrals.referrals.length, before);
    sessions.session = null;
    await expectLater(
      repository.list(),
      throwsA(failure(ReferralFailure.identityRequired)),
    );
  });

  if (teamDemoEnabled && cellDemoEnabled) {
    test(
      'demo repository interface preserves CP2 workflow and versions without backend status coercion',
      () async {
        final team = TeamDemoWorkspace();
        addTearDown(team.dispose);
        team.begin();
        final demo = team.referralRepository;
        final first = await demo.create(
          const CreateReferralRequest('DEMO-CASE-003', idempotencyKey: key),
        );
        expect(first.status, DemoReferralStatus.pending);
        expect(first.workflowVersion, 1);
        final reviewing = await demo.startReview(
          const ChangeReferralRequest(
            'DEMO-CASE-003',
            expectedVersion: 1,
            idempotencyKey: key,
          ),
        );
        expect(reviewing.status, DemoReferralStatus.reviewing);
        await expectLater(
          demo.requestInformation(
            const ChangeReferralRequest(
              'DEMO-CASE-003',
              expectedVersion: 1,
              idempotencyKey: key,
            ),
          ),
          throwsA(failure(ReferralFailure.conflict)),
        );
        final response = await demo.requestInformation(
          const ChangeReferralRequest(
            'DEMO-CASE-003',
            expectedVersion: 2,
            idempotencyKey: key,
          ),
        );
        expect(response.status, DemoReferralStatus.informationRequested);
        await expectLater(
          demo.recordResponse(
            const ChangeReferralRequest(
              'DEMO-CASE-003',
              expectedVersion: 3,
              idempotencyKey: key,
            ),
          ),
          throwsA(failure(ReferralFailure.unavailable)),
        );
        expect(await demo.history('DEMO-CASE-003'), hasLength(3));
        expect(
          (await demo.fetch('DEMO-CASE-003')).incident.severity,
          ThreatVerdict.unknown,
        );
      },
    );
  }
}
