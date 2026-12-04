import 'package:cyberuday/core/localization/app_localizations_helper.dart';
import 'package:cyberuday/dev/team_portal/team_demo_screen.dart';
import 'package:cyberuday/dev/team_portal/team_demo_workspace.dart';
import 'package:cyberuday/models/cyber_incident.dart';
import 'package:cyberuday/l10n/app_localizations.dart';
import 'package:cyberuday/screens/login_screen.dart';
import 'package:cyberuday/screens/portals/portal_routes.dart';
import 'package:cyberuday/screens/portals/restricted_portal.dart';
import 'package:cyberuday/services/localization_service.dart';
import 'package:cyberuday/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget app({Widget? home}) => MaterialApp(
  locale: Locale(LocalizationService.instance.currentLocale.value),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: AppTheme.lightTheme,
  routes: PortalRoutes.builders,
  home: home ?? const LoginScreen(),
);

Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text).last;
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> section(WidgetTester tester, String name) async {
  if (tester.view.physicalSize.width / tester.view.devicePixelRatio < 1100) {
    tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
    await tester.pumpAndSettle();
  }
  final finder = find.byKey(ValueKey('team-nav-$name'));
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  final state = TeamDemoWorkspace.instance;
  setUp(() {
    if (state.begin()) state.reset();
    state.signOut();
    LocalizationService.instance.setLocale('en');
  });
  tearDown(() => state.signOut());

  testWidgets(
    'team route fails closed without demo session, independently of flag',
    (tester) async {
      await tester.pumpWidget(app(home: const TeamDemoGate()));
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byKey(const ValueKey('team-nav-overview')), findsNothing);
      expect(
        find.text('Login as Demo Team Analyst'),
        teamDemoEnabled ? findsOneWidget : findsNothing,
      );
      expect(state.active, isFalse);
    },
  );

  testWidgets('citizen and Cyber Cell have no Team demo account action', (
    tester,
  ) async {
    for (final target in [null, RestrictedPortal.cyberCell]) {
      await tester.pumpWidget(app(home: LoginScreen(portal: target)));
      expect(find.text('Login as Demo Team Analyst'), findsNothing);
      expect(state.active, isFalse);
    }
  });

  testWidgets(
    'ordinary successful identity sign-in never starts a demo session',
    (tester) async {
      await tester.pumpWidget(
        app(
          home: LoginScreen(
            portal: RestrictedPortal.team,
            googleSignIn: () async {},
          ),
        ),
      );
      await tapText(tester, 'Continue with Google');
      expect(state.active, isFalse);
      expect(find.text('Restricted operational access'), findsOneWidget);
      final context = tester.element(find.byType(LoginScreen));
      Navigator.of(context).pushNamed(TeamDemoWorkspace.routeName);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('team-nav-overview')), findsNothing);
    },
  );

  test('refresh of a protected demo URL returns to canonical Team Login', () {
    final initial = PortalRoutes.initialRoutes(
      TeamDemoWorkspace.routeName,
      const LoginScreen(),
    );
    expect(initial.single.settings.name, PortalRoutes.teamLogin);
    expect(state.active, isFalse);
  });

  if (!teamDemoEnabled) return;

  testWidgets(
    'direct demo CTA is visible above credentials and ignores citizen identity',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      var identity = 'existing-citizen-session';
      var authCalls = 0;
      for (final size in [const Size(390, 844), const Size(1440, 800)]) {
        await tester.pumpWidget(const SizedBox());
        state.signOut();
        tester.view.physicalSize = size;
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            initialRoute: PortalRoutes.teamLogin,
            onGenerateInitialRoutes: (name) =>
                PortalRoutes.initialRoutes(name, const LoginScreen()),
            routes: {
              ...PortalRoutes.builders,
              PortalRoutes.teamLogin: (_) => LoginScreen(
                portal: RestrictedPortal.team,
                signIn: (_, _) async {
                  authCalls++;
                  identity = 'changed';
                },
                googleSignIn: () async {
                  authCalls++;
                  identity = 'changed';
                },
              ),
            },
          ),
        );
        await tester.pumpAndSettle();
        final button = find.byKey(const ValueKey('team-demo-login'));
        final bounds = tester.getRect(button);
        expect(bounds.top, greaterThanOrEqualTo(56));
        expect(bounds.bottom, lessThanOrEqualTo(size.height));
        final caption = tester.getRect(
          find.text('Developer demonstration — synthetic data only.'),
        );
        expect(caption.top, greaterThan(bounds.bottom));
        expect(
          tester.getRect(find.byType(Form)).top,
          greaterThan(caption.bottom),
        );
        await tester.tap(
          button,
        ); // No scrolling, form validation, or Firebase setup.
        await tester.pumpAndSettle();
        expect(find.text('DEMO MODE'), findsOneWidget);
        expect(state.cases, hasLength(7));
        expect(authCalls, 0);
        expect(identity, 'existing-citizen-session');
      }
    },
  );

  testWidgets(
    'citizen to Team demo login and sign-out clear all session data',
    (tester) async {
      await tester.pumpWidget(app());
      await tapText(tester, 'Log in to Cyber Uday Team');
      await tapText(tester, 'Login as Demo Team Analyst');
      expect(state.active, isTrue);
      expect(find.text('DEMO MODE'), findsOneWidget);
      expect(find.textContaining('Team Analyst — Demo'), findsOneWidget);
      state.addNote('DEMO-CASE-001', 'Synthetic review');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Team Analyst — Demo'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Sign out of demo');
      expect(state.active, isFalse);
      expect(state.activity, isEmpty);
      expect(find.text('Login as Demo Team Analyst'), findsOneWidget);
      expect(find.text('DEMO MODE'), findsNothing);
    },
  );

  testWidgets(
    'queue details assignment notes and status keep one data source',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1440, 1000);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      state.begin();
      await tester.pumpWidget(app(home: const TeamDemoGate()));
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('team-metric-0')),
          matching: find.text('7'),
        ),
        findsOneWidget,
      );
      await section(tester, 'queue');
      await tester.enterText(find.byType(TextField).first, 'DEMO-CASE-001');
      await tester.pumpAndSettle();
      expect(find.text('DEMO-CASE-002'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('team-case-DEMO-CASE-001')));
      await tester.pumpAndSettle();
      expect(find.text('DEMO-EVIDENCE-1'), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const ValueKey('demo-edit-assignee')),
      );
      await tester.tap(find.byKey(const ValueKey('demo-edit-assignee')));
      await tester.pumpAndSettle();
      await tapText(tester, 'Demo Analyst A');
      await tester.tap(find.byKey(const ValueKey('demo-edit-status')));
      await tester.pumpAndSettle();
      await tapText(tester, 'In review');
      await tapText(tester, 'Apply demo changes');
      expect(state.findCase('DEMO-CASE-001')!.assignee, DemoMember.analyst);
      expect(state.queryCases(mineOnly: true), hasLength(3));
      await tapText(tester, 'Require more information');
      expect(
        state.findCase('DEMO-CASE-001')!.incident.lifecycleStatus,
        CyberIncidentLifecycleStatus.additionalInformationRequired,
      );
      final notes = find.byKey(const ValueKey('demo-note-input'));
      await tester.ensureVisible(notes);
      await tester.enterText(notes, 'Synthetic review pending');
      await tapText(tester, 'Add demo note');
      expect(find.text('Synthetic review pending'), findsOneWidget);
      await tapText(tester, 'Simulate internal escalation');
      expect(state.findCase('DEMO-CASE-001')!.escalated, isTrue);
      await section(tester, 'overview');
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('team-metric-1')),
          matching: find.text('2'),
        ),
        findsOneWidget,
      );
      await section(tester, 'mine');
      expect(find.text('3 / 7'), findsOneWidget);
    },
  );

  testWidgets(
    'queue empty results, notifications, analytics, members and reset work',
    (tester) async {
      state.begin();
      await tester.pumpWidget(app(home: const TeamDemoGate()));
      await section(tester, 'queue');
      await tester.enterText(
        find.byType(TextField).first,
        'no matching record',
      );
      await tester.pumpAndSettle();
      expect(find.text('No demo cases match these filters.'), findsOneWidget);
      await tester.tap(find.byTooltip('Demo notifications'));
      await tester.pumpAndSettle();
      expect(state.unread, 0);
      await section(tester, 'analytics');
      expect(find.text('Case status distribution'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsWidgets);
      await section(tester, 'members');
      expect(
        find.textContaining('Role labels are demonstrations'),
        findsOneWidget,
      );
      state.addNote('DEMO-CASE-001', 'Synthetic review');
      tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
      await tester.pumpAndSettle();
      await tapText(tester, 'Restore demo data');
      await tapText(tester, 'Restore');
      expect(
        state.activity.every((e) => e.type == DemoActivityType.created),
        isTrue,
      );
    },
  );

  testWidgets(
    'demo screens stay light and localized without horizontal overflow',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      tester.binding.platformDispatcher.platformBrightnessTestValue =
          Brightness.dark;
      addTearDown(
        tester.binding.platformDispatcher.clearPlatformBrightnessTestValue,
      );
      for (final locale in ['en', 'hi', 'mr']) {
        LocalizationService.instance.setLocale(locale);
        final l = appLocalizationsFor(locale);
        for (final width in [320.0, 768.0, 1440.0]) {
          tester.view.physicalSize = Size(width, 1000);
          state.begin();
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(app(home: const TeamDemoGate()));
          await tester.pumpAndSettle();
          expect(find.text(l.teamDemoMode), findsOneWidget);
          for (final name in [
            'queue',
            'mine',
            'activity',
            'analytics',
            'members',
          ]) {
            await section(tester, name);
            expect(
              tester.takeException(),
              isNull,
              reason: '$locale $width $name',
            );
          }
          await section(tester, 'queue');
          final item = find.byKey(const ValueKey('team-case-DEMO-CASE-007'));
          await tester.ensureVisible(item);
          await tester.tap(item);
          await tester.pumpAndSettle();
          expect(find.text('DEMO-EVIDENCE-7'), findsOneWidget);
          expect(
            Theme.of(tester.element(find.byType(Scaffold))).brightness,
            Brightness.light,
          );
          expect(
            tester.takeException(),
            isNull,
            reason: '$locale $width details',
          );
        }
      }
    },
  );
}
