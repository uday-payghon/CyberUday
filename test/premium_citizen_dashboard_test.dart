import 'package:cyberuday/l10n/app_localizations.dart';
import 'package:cyberuday/screens/home/citizen_safety_session.dart';
import 'package:cyberuday/screens/home_screen.dart';
import 'package:cyberuday/services/localization_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LocalizationService.instance.setLocale('en');
  });

  Future<void> open(
    WidgetTester t, {
    Size size = const Size(1440, 1050),
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: HomeScreen(
          currentUser: () => null,
          latestNewsFuture: Future.value(const []),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, Finder target) async {
    await t.ensureVisible(target);
    await t.tap(target);
    await t.pumpAndSettle();
  }

  testWidgets('checking a habit updates the ring across navigation', (t) async {
    await open(t);
    final progress = find.byKey(const ValueKey('citizen-safety-progress'));
    expect(t.widget<Text>(progress).data, '0/6');
    await tap(t, find.byKey(const ValueKey('citizen-open-checklist')));
    await tap(t, find.text('Use a unique password for each account'));
    await tap(t, find.text('Close'));
    expect(t.widget<Text>(progress).data, '1/6');
    await tap(t, find.byKey(const ValueKey('citizen-nav-6')));
    await tap(t, find.text('Mobile security').first);
    expect(find.text('Installed app review'), findsOneWidget);
    await tap(t, find.byKey(const ValueKey('citizen-nav-0')));
    expect(t.widget<Text>(progress).data, '1/6');
  });

  testWidgets('keyboard search finds tools and opens a real safety article', (
    t,
  ) async {
    await open(t);
    await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.keyK);
    await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'unique xyz123');
    await t.pump();
    expect(find.text('No matching tools or tips.'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'password manager');
    await t.pumpAndSettle();
    await tap(t, find.text('A different password for every account').last);
    expect(find.byKey(const ValueKey('cyber-status-dialog')), findsOneWidget);
    expect(
      find.textContaining('Start with email and banking accounts'),
      findsWidgets,
    );
  });

  testWidgets(
    'real scan updates a count without retaining the input in activity',
    (t) async {
      await open(t);
      const testUrl = 'https://example.com/synthetic-dashboard-check';
      await tap(t, find.text('Start a safety check'));
      await t.enterText(find.byType(TextField).first, testUrl);
      await tap(t, find.text('Check safely'));
      expect(find.text('Create report from this scan'), findsOneWidget);
      await tap(t, find.byKey(const ValueKey('citizen-nav-0')));
      final count = t.widget<Text>(find.byKey(const ValueKey('activity-link')));
      expect(count.data, '1');
      expect(find.textContaining(testUrl), findsNothing);
      expect(find.text('Safe'), findsNothing);
    },
  );

  testWidgets('learning points require a correct answer and cannot be farmed', (
    t,
  ) async {
    await open(t);
    await tap(t, find.text('Start lesson'));
    await tap(t, find.text('Open the link to check'));
    expect(find.textContaining('Not quite'), findsOneWidget);
    await tap(
      t,
      find.text('Open the service directly using its known app or address'),
    );
    expect(find.text('Correct. Lesson complete.'), findsOneWidget);
    await tap(t, find.text('Close'));
    await tap(t, find.byKey(const ValueKey('citizen-nav-7')));
    await tap(t, find.text('Quick practice · This session only'));
    final points = find.byKey(const ValueKey('citizen-learning-points'));
    expect(t.widget<Text>(points).data, '10 · Learning points');
    await tap(t, find.text('Review lesson'));
    await tap(
      t,
      find.text('Open the service directly using its known app or address'),
    );
    await tap(t, find.text('Close'));
    expect(t.widget<Text>(points).data, '10 · Learning points');
  });

  test(
    'session stores deduplicated local actions, never a fictional starting count',
    () {
      final session = CitizenSafetySession();
      addTearDown(session.dispose);
      expect(session.recent, isEmpty);
      expect(session.count(CitizenActivityKind.report), 0);
      session.keepDraft('local-test-id');
      session.keepDraft('local-test-id');
      expect(session.count(CitizenActivityKind.report), 1);
      expect(session.recent.single.kind, CitizenActivityKind.report);
      expect(session.recent.single.status, isNull);
    },
  );
}
