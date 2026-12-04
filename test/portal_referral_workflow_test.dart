import 'dart:io';

import 'package:cyberuday/dev/portal_demo/cell_demo_screen.dart';
import 'package:cyberuday/dev/portal_demo/demo_referral_store.dart';
import 'package:cyberuday/dev/team_portal/team_demo_screen.dart';
import 'package:cyberuday/dev/team_portal/team_demo_workspace.dart';
import 'package:cyberuday/l10n/app_localizations.dart';
import 'package:cyberuday/core/localization/app_localizations_helper.dart';
import 'package:cyberuday/models/threat_analysis.dart';
import 'package:cyberuday/screens/login_screen.dart';
import 'package:cyberuday/screens/portals/portal_routes.dart';
import 'package:cyberuday/screens/portals/restricted_portal.dart';
import 'package:cyberuday/services/localization_service.dart';
import 'package:cyberuday/theme/app_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget app(Widget home) => MaterialApp(
  theme: AppTheme.lightTheme,
  home: home,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  routes: PortalRoutes.builders,
);

Future<void> tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  final team = TeamDemoWorkspace.instance;
  setUp(() {
    if (team.begin()) team.reset();
    team.signOut();
    cellDemoSession.signOut();
    LocalizationService.instance.setLocale('en');
  });
  tearDown(() {
    team.signOut();
    cellDemoSession.signOut();
  });

  test('both independent gates require debug and their own explicit flag', () {
    expect(
      teamDemoEnabled,
      kDebugMode && const bool.fromEnvironment('CYBER_UDAY_TEAM_DEMO'),
    );
    expect(
      cellDemoEnabled,
      kDebugMode && const bool.fromEnvironment('CYBER_UDAY_CELL_DEMO'),
    );
    expect(cellDemoSession.begin(), cellDemoEnabled);
    expect(team.active, isFalse);
    cellDemoSession.signOut();
    expect(team.begin(), teamDemoEnabled);
    expect(cellDemoSession.active, isFalse);
  });

  test('both deep links recover to dedicated login with no session', () {
    for (final entry in {
      cellDemoRoute: PortalRoutes.cellLogin,
      TeamDemoWorkspace.routeName: PortalRoutes.teamLogin,
    }.entries) {
      expect(
        PortalRoutes.initialRoutes(
          entry.key,
          const LoginScreen(),
        ).single.settings.name,
        entry.value,
      );
    }
  });

  test(
    'new demo boundary contains no remote/persistent adapters or credentials',
    () {
      for (final path in [
        'lib/dev/portal_demo/demo_referral_store.dart',
        'lib/dev/portal_demo/cell_demo_screen.dart',
      ]) {
        final source = File(path).readAsStringSync();
        expect(
          RegExp(
            r"import .*?(firebase|auth_service|http|dart:io|shared_preferences)",
          ).hasMatch(source),
          isFalse,
        );
        expect(source.contains('signInWith'), isFalse);
      }
    },
  );

  testWidgets('Cell login CTA follows its flag, never starts Team session', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(const LoginScreen(portal: RestrictedPortal.cyberCell)),
    );
    expect(
      find.byKey(const ValueKey('cell-demo-login')),
      cellDemoEnabled ? findsOneWidget : findsNothing,
    );
    expect(find.byKey(const ValueKey('team-demo-login')), findsNothing);
    if (cellDemoEnabled) {
      await tap(tester, find.byKey(const ValueKey('cell-demo-login')));
      expect(find.textContaining('DEMO MODE'), findsOneWidget);
      expect(team.active, isFalse);
      await tap(tester, find.byTooltip('Sign out of demo'));
      expect(cellDemoSession.active, isFalse);
      expect(find.byKey(const ValueKey('cell-demo-login')), findsOneWidget);
    }
  });

  testWidgets(
    'Team session cannot open Cell protected workspace and vice versa',
    (tester) async {
      team.begin();
      await tester.pumpWidget(app(const CellDemoGate()));
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byKey(const ValueKey('cell-nav-0')), findsNothing);
      team.signOut();
      cellDemoSession.begin();
      await tester.pumpWidget(app(const TeamDemoGate()));
      expect(find.byKey(const ValueKey('team-nav-overview')), findsNothing);
    },
  );

  testWidgets('successful citizen identity never grants a Cell demo session', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        LoginScreen(
          portal: RestrictedPortal.cyberCell,
          googleSignIn: () async {},
        ),
      ),
    );
    await tap(tester, find.text('Continue with Google'));
    expect(cellDemoSession.active, isFalse);
    expect(team.active, isFalse);
    expect(find.text('Restricted operational access'), findsOneWidget);
  });

  test('Team cannot simulate referrals when the collaboration flag is off', () {
    team.begin();
    if (!cellDemoEnabled || !teamDemoEnabled) {
      expect(team.referToCell('DEMO-CASE-001'), DemoMutationResult.unavailable);
      expect(team.referrals.referrals, isEmpty);
    }
  });

  if (!teamDemoEnabled || !cellDemoEnabled) return;

  test(
    'referral lifecycle is shared, duplicate-safe and cannot rescore analysis',
    () {
      team.begin();
      final before = team.findCase('DEMO-CASE-003')!.incident;
      expect(team.referToCell(before.incidentId), DemoMutationResult.applied);
      expect(team.referToCell(before.incidentId), DemoMutationResult.unchanged);
      expect(team.referrals.referrals, hasLength(1));
      expect(
        cellDemoSession.review(before.incidentId, DemoReferralStatus.reviewing),
        isFalse,
      );
      team.signOut();
      cellDemoSession.begin();
      expect(
        cellDemoSession.review(before.incidentId, DemoReferralStatus.reviewed),
        isFalse,
      );
      expect(
        cellDemoSession.review(before.incidentId, DemoReferralStatus.reviewing),
        isTrue,
      );
      expect(
        cellDemoSession.review(
          before.incidentId,
          DemoReferralStatus.informationRequested,
        ),
        isTrue,
      );
      cellDemoSession.signOut();
      expect(team.active, isFalse);
      team.begin();
      expect(team.cases, hasLength(7));
      expect(
        team.referrals.find(before.incidentId)!.status,
        DemoReferralStatus.informationRequested,
      );
      final after = team.findCase(before.incidentId)!.incident;
      expect(after.analysis, same(before.analysis));
      expect(after.severity, ThreatVerdict.unknown);
      expect(after.analysisStatus, before.analysisStatus);
      expect(after.lifecycleStatus, before.lifecycleStatus);
      expect(team.referrals.events, hasLength(3));
      team.reset();
      expect(team.referrals.referrals, isEmpty);
      expect(team.referrals.events, isEmpty);
    },
  );

  test('resolved, unknown and signed-out referrals fail closed', () {
    expect(team.referToCell('DEMO-CASE-001'), DemoMutationResult.unavailable);
    team.begin();
    expect(team.referToCell('missing'), DemoMutationResult.unavailable);
    expect(
      team.referToCell('DEMO-CASE-007'),
      DemoMutationResult.invalidTransition,
    );
    expect(team.referrals.referrals, isEmpty);
  });

  test('terminal review cannot be reopened and fresh memory is empty', () {
    team.begin();
    team.referToCell('DEMO-CASE-001');
    cellDemoSession.begin();
    expect(
      cellDemoSession.review('missing', DemoReferralStatus.reviewing),
      isFalse,
    );
    expect(
      cellDemoSession.review('DEMO-CASE-001', DemoReferralStatus.reviewing),
      isTrue,
    );
    expect(
      cellDemoSession.review('DEMO-CASE-001', DemoReferralStatus.reviewed),
      isTrue,
    );
    expect(
      cellDemoSession.review('DEMO-CASE-001', DemoReferralStatus.reviewing),
      isFalse,
    );
      cellDemoSession.signOut();
      expect(team.active, isTrue);
      cellDemoSession.begin();
      team.signOut();
      expect(cellDemoSession.active, isTrue);
    final fresh = DemoReferralStore();
    expect(fresh.referrals, isEmpty);
    fresh.dispose();
  });

  testWidgets(
    'full citizen Team referral Cell review Team response navigation',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1440, 1000);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(app(const LoginScreen()));
      await tap(tester, find.text('Log in to Cyber Uday Team'));
      await tap(tester, find.byKey(const ValueKey('team-demo-login')));
      await tap(tester, find.byKey(const ValueKey('team-nav-queue')));
      await tap(tester, find.byKey(const ValueKey('team-case-DEMO-CASE-003')));
      await tap(tester, find.byKey(const ValueKey('team-refer-cell')));
      expect(team.referrals.referrals, hasLength(1));
      await tap(tester, find.byTooltip('Team Analyst — Demo'));
      await tap(tester, find.text('Sign out of demo'));
      await tap(tester, find.byTooltip('Back to Cyber Uday'));
      await tap(tester, find.text('Log in to Cyber Cell'));
      await tap(tester, find.byKey(const ValueKey('cell-demo-login')));
      await tap(
        tester,
        find.byKey(const ValueKey('cell-referral-DEMO-CASE-003')),
      );
      expect(find.text('DEMO-EVIDENCE-3'), findsOneWidget);
      await tap(tester, find.text('Start demo review'));
      await tap(tester, find.text('Simulate information request'));
      await tap(tester, find.byTooltip('Sign out of demo'));
      await tap(tester, find.byTooltip('Back to Cyber Uday'));
      await tap(tester, find.text('Log in to Cyber Uday Team'));
      await tap(tester, find.byKey(const ValueKey('team-demo-login')));
      expect(
        find.textContaining('More information requested — simulation only'),
        findsWidgets,
      );
      expect(team.cases, hasLength(7));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Cell mobile desktop and EN HI MR retain light responsive review',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      team.begin();
      team.referToCell('DEMO-CASE-003');
      cellDemoSession.begin();
      for (final code in ['en', 'hi', 'mr']) {
        LocalizationService.instance.setLocale(code);
        for (final width in [320.0, 1440.0]) {
          tester.view.physicalSize = Size(width, 1000);
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(app(const CellDemoGate()));
          await tester.pumpAndSettle();
          final l = appLocalizationsFor(code);
          expect(find.text(l.cpDemoNotice), findsOneWidget);
          await tap(
            tester,
            find.byKey(const ValueKey('cell-referral-DEMO-CASE-003')),
          );
          expect(
            find.text(l.teamPartial),
            findsNothing,
          ); // Combined with severity.
          expect(find.textContaining(l.teamPartial), findsOneWidget);
          expect(
            Theme.of(tester.element(find.byType(Scaffold))).brightness,
            Brightness.light,
          );
          expect(tester.takeException(), isNull, reason: '$code $width');
        }
      }
    },
  );
}
