// Explicit loopback Auth emulator harness. Never imported by main.dart.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cyberuday/core/cyber_design_system.dart';
import 'package:cyberuday/l10n/app_localizations.dart';
import 'package:cyberuday/screens/home_screen.dart';
import 'package:cyberuday/screens/login_screen.dart';
import 'package:cyberuday/services/auth_service.dart';
import 'package:cyberuday/services/citizen_firebase_boundary.dart';
import 'package:cyberuday/services/citizen_phone_auth.dart';
import 'package:cyberuday/services/citizen_preferences.dart';
import 'package:cyberuday/services/localization_service.dart';
import 'package:cyberuday/services/language_preference_service.dart';

import 'citizen_phone_emulator_checks.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const enabled = kDebugMode && bool.fromEnvironment('CYBER_UDAY_P2_AUTH_TEST');
  const port = int.fromEnvironment('CYBER_UDAY_P2_AUTH_PORT');
  if (!enabled ||
      !CitizenFirebaseBoundary.cloudDisabled ||
      port < 1 ||
      port > 65535 ||
      Uri.base.host !=
          (FirebaseCitizenPhoneAuth.localEnabled ? 'localhost' : '127.0.0.1')) {
    runApp(
      const MaterialApp(
        home: Scaffold(body: Text('Local authentication test unavailable')),
      ),
    );
    return;
  }
  final app = await Firebase.initializeApp(
    name: FirebaseCitizenPhoneAuth.localEnabled
        ? 'p2-phone-local-$port'
        : 'p2-local-${DateTime.now().microsecondsSinceEpoch}',
    options: const FirebaseOptions(
      apiKey: 'emulator-only-not-a-production-key',
      appId: '1:123:web:local',
      messagingSenderId: '123',
      projectId: 'demo-cyberuday-p2',
    ),
  );
  final auth = FirebaseAuth.instanceFor(app: app);
  await auth.useAuthEmulator('127.0.0.1', port);
  final phone = FirebaseCitizenPhoneAuth.forLocalEmulator(auth);
  // The web SDK reconnects to an emulator on reload for localhost. Use
  // tab-scoped persistence so a different tab cannot reuse emulator sessions.
  await auth.setPersistence(
    phone == null ? Persistence.NONE : Persistence.SESSION,
  );
  await CitizenPreferenceStore.instance.load();
  await LanguagePreferenceService.instance.load();
  final session = auth.userChanges();
  runApp(
    ListenableBuilder(
      listenable: Listenable.merge([
        CitizenPreferenceStore.instance,
        LocalizationService.instance.currentLocale,
      ]),
      builder: (context, _) => MaterialApp(
        title: 'Cyber Uday - Local Auth Emulator Test',
        debugShowCheckedModeBanner: false,
        theme: CyberTheme.lightTheme,
        darkTheme: CyberTheme.darkTheme,
        themeMode: CitizenPreferenceStore.instance.value.theme,
        locale: Locale(LocalizationService.instance.currentLocale.value),
        builder: (context, child) => CitizenPreferenceStore.mediaOverrides(
          context,
          child!,
          CitizenPreferenceStore.instance.value,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: phone != null && Uri.base.queryParameters['phone-checks'] == '1'
            ? CitizenPhoneEmulatorChecks(auth: auth, port: port)
            : StreamBuilder<User?>(
                stream: session,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Scaffold(
                      body: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (snapshot.data != null) {
                    return HomeScreen(
                      currentUser: () => auth.currentUser,
                      signOut: auth.signOut,
                      phoneVerification: phone,
                      latestNewsFuture: Future.value(const []),
                    );
                  }
                  return LoginScreen(
                    phoneVerification: phone,
                    signIn: (email, password) async {
                      await auth.signInWithEmailAndPassword(
                        email: email,
                        password: password,
                      );
                    },
                    sendPasswordReset: (email) =>
                        auth.sendPasswordResetEmail(email: email),
                    googleSignIn: () async {
                      throw const AuthFailure(
                        'Use the synthetic local email/password account.',
                      );
                    },
                  );
                },
              ),
      ),
    ),
  );
}
