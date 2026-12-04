import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../models/api_referral.dart';
import '../../screens/portals/restricted_portal.dart';
import '../../services/referrals/referral_api_repository.dart';
import '../../services/referrals/referral_api_transport.dart';
import 'passkey_browser.dart';

bool localStaffConfigurationAllowed({
  required bool debug,
  required bool enabled,
  required Uri origin,
  required Uri api,
  required int authPort,
  required String project,
}) =>
    debug &&
    enabled &&
    origin.scheme == 'http' &&
    (origin.host == '127.0.0.1' || origin.host == 'localhost') &&
    origin.userInfo.isEmpty &&
    api.scheme == 'http' &&
    api.host == '127.0.0.1' &&
    api.hasPort &&
    api.port > 0 &&
    api.userInfo.isEmpty &&
    api.query.isEmpty &&
    api.fragment.isEmpty &&
    (api.path.isEmpty || api.path == '/') &&
    authPort > 0 &&
    authPort <= 65535 &&
    project == 'demo-cyberuday-r7c';

class LocalStaffAccessDenied implements Exception {
  const LocalStaffAccessDenied();
  @override
  String toString() =>
      'Local access denied. Active membership and a case grant are required for this portal.';
}

class _EmulatorSession implements ReferralSessionProvider {
  _EmulatorSession(this.auth);
  final FirebaseAuth auth;
  @override
  Future<ReferralSession?> currentSession() async {
    final token = await auth.currentUser?.getIdToken(true);
    return token == null
        ? null
        : ReferralSession(
            accessToken: token,
            expiresAt: DateTime.now().add(const Duration(minutes: 5)),
          );
  }
}

/// Isolated named Auth app, not a citizen session or the synthetic demo store.
/// The server rechecks identity/membership/grant for every protected operation.
class LocalStaffIntegration extends ChangeNotifier {
  LocalStaffIntegration._();
  static final instance = LocalStaffIntegration._();
  FirebaseAuth? _auth;
  ReferralApiRepository? _repository;
  RestrictedPortal? _portal;
  ApiReferralAccess? _access;
  int _epoch = 0;
  Uri? _api;
  bool _passkeys = false;
  bool get passkeysAvailable => available && _passkeys;
  bool get available => kDebugMode && _auth != null && _repository != null;
  RestrictedPortal? get portal => available ? _portal : null;
  ApiReferralAccess? get access => _access;
  ReferralApiRepository get repository => _repository!;
  String get account => _auth?.currentUser?.email ?? '';
  static String routeFor(RestrictedPortal portal) =>
      portal == RestrictedPortal.team ? '/team/local' : '/cyber-cell/local';

  Future<bool> initialize() async {
    const flag = bool.fromEnvironment('CYBER_UDAY_LOCAL_STAFF');
    const apiText = String.fromEnvironment('CYBER_UDAY_LOCAL_STAFF_API');
    const port = int.fromEnvironment('CYBER_UDAY_LOCAL_STAFF_AUTH_PORT');
    const project = String.fromEnvironment('CYBER_UDAY_LOCAL_STAFF_PROJECT');
    final api = Uri.tryParse(apiText);
    if (!kIsWeb ||
        api == null ||
        !localStaffConfigurationAllowed(
          debug: kDebugMode,
          enabled: flag,
          origin: Uri.base,
          api: api,
          authPort: port,
          project: project,
        )) {
      return false;
    }
    final app = await Firebase.initializeApp(
      name: 'r7c-local-${DateTime.now().microsecondsSinceEpoch}',
      options: const FirebaseOptions(
        apiKey: 'emulator-only-not-a-production-key',
        appId: '1:123:web:local',
        messagingSenderId: '123',
        projectId: project,
      ),
    );
    final auth = FirebaseAuth.instanceFor(app: app);
    await auth.useAuthEmulator('127.0.0.1', port);
    await auth.setPersistence(Persistence.NONE);
    _auth = auth;
    _api = api;
    _repository = ReferralApiRepository.localContract(
      endpoint: api,
      transport: LocalReferralHttpTransport(client: http.Client()),
      sessions: _EmulatorSession(auth),
    );
    const passkeyFlag = bool.fromEnvironment('CYBER_UDAY_LOCAL_PASSKEYS');
    if (passkeyFlag && Uri.base.host == 'localhost') {
      try {
        final response = await http
            .get(api.resolve('/api/local-passkeys/capabilities'))
            .timeout(const Duration(seconds: 5));
        final body = jsonDecode(response.body);
        _passkeys =
            response.statusCode == 200 &&
            body['localOnly'] == true &&
            body['rpId'] == 'localhost' &&
            body['origin'] == Uri.base.origin &&
            await platformPasskeyAvailable();
      } catch (_) {
        _passkeys = false;
      }
    }
    return true;
  }

