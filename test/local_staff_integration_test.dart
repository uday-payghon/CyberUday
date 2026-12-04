import 'dart:convert';
import 'dart:io';
import 'package:cyberuday/dev/local_staff/local_staff_integration.dart';
import 'package:cyberuday/models/api_referral.dart';
import 'package:cyberuday/screens/portals/portal_routes.dart';
import 'package:cyberuday/screens/portals/restricted_portal.dart';
import 'package:cyberuday/services/referrals/referral_api_repository.dart';
import 'package:cyberuday/services/referrals/referral_api_transport.dart';
import 'package:cyberuday/services/referrals/referral_repository.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const id = '11111111-1111-4111-8111-111111111111';
void main() {
  bool allowed({
    bool debug = true,
    bool flag = true,
    String origin = 'http://127.0.0.1:8883',
    String endpoint = 'http://127.0.0.1:8884/',
    String project = 'demo-cyberuday-r7c',
    int port = 9099,
  }) => localStaffConfigurationAllowed(
    debug: debug,
    enabled: flag,
    origin: Uri.parse(origin),
    api: Uri.parse(endpoint),
    authPort: port,
    project: project,
  );
  test(
    'only explicit debug loopback configuration can initialize local auth',
    () {
      expect(allowed(), isTrue);
      expect(allowed(origin: 'http://localhost:8883'), isTrue);
      expect(allowed(origin: 'https://localhost.evil.test'), isFalse);
      expect(allowed(debug: false), isFalse);
      expect(allowed(flag: false), isFalse);
      expect(allowed(origin: 'https://cyberuday.in'), isFalse);
      expect(allowed(endpoint: 'https://example.test'), isFalse);
      expect(allowed(endpoint: 'http://localhost:8080'), isFalse);
      expect(allowed(project: 'cyber-uday-20'), isFalse);
      expect(allowed(port: 0), isFalse);
      expect(allowed(endpoint: 'http://127.0.0.1:8080/?role=staff'), isFalse);
    },
  );
  test(
    'capabilities are typed server references and separate portal scopes',
    () {
      final access = ApiReferralAccess.fromJson({
        'actorUid': 'test-uid',
        'teamIncidents': [id],
        'reviewerIncidents': [],
      });
      expect(
        LocalStaffIntegration.instance.permits(access, RestrictedPortal.team),
        isTrue,
      );
      expect(
        LocalStaffIntegration.instance.permits(
          access,
          RestrictedPortal.cyberCell,
        ),
        isFalse,
      );
      expect(
        () => ApiReferralAccess.fromJson({
          'actorUid': 'test-uid',
          'teamIncidents': [id, id],
          'reviewerIncidents': [],
        }),
        throwsA(isA<ReferralException>()),
      );
    },
  );
  test('direct local protected routes recover to login without session', () {
    for (final entry in {
      '/team/local': PortalRoutes.teamLogin,
      '/cyber-cell/local': PortalRoutes.cellLogin,
    }.entries) {
      expect(
        PortalRoutes.initialRoutes(
          entry.key,
          const SizedBox(),
        ).single.settings.name,
        entry.value,
      );
    }
    expect(LocalStaffIntegration.instance.portal, isNull);
    expect(LocalStaffIntegration.instance.available, isFalse);
    expect(LocalStaffIntegration.instance.passkeysAvailable, isFalse);
  });
  test('passkey login cannot initialize an ungated Firebase session', () async {
    await expectLater(
      LocalStaffIntegration.instance.signInWithPasskey(RestrictedPortal.team),
      throwsA(isA<LocalStaffAccessDenied>()),
    );
    expect(LocalStaffIntegration.instance.portal, isNull);
  });
  test(
    'access adapter only sends identity bearer and rejects denied metadata',
    () async {
      final transport = _Transport();
      final repository = ReferralApiRepository.localContract(
        endpoint: Uri.parse('http://127.0.0.1:8080'),
        transport: transport,
        sessions: _Session(),
      );
      addTearDown(repository.dispose);
      expect((await repository.access()).actorUid, 'test-uid');
      expect(transport.request!.endpoint.path, '/api/referrals/session');
      expect(transport.request!.body, isNull);
      expect(transport.request!.headers.keys, isNot(contains('X-Role')));
      transport.status = 403;
      await expectLater(
        repository.access(),
        throwsA(
          isA<ReferralException>().having(
            (e) => e.failure,
            'failure',
            ReferralFailure.forbidden,
          ),
        ),
      );
      expect(repository.cachedReferrals, isEmpty);
    },
  );
  test(
    'App Check restored inside existing startup after Firebase initialization',
    () {
      final source = File('lib/main.dart').readAsStringSync();
      expect(
        source.indexOf('await AppCheckService.instance.initialize();'),
        greaterThan(source.indexOf('await Firebase.initializeApp(')),
      );
      expect(
        source,
        contains(
          'runApp(CyberUApp(startupInitialization: startupInitialization))',
        ),
      );
      expect(source, contains('PortalRoutes.initialRoutes'));
    },
  );
}

class _Session implements ReferralSessionProvider {
  @override
  Future<ReferralSession?> currentSession() async => ReferralSession(
    accessToken: 'test-only-opaque-session',
    expiresAt: DateTime.now().add(const Duration(minutes: 1)),
  );
}

class _Transport implements ReferralApiTransport {
  int status = 200;
  ReferralHttpRequest? request;
  @override
  Future<ReferralHttpResponse> send(ReferralHttpRequest value) async {
    request = value;
    return ReferralHttpResponse(
      status,
      jsonEncode({
        'actorUid': 'test-uid',
        'teamIncidents': [id],
        'reviewerIncidents': [],
      }),
    );
  }
}
