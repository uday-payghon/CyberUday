// Opt-in real sockets only. The local runner supplies server-owned fixtures;
// neither this test nor the application defines privileged credentials/roles.
import 'dart:convert';
import 'dart:io';

import 'package:cyberuday/dev/portal_demo/cell_demo_screen.dart'
    show cellDemoSession;
import 'package:cyberuday/dev/team_portal/team_demo_workspace.dart';
import 'package:cyberuday/models/api_referral.dart';
import 'package:cyberuday/models/cyber_incident.dart';
import 'package:cyberuday/models/threat_analysis.dart';
import 'package:cyberuday/services/referrals/referral_api_repository.dart';
import 'package:cyberuday/services/referrals/referral_api_transport.dart';
import 'package:cyberuday/services/referrals/referral_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

class _FixtureSession implements ReferralSessionProvider {
  _FixtureSession(this.bearer);
  final String bearer;
  @override
  Future<ReferralSession?> currentSession() async => ReferralSession(
    accessToken: bearer,
    expiresAt: DateTime.now().add(const Duration(minutes: 5)),
  );
}

class _LocalHarness {
  _LocalHarness(this.config) {
    origin = Uri.parse(config['origin'] as String);
    if (!isLocalReferralEndpoint(origin) ||
        origin.path != '/' ||
        origin.port < 1 ||
        config['kind'] != 'R3_DISPOSABLE_LOCAL_ONLY') {
      throw StateError('An explicit loopback test runner is required.');
    }
  }
  final Map<String, dynamic> config;
  late final Uri origin;
  final clients = <http.Client>[];
  final repositories = <ReferralApiRepository>[];
  String get incident => config['incident'] as String;
  String get concurrentIncident => config['concurrentIncident'] as String;
  String get missingGrantIncident => config['missingGrantIncident'] as String;
  String get conflictIncident => config['conflictIncident'] as String;

  String fixture(String name) =>
      (config['fixtures'] as Map<String, dynamic>)[name] as String;

  ReferralApiRepository repository(String fixtureName) {
    final client = http.Client();
    clients.add(client);
    final repository = ReferralApiRepository.localContract(
      endpoint: origin,
      transport: LocalReferralHttpTransport(client: client),
      sessions: _FixtureSession(fixture(fixtureName)),
    );
    repositories.add(repository);
    expect(repository.source, ReferralSource.localApi);
    return repository;
  }

  Future<int> direct(
    String method,
    String suffix, {
    String? bearer,
    Map<String, Object>? body,
    bool forgeScope = false,
  }) async {
    final client = http.Client();
    clients.add(client);
    final request = http.Request(
      method,
      origin.replace(path: '/api/referrals$suffix'),
    )..followRedirects = false;
    request.headers.addAll({
      if (bearer != null) 'Authorization': 'Bearer $bearer',
      if (body != null) 'Content-Type': 'application/json',
      if (body != null) 'Idempotency-Key': newReferralIdempotencyKey(),
      if (forgeScope) ...{
        'X-Role': 'STAFF',
        'X-Owner-Uid': 'forged-owner',
        'X-Organization': config['teamOrganization'] as String,
      },
    });
    if (body != null) request.body = jsonEncode(body);
    final response = await client
        .send(request)
        .timeout(const Duration(seconds: 10));
    await response.stream.drain<void>();
    return response.statusCode;
  }

  void close() {
    for (final repository in repositories) {
      repository.dispose();
    }
    for (final client in clients) {
      client.close();
    }
  }
}

Matcher failure(ReferralFailure failure) => isA<ReferralException>().having(
  (error) => error.failure,
  'safe failure category',
  failure,
);

ChangeReferralRequest change(ApiReferral record) => ChangeReferralRequest(
  record.referralId,
  expectedVersion: record.workflowVersion,
  idempotencyKey: newReferralIdempotencyKey(),
);