  bool permits(ApiReferralAccess access, RestrictedPortal requested) =>
      requested == RestrictedPortal.team
      ? access.teamIncidents.isNotEmpty
      : access.reviewerIncidents.isNotEmpty;

  Future<void> signIn(
    RestrictedPortal requested,
    String email,
    String password,
  ) async {
    if (!available) throw const LocalStaffAccessDenied();
    await signOut();
    final epoch = _epoch;
    try {
      await _auth!.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final access = await repository.access();
      if (epoch != _epoch ||
          access.actorUid != _auth!.currentUser?.uid ||
          !permits(access, requested)) {
        throw const LocalStaffAccessDenied();
      }
      _access = access;
      _portal = requested;
      notifyListeners();
    } catch (_) {
      await signOut();
      rethrow;
    }
  }

  Future<void> revalidate(RestrictedPortal requested) async {
    if (!available || portal != requested) throw const LocalStaffAccessDenied();
    final epoch = _epoch;
    final access = await repository.access();
    if (epoch != _epoch ||
        access.actorUid != _auth?.currentUser?.uid ||
        !permits(access, requested)) {
      throw const LocalStaffAccessDenied();
    }
    _access = access;
  }

  Future<Map<String, dynamic>> _passkeyRequest(
    String path,
    RestrictedPortal portal, {
    bool authenticated = false,
    Map<String, dynamic> extra = const {},
  }) async {
    if (!passkeysAvailable) throw const LocalStaffAccessDenied();
    final token = authenticated
        ? await _auth?.currentUser?.getIdToken(true)
        : null;
    if (authenticated && token == null) throw const LocalStaffAccessDenied();
    final response = await http
        .post(
          _api!.resolve('/api/local-passkeys/$path'),
          headers: {
            'Content-Type': 'application/json',
            if (token != null) 'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'portal': portal == RestrictedPortal.team ? 'TEAM' : 'CELL',
            ...extra,
          }),
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) throw const LocalStaffAccessDenied();
    return Map<String, dynamic>.from(jsonDecode(response.body) as Map);
  }

  Future<void> enrollPasskey() async {
    final requested = portal;
    if (requested == null) throw const LocalStaffAccessDenied();
    await revalidate(requested);
    final options = await _passkeyRequest(
      'registration/options',
      requested,
      authenticated: true,
    );
    final response = await performPasskey(
      Map<String, dynamic>.from(options['options'] as Map),
      registration: true,
    );
    await _passkeyRequest(
      'registration/finish',
      requested,
      authenticated: true,
      extra: {
        'requestId': options['requestId'],
        'response': jsonEncode(response),
      },
    );
  }

  Future<void> revokePasskeys() async {
    final requested = portal;
    if (requested == null) throw const LocalStaffAccessDenied();
    await _passkeyRequest('credentials/revoke', requested, authenticated: true);
  }

  Future<void> signInWithPasskey(RestrictedPortal requested) async {
    if (!passkeysAvailable) throw const LocalStaffAccessDenied();
    await signOut();
    final epoch = _epoch;
    try {
      final options = await _passkeyRequest(
        'authentication/options',
        requested,
      );
      final response = await performPasskey(
        Map<String, dynamic>.from(options['options'] as Map),
        registration: false,
      );
      final result = await _passkeyRequest(
        'authentication/finish',
        requested,
        extra: {
          'requestId': options['requestId'],
          'response': jsonEncode(response),
        },
      );
      if (epoch != _epoch) throw const LocalStaffAccessDenied();
      await _auth!.signInWithCustomToken(result['customToken'] as String);
      final access = await repository.access();
      if (epoch != _epoch ||
          access.actorUid != _auth!.currentUser?.uid ||
          !permits(access, requested)) {
        throw const LocalStaffAccessDenied();
      }
      _access = access;
      _portal = requested;
      notifyListeners();
    } catch (_) {
      await signOut();
      rethrow;
    }
  }

  Future<void> signOut() async {
    _epoch++;
    _portal = null;
    _access = null;
    _repository?.invalidateSession();
    notifyListeners();
    await _auth?.signOut();
  }
}
