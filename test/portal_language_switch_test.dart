import 'dart:convert';
import 'dart:io';

import 'package:cyberuday/core/cyber_design_system.dart';
import 'package:cyberuday/core/localization/app_localizations_helper.dart';
import 'package:cyberuday/dev/team_portal/team_demo_screen.dart';
import 'package:cyberuday/dev/team_portal/team_demo_workspace.dart';
import 'package:cyberuday/l10n/app_localizations.dart';
import 'package:cyberuday/screens/login_screen.dart';
import 'package:cyberuday/screens/portals/restricted_portal.dart';
import 'package:cyberuday/services/language_preference_service.dart';
import 'package:cyberuday/services/localization_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget localizedApp(Widget home) => ValueListenableBuilder<String>(
  valueListenable: LocalizationService.instance.currentLocale,
  builder: (_, code, child) => MaterialApp(
    theme: CyberTheme.lightTheme,
    locale: Locale(code),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  ),
);

Future<void> choose(WidgetTester tester, String name) async {
  await tester.tap(find.byType(CyberLanguageButton));
  await tester.pumpAndSettle();
  expect(find.text('English'), findsWidgets);
  expect(find.text('हिन्दी'), findsOneWidget);
  expect(find.text('मराठी'), findsOneWidget);
  await tester.tap(find.text(name).first);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LocalizationService.instance.setLocale('en');
    TeamDemoWorkspace.instance.signOut();
  });
  tearDown(() {
    TeamDemoWorkspace.instance.signOut();
    LocalizationService.instance.setLocale('en');
  });

  test(
    'all auth, portal and Team ARB entries exist in all three languages',
    () {
      final en =
          jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync())
              as Map<String, dynamic>;
      final keys = en.keys.where(
        (k) => RegExp(r'^(auth|portal|team)').hasMatch(k),
      );
      for (final locale in ['en', 'hi', 'mr']) {
        final entries =
            jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
                as Map<String, dynamic>;
        for (final key in keys) {
          expect(entries[key], isA<String>(), reason: '$locale $key');
          expect(
            (entries[key] as String).trim(),
            isNotEmpty,
            reason: '$locale $key',
          );
        }
      }
    },
  );

  testWidgets(
    'Team and Cyber Cell login use citizen language picker and persistence',
    (tester) async {
      for (final portal in RestrictedPortal.values) {
        await tester.pumpWidget(localizedApp(LoginScreen(portal: portal)));
        for (final (code, name) in [
          ('hi', 'हिन्दी'),
          ('mr', 'मराठी'),
          ('en', 'English'),
        ]) {
          await choose(tester, name);
          final l = appLocalizationsFor(code);
          expect(
            find.text(
              portal == RestrictedPortal.team
                  ? l.portalTeamLogin
                  : l.portalCellLogin,
            ),
            findsWidgets,
          );
          expect(LocalizationService.instance.currentLocale.value, code);
          expect(
            (await SharedPreferences.getInstance()).getString(
              LanguagePreferenceService.preferenceKey,
            ),
            code,
          );
          expect(tester.takeException(), isNull);
        }
      }
    },
  );

  testWidgets('saved citizen language restores to direct Team Login', (
    tester,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(LanguagePreferenceService.preferenceKey, 'mr');
    await LanguagePreferenceService.instance.load();
    await tester.pumpWidget(
      localizedApp(const LoginScreen(portal: RestrictedPortal.team)),
    );
    expect(find.text(appLocalizationsFor('mr').portalTeamLogin), findsWidgets);
    expect(LocalizationService.instance.currentLocale.value, 'mr');
  });

  if (!teamDemoEnabled) return;

  testWidgets(
    'live language changes preserve selected Team case and local data',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1440, 1000);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final state = TeamDemoWorkspace.instance;
      state.begin();
      state.addNote('DEMO-CASE-001', 'Synthetic local review');
      final original = state.findCase('DEMO-CASE-001')!;
      await tester.pumpWidget(localizedApp(const TeamDemoGate()));
      final record = find.byKey(const ValueKey('team-case-DEMO-CASE-001'));
      await tester.ensureVisible(record);
      await tester.tap(record);
      await tester.pumpAndSettle();
      for (final (code, name) in [
        ('hi', 'हिन्दी'),
        ('mr', 'मराठी'),
        ('en', 'English'),
      ]) {
        await choose(tester, name);
        final l = appLocalizationsFor(code);
        expect(find.text(l.teamCasePayment), findsOneWidget);
        expect(find.text(l.teamBackQueue), findsOneWidget);
        expect(state.findCase('DEMO-CASE-001'), same(original));
        expect(state.activity.first.note, 'Synthetic local review');
        expect(state.active, isTrue);
        expect(state.cases, hasLength(7));
        expect(tester.takeException(), isNull);
      }
    },
  );
}
