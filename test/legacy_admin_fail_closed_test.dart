import 'dart:async';
import 'dart:io';

import 'package:cyberuday/main.dart';
import 'package:cyberuday/core/cyber_design_system.dart';
import 'package:cyberuday/dev/portal_demo/demo_referral_store.dart';
import 'package:cyberuday/dev/team_portal/team_demo_workspace.dart';
import 'package:cyberuday/screens/admin_dashboard_screen.dart';
import 'package:cyberuday/screens/admin_login_screen.dart';
import 'package:cyberuday/screens/login_screen.dart';
import 'package:cyberuday/screens/portals/legacy_admin_unavailable_screen.dart';
import 'package:cyberuday/screens/portals/portal_routes.dart';
import 'package:cyberuday/services/firebase_service.dart';
import 'package:cyberuday/services/localization_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const paths = [
  '/admin',
  '/admin/login',
  '/admin/dashboard',
  '/login/admin',
  '/admin/reports?tab=all',
  '/ADMIN/dashboard',
  '/%61dmin/dashboard',
  '/admin_login',
  '/admin_dashboard',
  '/login/admin/news',
];

Widget app({Widget? home, String initial = '/'}) => MaterialApp(
  theme: CyberTheme.lightTheme,
  routes: {...PortalRoutes.builders, '/': (_) => home ?? const LoginScreen()},
  onGenerateRoute: PortalRoutes.restrictedRoute,
  onGenerateInitialRoutes: (name) =>
      PortalRoutes.initialRoutes(name, home ?? const LoginScreen()),
  initialRoute: initial,
);

void expectDenied() {
  expect(find.byType(LegacyAdminUnavailableScreen), findsOneWidget);
  expect(
    find.byKey(const ValueKey('legacy-admin-unavailable')),
    findsOneWidget,
  );
  expect(find.byType(Form), findsNothing);
  expect(find.text('Admin Access Granted.'), findsNothing);
  expect(Firebase.apps, isEmpty);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => LocalizationService.instance.setLocale('en'));

  test(
    'all nine legacy read APIs reject before Firebase initialization',
    () async {
      expect(Firebase.apps, isEmpty);
      final service = FirebaseService.instance;
      final reads = <Stream<Object?>>[
        service.getReportsCount(),
        service.getMonthlyReportStats(),
        service.getThreatsCount(),
        service.getEmergencyActionsCount(),
        service.getAllReports(),
        service.getAllThreats(),
        service.getAllEmergencyActions(),
        service.getAllNewsForAdmin(),
        service.getConnectedBanksCount(),
      ];
      for (final stream in reads) {
        await expectLater(
          stream.toList(),
          throwsA(isA<LegacyAdminAccessDisabled>()),
        );
      }
      expect(Firebase.apps, isEmpty);
    },
  );

  test(
    'legacy moderation writes reject instead of pretending success',
    () async {
      final service = FirebaseService.instance;
      await expectLater(
        service.publishNews('synthetic-reference'),
        throwsA(isA<LegacyAdminAccessDisabled>()),
      );
      await expectLater(
        service.deleteNews('synthetic-reference'),
        throwsA(isA<LegacyAdminAccessDisabled>()),
      );
      expect(Firebase.apps, isEmpty);
    },
  );

  testWidgets('legacy widgets are inert for every locale and screen size', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    for (final locale in ['en', 'hi', 'mr']) {
      LocalizationService.instance.setLocale(locale);
      for (final width in [320.0, 1440.0]) {
        tester.view.physicalSize = Size(width, 900);
        for (final screen in const [
          AdminLoginScreen(),
          AdminDashboardScreen(),
        ]) {
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(app(home: screen));
          await tester.pumpAndSettle();
          expectDenied();
          expect(tester.takeException(), isNull);
        }
      }
    }
  });

  testWidgets('initial and encoded Admin deep links cannot bypass denial', (
    tester,
  ) async {
    for (final path in paths) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(app(initial: path));
      await tester.pumpAndSettle();
      expectDenied();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
    'actual application startup denies Admin without startup services',
    (tester) async {
      tester.binding.platformDispatcher.defaultRouteNameTestValue =
          '/admin/reports';
      addTearDown(
        tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
      );
      await tester.pumpWidget(
        CyberUApp(startupInitialization: Completer<void>().future),
      );
      await tester.pumpAndSettle();
      expectDenied();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('named Admin routes deny and return to existing citizen input', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    await tester.enterText(
      find.byType(TextFormField).first,
      'citizen@example.test',
    );
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    for (final path in paths) {
      unawaited(navigator.pushNamed(path));
      await tester.pumpAndSettle();
      expectDenied();
      await tester.tap(find.text('Back to Cyber Uday'));
      await tester.pumpAndSettle();
      expect(find.text('citizen@example.test'), findsOneWidget);
    }
  });

  testWidgets('successful citizen identity callback cannot grant Admin', (
    tester,
  ) async {
    var signIns = 0;
    await tester.pumpWidget(
      app(
        home: LoginScreen(
          signIn: (_, _) async {
            signIns++;
          },
        ),
      ),
    );
    await tester.enterText(
      find.byType(TextFormField).first,
      'citizen@example.test',
    );
    await tester.enterText(find.byType(TextFormField).last, 'test-only-input');
    final signInButton = find.widgetWithText(ElevatedButton, 'Sign in');
    await tester.ensureVisible(signInButton);
    await tester.tap(signInButton);
    await tester.pumpAndSettle();
    expect(signIns, 1);
    unawaited(
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushNamed('/admin'),
    );
    await tester.pumpAndSettle();
    expectDenied();
    expect(signIns, 1);
  });

  test(
    'Citizen shell no longer imports or exposes legacy Admin navigation',
    () {
      final source = File('lib/screens/home_screen.dart').readAsStringSync();
      expect(source, isNot(contains('AdminLoginScreen')));
      expect(source, isNot(contains('onAdminTap')));
      expect(source, isNot(contains("translate('admin')")));
    },
  );

  test('Team and Cell sessions retain independent explicit demo gates', () {
    final team = TeamDemoWorkspace();
    final cell = CellDemoSession(team.referrals);
    expect(team.begin(), teamDemoEnabled);
    expect(team.active, teamDemoEnabled);
    expect(cell.active, isFalse);
    expect(cell.begin(), cellDemoEnabled);
    team.signOut();
    expect(team.active, isFalse);
    expect(cell.active, cellDemoEnabled);
    cell.signOut();
    expect(cell.active, isFalse);
  });
}
