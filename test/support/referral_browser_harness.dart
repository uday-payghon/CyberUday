// Explicit debug-only local integration entrypoint, never registered in main.dart.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:cyberuday/core/cyber_design_system.dart';
import 'package:cyberuday/models/api_referral.dart';
import 'package:cyberuday/services/referrals/referral_api_repository.dart';
import 'package:cyberuday/services/referrals/referral_api_transport.dart';
import 'package:cyberuday/services/referrals/referral_repository.dart';

const enabled = kDebugMode && bool.fromEnvironment('CYBER_UDAY_R5_BROWSER');
const endpoint = String.fromEnvironment('CYBER_UDAY_R5_API');
const emulatorPort = int.fromEnvironment('CYBER_UDAY_R5_AUTH_PORT');
const project = String.fromEnvironment('CYBER_UDAY_R5_PROJECT');
const incident = String.fromEnvironment('CYBER_UDAY_R5_INCIDENT');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!enabled ||
      !isLocalReferralEndpoint(Uri.parse(endpoint)) ||
      !project.startsWith('demo-') ||
      emulatorPort < 1 ||
      emulatorPort > 65535) {
    runApp(
      const MaterialApp(home: Scaffold(body: Text('Integration unavailable'))),
    );
    return;
  }
  final app = await Firebase.initializeApp(
    // Fresh isolated app avoids the installed web plugin's localhost-only
    // emulator-origin restoration shortcut when testing on literal loopback.
    name: 'r5-local-${DateTime.now().microsecondsSinceEpoch}',
    options: const FirebaseOptions(
      apiKey: 'emulator-only-not-a-production-key',
      appId: '1:123:web:local',
      messagingSenderId: '123',
      projectId: project,
    ),
  );
  final auth = FirebaseAuth.instanceFor(app: app);
  await auth.useAuthEmulator('127.0.0.1', emulatorPort);
  await auth.setPersistence(Persistence.NONE);
  runApp(
    MaterialApp(
      theme: CyberTheme.lightTheme,
      home: _Workspace(auth: auth),
    ),
  );
}

class _Session implements ReferralSessionProvider {
  _Session(this.auth);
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

class _Workspace extends StatefulWidget {
  const _Workspace({required this.auth});
  final FirebaseAuth auth;
  @override
  State<_Workspace> createState() => _WorkspaceState();
}

class _WorkspaceState extends State<_Workspace> {
  final email = TextEditingController(), password = TextEditingController();
  final client = http.Client();
  late final repository = ReferralApiRepository.localContract(
    endpoint: Uri.parse(endpoint),
    transport: LocalReferralHttpTransport(client: client),
    sessions: _Session(widget.auth),
  );
  ApiReferral? selected;
  String message = 'LOCAL ONLY - synthetic integration';
  List<ApiReferralActivity> history = [];
  bool busy = false;
  Future<void> perform(Future<void> Function() work) async {
    setState(() {
      busy = true;
      message = 'Working';
    });
    try {
      await work();
      if (mounted) {
        setState(() => message = 'Operation confirmed by local server');
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          if (error is ReferralException &&
              {
                ReferralFailure.forbidden,
                ReferralFailure.unauthorized,
                ReferralFailure.identityRequired,
              }.contains(error.failure)) {
            selected = null;
            history = [];
          }
          message = error is ReferralException
              ? 'Request rejected: ${error.failure.name}'
              : error is FirebaseAuthException
              ? 'Authentication unavailable: ${error.code}'
              : 'Authentication unavailable';
        });
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> load() async {
    final records = await repository.list();
    selected = records.isEmpty ? null : records.first;
    history = selected == null
        ? []
        : await repository.history(selected!.referralId);
  }

  Future<void> action(
    Future<ApiReferral> Function(ChangeReferralRequest) operation,
  ) async {
    final record = selected;
    if (record == null) return;
    selected = await operation(
      ChangeReferralRequest(
        record.referralId,
        expectedVersion: record.workflowVersion,
        idempotencyKey: newReferralIdempotencyKey(),
      ),
    );
    history = await repository.history(record.referralId);
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    repository.dispose();
    client.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Cyber Uday local integration')),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: SizedBox(
          width: 650,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('LOCAL TEST - no real staff or government access'),
              TextField(
                controller: email,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(labelText: 'Synthetic email'),
              ),
              TextField(
                controller: password,
                onChanged: (_) => setState(() {}),
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Synthetic password',
                ),
              ),
              FilledButton(
                onPressed: busy
                    ? null
                    : () => perform(() async {
                        repository.invalidateSession();
                        selected = null;
                        history = [];
                        await widget.auth.signInWithEmailAndPassword(
                          email: email.text,
                          password: password.text,
                        );
                        password.clear();
                      }),
                child: const Text('Sign in locally'),
              ),
              Text(
                widget.auth.currentUser == null
                    ? 'Signed out'
                    : 'Emulator identity authenticated',
              ),
              OutlinedButton(
                onPressed: busy
                    ? null
                    : () => perform(() async {
                        await widget.auth.signOut();
                        repository.invalidateSession();
                        selected = null;
                        history = [];
                      }),
                child: const Text('Sign out locally'),
              ),
              FilledButton(
                onPressed: busy
                    ? null
                    : () => perform(() async {
                        selected = await repository.create(
                          CreateReferralRequest(
                            incident,
                            idempotencyKey: newReferralIdempotencyKey(),
                          ),
                        );
                        history = await repository.history(
                          selected!.referralId,
                        );
                      }),
                child: const Text('Create synthetic referral'),
              ),
              OutlinedButton(
                onPressed: busy ? null : () => perform(load),
                child: const Text('Reload server records'),
              ),
              for (final entry
                  in <
                        String,
                        Future<ApiReferral> Function(ChangeReferralRequest)
                      >{
                        'Start review': repository.startReview,
                        'Request information': repository.requestInformation,
                        'Record response': repository.recordResponse,
                      }
                      .entries)
                OutlinedButton(
                  onPressed: busy || selected == null
                      ? null
                      : () => perform(() => action(entry.value)),
                  child: Text(entry.key),
                ),
              OutlinedButton(
                onPressed: busy || selected == null
                    ? null
                    : () => perform(() async {
                        await repository.startReview(
                          ChangeReferralRequest(
                            selected!.referralId,
                            expectedVersion: 999,
                            idempotencyKey: newReferralIdempotencyKey(),
                          ),
                        );
                      }),
                child: const Text('Check stale version'),
              ),
              Text('Entered local identity: ${email.text}'),
              Text('Entered password length: ${password.text.length}'),
              Text(message),
              if (selected != null) ...[
                Text('Server status: ${selected!.status.name}'),
                Text('Server version: ${selected!.workflowVersion}'),
                Text(
                  'Server analysis: ${selected!.analysisStatus.name} / ${selected!.severity.name}',
                ),
              ],
              Text('Server history count: ${history.length}'),
            ],
          ),
        ),
      ),
    ),
  );
}
