import 'dart:async';

import 'package:cyberuday/core/localization/app_localizations_helper.dart';
import 'package:cyberuday/main.dart';
import 'package:cyberuday/screens/login_screen.dart';
import 'package:cyberuday/screens/portals/portal_routes.dart';
import 'package:cyberuday/screens/portals/portal_screens.dart';
import 'package:cyberuday/screens/portals/restricted_portal.dart';
import 'package:cyberuday/screens/splash_screen.dart';
import 'package:cyberuday/screens/signup_screen.dart';
import 'package:cyberuday/services/auth_service.dart';
import 'package:cyberuday/services/localization_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget app({Widget? home, String? initialRoute}) => MaterialApp(
  routes: {...PortalRoutes.builders, '/': (_) => home ?? const LoginScreen()},
  initialRoute: initialRoute ?? '/',
  onGenerateInitialRoutes: (name) =>
      PortalRoutes.initialRoutes(name, home ?? const LoginScreen()),
);

Future<void> tap(WidgetTester tester, String text) async {
  final finder = find.text(text).first;
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => LocalizationService.instance.setLocale('en'));

  testWidgets('default application entry preserves splash, never gateway', (
    tester,
  ) async {
    final startup = Completer<void>();
    await tester.pumpWidget(CyberUApp(startupInitialization: startup.future));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(PortalGatewayScreen), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('obsolete preview URLs return to citizen launch', (tester) async {
    for (final name in [
      '/',
      PortalRoutes.gateway,
      PortalRoutes.teamDemo,
      PortalRoutes.cellProposal,
    ]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(app(initialRoute: name));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.byType(PortalGatewayScreen), findsNothing);
      expect(find.byType(PortalDemoScreen), findsNothing);
      expect(
        tester.widget<LoginScreen>(find.byType(LoginScreen)).portal,
        isNull,
      );
    }
  });

  testWidgets(
    'two secondary logins navigate and return preserving citizen input',
    (tester) async {
      await tester.pumpWidget(app());
      await tester.enterText(
        find.byType(TextFormField).first,
        'citizen@example.test',
      );
      final panel = find.byKey(const Key('secondary-logins'));
      expect(
        find.descendant(of: panel, matching: find.byType(OutlinedButton)),
        findsNWidgets(2),
      );
      for (final portal in RestrictedPortal.values) {
        final label = portal == RestrictedPortal.team
            ? 'Log in to Cyber Uday Team'
            : 'Log in to Cyber Cell';
        await tap(tester, label);
        expect(
          tester.widget<LoginScreen>(find.byType(LoginScreen)).portal,
          portal,
        );
        expect(find.text('Create account'), findsNothing);
        expect(find.byKey(const Key('secondary-logins')), findsNothing);
        expect(find.byType(PortalDemoScreen), findsNothing);
        await tap(tester, 'Back to Cyber Uday');
        expect(find.text('Welcome back'), findsOneWidget);
        expect(find.text('citizen@example.test'), findsOneWidget);
      }
      await tap(tester, 'Create account');
      expect(find.byType(SignUpScreen), findsOneWidget);
    },
  );

  testWidgets('direct dedicated login back returns to citizen login', (
    tester,
  ) async {
    for (final portal in RestrictedPortal.values) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(app(initialRoute: portal.routeName));
      await tester.pumpAndSettle();
      expect(
        tester.widget<LoginScreen>(find.byType(LoginScreen)).portal,
        portal,
      );
      await tester.tap(find.byTooltip('Back to Cyber Uday'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
    }
  });

  testWidgets(
    'successful identity sign-in never unlocks either protected portal',
    (tester) async {
      for (final portal in RestrictedPortal.values) {
        for (final google in [false, true]) {
          var calls = 0;
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(
            app(
              home: LoginScreen(
                portal: portal,
                signIn: (email, password) async {
                  calls++;
                },
                googleSignIn: () async {
                  calls++;
                },
              ),
            ),
          );
          await tester.pumpAndSettle();
          if (!google) {
            await tester.enterText(
              find.byType(TextFormField).first,
              'reviewer@example.test',
            );
            await tester.enterText(
              find.byType(TextFormField).last,
              'test-only-input',
            );
          }
          await tap(tester, google ? 'Continue with Google' : 'Sign in');
          expect(calls, 1);
          expect(find.text('Restricted operational access'), findsOneWidget);
          expect(find.textContaining('You are signed in, but'), findsOneWidget);
          expect(find.byType(TextFormField), findsNothing);
          expect(find.byType(PortalDemoScreen), findsNothing);
          expect(find.text('Incident queue'), findsNothing);
        }
      }
    },
  );

  testWidgets(
    'sign-in failure remains unauthenticated and cannot unlock access',
    (tester) async {
      await tester.pumpWidget(
        app(
          home: LoginScreen(
            portal: RestrictedPortal.team,
            googleSignIn: () async =>
                throw const AuthFailure('denied', code: 'wrong-password'),
          ),
        ),
      );
      await tap(tester, 'Continue with Google');
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.textContaining('You are signed in, but'), findsNothing);
      expect(find.byType(PortalDemoScreen), findsNothing);
    },
  );

  testWidgets(
    'all locales fit light mobile and desktop with correct secondary placement',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      for (final locale in ['en', 'hi', 'mr']) {
        LocalizationService.instance.setLocale(locale);
        final l = appLocalizationsFor(locale);
        for (final width in [320.0, 768.0, 1024.0, 1440.0]) {
          tester.view.physicalSize = Size(width, 900);
          for (final route in [
            '/',
            PortalRoutes.teamLogin,
            PortalRoutes.cellLogin,
          ]) {
            await tester.pumpWidget(const SizedBox());
            await tester.pumpWidget(app(initialRoute: route));
            await tester.pumpAndSettle();
            if (route == '/') {
              final form = tester.getRect(find.byType(Form));
              final panel = tester.getRect(
                find.byKey(const Key('secondary-logins')),
              );
              expect(find.text(l.portalTeamLogin), findsOneWidget);
              expect(find.text(l.portalCellLogin), findsOneWidget);
              if (width >= 1000) {
                expect(panel.right, lessThan(form.left));
                final team = tester.getRect(
                  find.widgetWithText(OutlinedButton, l.portalTeamLogin),
                );
                final cell = tester.getRect(
                  find.widgetWithText(OutlinedButton, l.portalCellLogin),
                );
                expect(team.top, cell.top);
                expect(team.right, lessThan(cell.left));
                expect(
                  panel.top,
                  greaterThan(tester.getRect(find.byType(Image)).bottom),
                );
              } else {
                expect(panel.top, greaterThan(form.bottom));
              }
            } else {
              expect(find.text(l.authCreateAccount), findsNothing);
            }
            expect(
              tester.takeException(),
              isNull,
              reason: '$locale $width $route',
            );
          }
        }
      }
    },
  );
}