Future<void> _workflow(_LocalHarness h, File state) async {
  final demoTeamWasActive = TeamDemoWorkspace.instance.active;
  final demoCellWasActive = cellDemoSession.active;
  final team = h.repository('team');
  final reviewer = h.repository('reviewer');
  final citizen = h.repository('citizen');
  final wrongOrganization = h.repository('wrongOrganization');

  expect(await h.direct('GET', ''), 401);
  expect(
    await h.direct('GET', '', bearer: 'invalid-${newReferralIdempotencyKey()}'),
    401,
  );
  expect(
    await h.direct('GET', '', bearer: 'demo-${newReferralIdempotencyKey()}'),
    401,
  );
  await expectLater(
    citizen.list(),
    throwsA(failure(ReferralFailure.forbidden)),
  );

  final command = CreateReferralRequest(
    h.incident,
    idempotencyKey: newReferralIdempotencyKey(),
  );
  var record = await team.create(command);
  expect(record.status, ApiReferralStatus.submitted);
  expect(record.workflowVersion, 1);
  expect(record.analysisStatus, IncidentAnalysisStatus.partial);
  expect(record.severity, ThreatVerdict.unknown);
  expect(record.priority, ReferralPriority.urgent);
  expect(record.evidenceReferences, [h.config['evidence']]);
  expect(record.receivingOrganization, h.config['receivingOrganization']);
  expect((await team.create(command)).referralId, record.referralId);
  expect(await team.history(record.referralId), hasLength(1));
  expect((await reviewer.list()).single.referralId, record.referralId);

  for (final actor in [citizen, wrongOrganization]) {
    await expectLater(
      actor.fetch(record.referralId),
      throwsA(failure(ReferralFailure.forbidden)),
    );
    await expectLater(
      actor.startReview(change(record)),
      throwsA(failure(ReferralFailure.forbidden)),
    );
  }
  expect(
    await h.direct(
      'POST',
      '',
      bearer: h.fixture('citizen'),
      forgeScope: true,
      body: {
        'incidentId': h.incident,
        'role': 'STAFF',
        'ownerUid': 'forged-owner',
        'receivingOrganization': h.config['teamOrganization'] as String,
      },
    ),
    403,
  );
  await expectLater(
    team.create(
      CreateReferralRequest(
        h.missingGrantIncident,
        idempotencyKey: newReferralIdempotencyKey(),
      ),
    ),
    throwsA(failure(ReferralFailure.forbidden)),
  );
  await expectLater(
    team.startReview(change(record)),
    throwsA(failure(ReferralFailure.forbidden)),
  );
  await expectLater(
    reviewer.recordResponse(change(record)),
    throwsA(failure(ReferralFailure.forbidden)),
  );
  await expectLater(
    reviewer.requestInformation(change(record)),
    throwsA(failure(ReferralFailure.conflict)),
  );
  await expectLater(
    reviewer.startReview(
      ChangeReferralRequest(
        record.referralId,
        expectedVersion: 999,
        idempotencyKey: newReferralIdempotencyKey(),
      ),
    ),
    throwsA(failure(ReferralFailure.conflict)),
  );
  expect((await team.fetch(record.referralId)).workflowVersion, 1);
  expect(await team.history(record.referralId), hasLength(1));

  // Separate repository instances use independent actual sockets. The server,
  // not this client's single-request cache guard, resolves the race.
  Future<bool> raceReview(ReferralApiRepository actor) async {
    try {
      await actor.startReview(change(record));
      return true;
    } on ReferralException catch (error) {
      expect(error.failure, ReferralFailure.conflict);
      return false;
    }
  }

  final race = await Future.wait([
    raceReview(reviewer),
    raceReview(h.repository('reviewer')),
  ]);
  expect(race.where((success) => success), hasLength(1));
  record = await reviewer.fetch(record.referralId);
  expect(record.status, ApiReferralStatus.underReview);
  record = await reviewer.requestInformation(change(record));
  expect(record.status, ApiReferralStatus.informationRequested);
  record = await team.recordResponse(change(record));
  expect(record.status, ApiReferralStatus.responseRecorded);
  expect(record.workflowVersion, 4);
  final history = await reviewer.history(record.referralId);
  expect(history, hasLength(4));
  expect(history.map((event) => event.workflowVersion).toSet(), {1, 2, 3, 4});
  expect(
    history.map((event) => event.action).toSet(),
    ApiReferralAction.values.toSet(),
  );

  final concurrentCommand = CreateReferralRequest(
    h.concurrentIncident,
    idempotencyKey: newReferralIdempotencyKey(),
  );
  final duplicates = await Future.wait([
    team.create(concurrentCommand),
    h.repository('team').create(concurrentCommand),
  ]);
  expect(duplicates[0].referralId, duplicates[1].referralId);
  expect(await team.history(duplicates[0].referralId), hasLength(1));
  await expectLater(
    team.create(
      CreateReferralRequest(
        h.concurrentIncident,
        idempotencyKey: newReferralIdempotencyKey(),
      ),
    ),
    throwsA(failure(ReferralFailure.conflict)),
  );
  await expectLater(
    team.create(
      CreateReferralRequest(
        h.conflictIncident,
        idempotencyKey: command.idempotencyKey,
      ),
    ),
    throwsA(failure(ReferralFailure.conflict)),
  );
  await expectLater(
    reviewer.fetch(duplicates[0].referralId),
    throwsA(failure(ReferralFailure.forbidden)),
  );
  expect(await team.list(), hasLength(2));
  expect(await reviewer.list(), hasLength(1));
  expect(TeamDemoWorkspace.instance.active, demoTeamWasActive);
  expect(cellDemoSession.active, demoCellWasActive);
  await state.writeAsString(
    jsonEncode({
      'referralId': record.referralId,
      'concurrentReferralId': duplicates[0].referralId,
      'workflowVersion': record.workflowVersion,
    }),
  );
}

