import 'package:cyberuday/core/cyber_design_system.dart';
import 'package:cyberuday/core/localization/app_localizations_helper.dart';
import 'package:cyberuday/l10n/app_localizations.dart';
import 'package:cyberuday/screens/home_screen.dart';
import 'package:cyberuday/screens/home/widgets/citizen_feature_state.dart';
import 'package:cyberuday/services/citizen_firebase_boundary.dart';
import 'package:cyberuday/services/localization_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    LocalizationService.instance.setLocale('en');
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> open(
    WidgetTester t, {
    Size size = const Size(1440, 1000),
    bool reduceMotion = false,
  }) async {
    expect(
      CitizenFirebaseBoundary.cloudDisabled,
      isTrue,
      reason:
          'Run this focused suite with CYBER_UDAY_CITIZEN_CLOUD_DISABLED=true',
    );
    await t.binding.setSurfaceSize(size);
    await t.pumpWidget(
      MaterialApp(
        theme: CyberTheme.lightTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(size: size, disableAnimations: reduceMotion),
          child: child!,
        ),
        home: HomeScreen(
          currentUser: () => null,
          latestNewsFuture: Future.value(const []),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> select(WidgetTester t, int i) async {
    final f = find.byKey(ValueKey('citizen-nav-$i'));
    expect(
      f,
      findsOneWidget,
      reason:
          'Destination $i; drawer=${find.byType(Drawer).evaluate().length}; width=${t.getSize(find.byType(Scaffold).first).width}',
    );
    await t.ensureVisible(f);
    await t.tap(f);
    await t.pumpAndSettle();
  }

  group('cloud-disabled citizen web beta', () {
    testWidgets(
      'every citizen destination has an intentional reachable state without Firebase',
      (t) async {
        await open(t);
        final expected = <int, String>{
          1: 'Check safely',
          2: 'Guidance only. No alert or report is sent automatically.',
          3: appLocalizationsFor('en').betaSubmissionUnavailable,
          4: appLocalizationsFor('en').citizenBankNotice,
          5: appLocalizationsFor('en').citizenNewsNotice,
          6: appLocalizationsFor('en').premiumDeviceLimit,
          7: appLocalizationsFor('en').rewardTitle,
          8: appLocalizationsFor('en').citizenSessionsNotice,
          9: appLocalizationsFor('en').citizenContactNotice,
        };
        for (final entry in expected.entries) {
          await select(t, entry.key);
          expect(find.text(entry.value), findsWidgets);
          expect(t.takeException(), isNull);
        }
        expect(find.text('Admin'), findsNothing);
        expect(find.text('142 coins'), findsNothing);
        expect(find.text('2/5 done'), findsNothing);
        expect(Firebase.apps, isEmpty);
        await t.binding.setSurfaceSize(null);
      },
    );

    testWidgets('unavailable device scan leads to the real scanner', (t) async {
      await open(t);
      await select(t, 6);
      await t.tap(find.text(appLocalizationsFor('en').premiumCheckFile));
      await t.pumpAndSettle();
      expect(find.text('Check safely'), findsWidgets);
      await t.binding.setSurfaceSize(null);
    });

    testWidgets(
      'dashboard emergency CTA opens help, not a cloud logging action',
      (t) async {
        await open(t);
        final f = find.text('Review emergency help');
        await t.ensureVisible(f);
        await t.tap(f);
        await t.pumpAndSettle();
        expect(
          find.text(appLocalizationsFor('en').citizenLocalHelp),
          findsOneWidget,
        );
        expect(t.takeException(), isNull);
        await t.binding.setSurfaceSize(null);
      },
    );

    testWidgets('open report changes language without losing local draft', (
      t,
    ) async {
      await open(t);
      await select(t, 3);
      await t.enterText(
        find.byType(TextFormField).first,
        'Harmless local draft',
      );
      for (final code in ['hi', 'mr', 'en']) {
        LocalizationService.instance.setLocale(code);
        await t.pumpAndSettle();
        expect(
          find.text(appLocalizationsFor(code).betaSubmissionUnavailable),
          findsOneWidget,
        );
        expect(find.text('Harmless local draft'), findsOneWidget);
      }
      await t.binding.setSurfaceSize(null);
    });

    testWidgets('mobile drawer closes and shows the learning rewards', (
      t,
    ) async {
      await open(t, size: const Size(390, 844));
      await t.tap(find.byTooltip('Open navigation menu'));
      await t.pumpAndSettle();
      await select(t, 7);
      expect(find.byType(Drawer), findsNothing);
      expect(find.text(appLocalizationsFor('en').rewardTitle), findsOneWidget);
      expect(t.takeException(), isNull);
      await t.binding.setSurfaceSize(null);
    });

    testWidgets('reduced motion skips page entrance tween', (t) async {
      await open(t, reduceMotion: true);
      await select(t, 6);
      expect(
        find.descendant(
          of: find.byType(CitizenPageEntrance),
          matching: find.byType(TweenAnimationBuilder<double>),
        ),
        findsNothing,
      );
      expect(t.takeException(), isNull);
      await t.binding.setSurfaceSize(null);
    });
  }, skip: !CitizenFirebaseBoundary.cloudDisabled);
}
