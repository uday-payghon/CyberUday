import 'dart:async';

import 'package:cyberuday/l10n/app_localizations.dart';
import 'package:cyberuday/screens/login_screen.dart';
import 'package:cyberuday/services/auth_service.dart';
import 'package:cyberuday/services/localization_service.dart';
import 'package:cyberuday/widgets/cyber_status_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final dialog = find.byKey(const Key('cyber-status-dialog'));
  setUp(() => LocalizationService.instance.setLocale('en'));
  tearDown(() => LocalizationService.instance.setLocale('en'));

  Future<void> mount(
    WidgetTester t,
    Widget child, {
    String locale = 'en',
    Size size = const Size(1200, 900),
    bool reduceMotion = false,
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    LocalizationService.instance.setLocale(locale);
    await t.pumpWidget(
      MaterialApp(
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(disableAnimations: reduceMotion),
          child: child!,
        ),
        home: child,
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets(
    'Google blocks duplicate attempts and email action restores focus',
    (t) async {
      final pending = Completer<void>();
      var attempts = 0;
      await mount(
        t,
        LoginScreen(
          googleSignIn: () {
            attempts++;
            return pending.future;
          },
        ),
      );
      final google = find.text('Continue with Google');
      await t.tap(google);
      await t.tap(google); // Reentrancy before the button has rebuilt.
      expect(attempts, 1);
      pending.completeError(
        const AuthFailure('private SDK message', code: 'unauthorized-domain'),
      );
      await t.pumpAndSettle();
      expect(dialog, findsOneWidget);
      expect(find.text('Google sign-in unavailable'), findsOneWidget);
      expect(find.text('private SDK message'), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
      await t.tap(find.text('Continue with email'));
      await t.pumpAndSettle();
      expect(dialog, findsNothing);
      expect(
        t.widget<TextField>(find.byType(TextField).first).focusNode!.hasFocus,
        isTrue,
      );
    },
  );

  for (final (code, title) in [
    ('popup-blocked', 'Google window blocked'),
    ('popup-closed-by-user', 'Google sign-in closed'),
    ('network-request-failed', 'Connection interrupted'),
    (
      'account-exists-with-different-credential',
      'Use your original sign-in method',
    ),
    ('operation-not-allowed', 'Google sign-in unavailable'),
  ]) {
    testWidgets('Google surfaces $code as a centered status', (t) async {
      await mount(
        t,
        LoginScreen(
          googleSignIn: () async {
            throw AuthFailure('raw', code: code);
          },
        ),
      );
      await t.tap(find.text('Continue with Google'));
      await t.pumpAndSettle();
      expect(
        find.descendant(of: dialog, matching: find.text(title)),
        findsOneWidget,
      );
      expect(find.byType(SnackBar), findsNothing);
    });
  }

  testWidgets(
    'invalid credentials and password reset use dialogs without exposing the email',
    (t) async {
      await mount(
        t,
        LoginScreen(
          signIn: (_, _) async {
            throw const AuthFailure('raw', code: 'invalid-login-credentials');
          },
          sendPasswordReset: (_) async {
            throw const AuthFailure('raw', code: 'user-not-found');
          },
        ),
      );
      await t.enterText(find.byType(TextField).at(0), 'synthetic@example.test');
      await t.enterText(find.byType(TextField).at(1), 'synthetic-password');
      await t.tap(find.text('Sign in'));
      await t.pumpAndSettle();
      expect(find.text('Your email or password is incorrect.'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      await t.tap(find.text('OK'));
      await t.pumpAndSettle();
      await t.tap(find.text('Forgot password?'));
      await t.pumpAndSettle();
      expect(find.text('Password reset'), findsOneWidget);
      expect(
        find.descendant(
          of: dialog,
          matching: find.textContaining('synthetic@example.test'),
        ),
        findsNothing,
      );
      expect(
        find.textContaining('If an account uses that email'),
        findsOneWidget,
      );
    },
  );

  for (final code in ['en', 'hi', 'mr']) {
    testWidgets('Google dialog fits a narrow viewport and uses $code copy', (
      t,
    ) async {
      await mount(
        t,
        LoginScreen(
          googleSignIn: () async {
            throw const AuthFailure('raw', code: 'auth-domain-config-required');
          },
        ),
        locale: code,
        size: const Size(320, 680),
        reduceMotion: true,
      );
      final l = lookupAppLocalizations(Locale(code));
      final google = find.text(l.authContinueGoogle);
      await t.ensureVisible(google);
      await t.tap(google);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(find.text(l.authGoogleUnavailableTitle), findsOneWidget);
      final bounds = t.getRect(dialog);
      expect(bounds.left, greaterThanOrEqualTo(0));
      expect(bounds.right, lessThanOrEqualTo(320));
      expect(
        (ModalRoute.of(t.element(dialog)) as TransitionRoute)
            .transitionDuration,
        Duration.zero,
      );
    });
  }

  testWidgets(
    'destructive action autofocuses Cancel and Tab stays inside the dialog',
    (t) async {
      bool? confirmed;
      await mount(
        t,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                confirmed = await showCyberStatusDialog(
                  context,
                  title: 'Delete local draft',
                  message: 'The draft stays unless you confirm.',
                  primaryLabel: 'Delete',
                  secondaryLabel: 'Cancel',
                  tone: CyberDialogTone.warning,
                );
              },
              child: const Text('Open dialog'),
            ),
          ),
        ),
      );
      await t.tap(find.text('Open dialog'));
      await t.pumpAndSettle();
      final route = ModalRoute.of(t.element(dialog))!;
      expect(route.traversalEdgeBehavior, TraversalEdgeBehavior.closedLoop);
      expect(
        (route as TransitionRoute).transitionDuration,
        const Duration(milliseconds: 180),
      );
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(confirmed, isFalse);
      expect(dialog, findsNothing);
    },
  );
}