Future<void> _afterRestart(_LocalHarness h, File state) async {
  final saved = jsonDecode(await state.readAsString()) as Map<String, dynamic>;
  final team = h.repository('team');
  final reviewer = h.repository('reviewer');
  final id = saved['referralId'] as String;
  final record = await team.fetch(id);
  expect(record.status, ApiReferralStatus.responseRecorded);
  expect(record.workflowVersion, saved['workflowVersion']);
  expect(record.analysisStatus, IncidentAnalysisStatus.partial);
  expect(record.severity, ThreatVerdict.unknown);
  expect(await reviewer.history(id), hasLength(4));
  expect(await team.list(), hasLength(2));
  expect(await reviewer.list(), hasLength(1));
  await expectLater(
    h.repository('wrongOrganization').fetch(id),
    throwsA(failure(ReferralFailure.forbidden)),
  );
  await expectLater(
    h.repository('citizen').fetch(id),
    throwsA(failure(ReferralFailure.forbidden)),
  );
}

void main() {
  const enabled = bool.fromEnvironment('CYBER_UDAY_R3_HTTP');
  final configPath = Platform.environment['CYBER_UDAY_R3_CONFIG'];
  if (!kDebugMode || !enabled || configPath == null) {
    test(
      'real referral HTTP integration requires the explicit local runner',
      () {},
      skip: 'No local integration configuration; no network attempted.',
    );
    return;
  }
  final phase = Platform.environment['CYBER_UDAY_R3_PHASE'];
  test('real Flutter repository -> HTTP -> PostgreSQL ($phase)', () async {
    expect(phase, anyOf('workflow', 'restart'));
    final file = File(configPath);
    expect(
      (await file.stat()).mode & 0x3f,
      0,
      reason: 'Runtime fixture configuration must be owner-private.',
    );
    final config =
        jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    final h = _LocalHarness(config);
    addTearDown(h.close);
    final state = File('${file.parent.path}/verified-state.json');
    if (phase == 'workflow') {
      await _workflow(h, state);
    } else {
      await _afterRestart(h, state);
    }
  }, timeout: const Timeout(Duration(minutes: 2)));
}
