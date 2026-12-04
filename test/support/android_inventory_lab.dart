import 'package:cyberuday/core/cyber_design_system.dart';
import 'package:cyberuday/l10n/app_localizations.dart';
import 'package:cyberuday/screens/home_screen.dart';
import 'package:cyberuday/screens/login_screen.dart';
import 'package:cyberuday/services/auth_service.dart';
import 'package:cyberuday/services/citizen_firebase_boundary.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const enabled =
      kDebugMode && bool.fromEnvironment('CYBER_UDAY_INVENTORY_LAB');
  const port = int.fromEnvironment('CYBER_UDAY_INVENTORY_LAB_AUTH_PORT');
  if (!enabled ||
      kIsWeb ||
      defaultTargetPlatform != TargetPlatform.android ||
      !CitizenFirebaseBoundary.cloudDisabled ||
      port < 1 ||
      port > 65535) {
    runApp(
      const MaterialApp(home: Scaffold(body: Text('Inventory lab disabled'))),
    );
    return;
  }
  final app = await Firebase.initializeApp(
    name: 'inventory-lab',
    options: const FirebaseOptions(
      apiKey: 'fake-api-key',
      appId: '1:123:android:123456abcdef',
      messagingSenderId: '123',
      projectId: 'demo-cyberuday-inventory',
    ),
  );
  final auth = FirebaseAuth.instanceFor(app: app);
  await auth.useAuthEmulator('127.0.0.1', port, automaticHostMapping: false);
  runApp(_InventoryLab(auth));
}

class _InventoryLab extends StatelessWidget {
  const _InventoryLab(this.auth);
  final FirebaseAuth auth;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Cyber Uday Android Lab',
    theme: CyberTheme.lightTheme,
    darkTheme: CyberTheme.darkTheme,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: StreamBuilder<User?>(
      stream: auth.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.data != null) {
          return HomeScreen(
            currentUser: () => auth.currentUser,
            latestNewsFuture: Future.value(const []),
            signOut: auth.signOut,
          );
        }
        return LoginScreen(
          signIn: (email, password) async {
            await auth.signInWithEmailAndPassword(
              email: email,
              password: password,
            );
          },
          googleSignIn: () async =>
              throw const AuthFailure('Use a synthetic lab email account'),
          sendPasswordReset: (email) =>
              auth.sendPasswordResetEmail(email: email),
        );
      },
    ),
  );
}
