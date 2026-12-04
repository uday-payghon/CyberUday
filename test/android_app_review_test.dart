import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:cyberuday/core/cyber_design_system.dart';
import 'package:cyberuday/l10n/app_localizations.dart';
import 'package:cyberuday/screens/home/citizen_safety_session.dart';
import 'package:cyberuday/screens/home/pages/android_app_review_page.dart';
import 'package:cyberuday/screens/home/pages/scan_system_page.dart';
import 'package:cyberuday/services/android_app_inventory.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const inventory = AndroidAppInventory.channel;
  late List<MethodCall> calls;
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const evidencePath = String.fromEnvironment('DS01_SCREENSHOT_DIR');
  const evidenceFont = String.fromEnvironment('DS01_SCREENSHOT_FONT');
  const evidenceKey = Key('ds01-evidence');

  setUp(() {
    calls = [];
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(inventory, null);
  });

  Future<void> capture(WidgetTester tester, String name) async {
    if (evidencePath.isEmpty) return;
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(evidenceKey),
    );
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      await File('$evidencePath/$name.png').writeAsBytes(
        png!.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
      );
    });
  }

  Future<void> openReview(
    WidgetTester tester, {
    CitizenSafetySession? session,
  }) async {
    await tester.binding.setSurfaceSize(const Size(390, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final theme = CyberTheme.lightTheme;
    if (evidenceFont.isNotEmpty) {
      await tester.runAsync(() async {
        final source = File(evidenceFont);
        final icons = File(
          '${source.parent.parent.path}/MaterialIcons-Regular.otf',
        );
        for (final (family, file) in [
          ('DS01Evidence', source),
          ('MaterialIcons', icons),
        ]) {
          final font = await file.readAsBytes();
          await (FontLoader(
            family,
          )..addFont(Future.value(ByteData.sublistView(font)))).load();
        }
      });
    }
    await tester.pumpWidget(
      MaterialApp(
        theme: evidenceFont.isEmpty
            ? theme
            : theme.copyWith(
                textTheme: theme.textTheme.apply(fontFamily: 'DS01Evidence'),
                textButtonTheme: TextButtonThemeData(
                  style: theme.textButtonTheme.style?.copyWith(
                    textStyle: WidgetStatePropertyAll(
                      theme.textTheme.labelLarge!.copyWith(
                        fontFamily: 'DS01Evidence',
                      ),
                    ),
                  ),
                ),
              ),
        builder: (_, child) => RepaintBoundary(key: evidenceKey, child: child),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      AndroidAppReviewPage(sessionActive: session?.active),
                ),
              ),
              child: const Text('Review fixture'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Review fixture'));
    await tester.pumpAndSettle();
  }

  final start = find.widgetWithText(FilledButton, 'Start security review');
  final consent = find.byKey(const Key('device-review-consent'));

  testWidgets(
    'opening and cancelling the disclosure never invokes native inventory',
    (tester) async {
      messenger.setMockMethodCallHandler(inventory, (call) async {
        calls.add(call);
        return null;
      });
      await openReview(tester);
      await capture(tester, 'consent-fixture');
      expect(tester.widget<FilledButton>(start).onPressed, isNull);
      await tester.tap(consent);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Review fixture'), findsOneWidget);
      expect(calls, isEmpty);
    },
  );

  testWidgets(
    'native counts, permissions, settings, search, and filter use real payload fields',
    (tester) async {
      final nextBatch = Completer<Object?>();
      var batches = 0;
      messenger.setMockMethodCallHandler(inventory, (call) async {
        calls.add(call);
        return switch (call.method) {
          'begin' => {'total': 3, 'limited': true},
          'next' when batches++ == 0 => {
            'processed': 1,
            'apps': [
              {
                'packageName': 'fixture.camera',
                'label': 'Fixture Camera',
                'version': '1.2',
                'kind': 'user',
                'installedAt': 1760000000000,
                'permissions': [
                  {'name': 'android.permission.CAMERA', 'granted': true},
                  {'name': 'fixture.permission.ONE', 'granted': false},
                  {'name': 'fixture.permission.TWO', 'granted': null},
                ],
              },
            ],
          },
          'next' => nextBatch.future,
          _ => null,
        };
      });
      await openReview(tester);
      await tester.tap(consent);
      await tester.pump();
      await tester.tap(start);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(calls.first.method, 'begin');
      expect(calls.first.arguments['consented'], true);
      expect(find.text('Checked 1 of 3 visible apps'), findsOneWidget);

      nextBatch.complete({
        'processed': 3,
        'apps': [
          {
            'packageName': 'fixture.viewer',
            'kind': 'system',
            'permissions': [],
          },
        ],
      });
      await tester.pumpAndSettle();
      expect(find.text('Apps inspected: 2'), findsOneWidget);
      expect(
        find.text('Visible apps that could not be inspected: 1'),
        findsOneWidget,
      );
      expect(find.textContaining('first 500'), findsOneWidget);

      final search = find.byType(TextField);
      await tester.scrollUntilVisible(
        search,
        220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(search, 'viewer');
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('fixture.viewer').first,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Fixture Camera'), findsNothing);
      await tester.enterText(search, '');
      await tester.pumpAndSettle();
      tester.testTextInput.hide();
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byType(DropdownButtonFormField<String>));
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Granted').last);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Fixture Camera'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('fixture.viewer'), findsNothing);
      await tester.tap(find.text('Fixture Camera'));
      await tester.pumpAndSettle();
      await capture(tester, 'permissions-fixture');

      expect(find.text('Version: 1.2'), findsOneWidget);
      expect(find.text('Installer package: Unknown'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('fixture.permission.TWO'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Requested permissions'), findsOneWidget);
      expect(find.text('Granted'), findsOneWidget);
      expect(find.text('Not granted'), findsOneWidget);
      expect(find.text('Unknown'), findsOneWidget);
      final settings = find.text('Manage permissions in Android Settings');
      await tester.ensureVisible(settings);
      await tester.tap(settings);
      await tester.pumpAndSettle();
      expect(calls.last.method, 'settings');
      expect(calls.last.arguments['packageName'], 'fixture.camera');
      expect(
        calls.last.arguments['reviewId'],
        calls.first.arguments['reviewId'],
      );
    },
  );

  testWidgets('cancellation ignores stale work and clears native review', (
    tester,
  ) async {
    final pending = Completer<Object?>();
    messenger.setMockMethodCallHandler(inventory, (call) async {
      calls.add(call);
      return call.method == 'begin' ? pending.future : null;
    });
    await openReview(tester);
    await tester.tap(consent);
    await tester.pump();
    await tester.tap(start);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    pending.complete({'total': 1, 'limited': false});
    await tester.pumpAndSettle();
    expect(calls.map((call) => call.method), ['begin', 'clear']);
    expect(tester.widget<FilledButton>(start).onPressed, isNull);
    expect(find.textContaining('Apps inspected'), findsNothing);
  });

  testWidgets(
    'category review retains a baseline across partial and cancelled scans and clears on sign-out',
    (tester) async {
      final pending = Completer<Object?>();
      final session = CitizenSafetySession();
      var review = 0;
      messenger.setMockMethodCallHandler(inventory, (call) async {
        calls.add(call);
        return switch (call.method) {
          'begin' => {
            'total': ++review == 2 ? 2 : 1,
            'limited': false,
            'sdk': 35,
          },
          'next' when review == 3 => pending.future,
          'next' => {
            'processed': review == 2 ? 2 : 1,
            'apps': [
              {
                'packageName': 'fixture.example',
                'label': 'Permission Test Fixture',
                'kind': 'user',
                'permissions': [
                  {'name': 'android.permission.CAMERA', 'granted': review == 4},
                  {
                    'name': 'android.permission.ACCESS_COARSE_LOCATION',
                    'granted': false,
                  },
                  {
                    'name': 'android.permission.ACCESS_FINE_LOCATION',
                    'granted': false,
                  },
                ],
              },
            ],
          },
          _ => null,
        };
      });

      Future<void> tap(Finder finder, {bool settle = true}) async {
        final scrollable = find.byType(Scrollable).first;
        tester.state<ScrollableState>(scrollable).position.jumpTo(0);
        await tester.pumpAndSettle();
        final visible = finder.hitTestable();
        for (var i = 0; visible.evaluate().isEmpty && i < 14; i++) {
          await tester.drag(scrollable, const Offset(0, -140));
          await tester.pumpAndSettle();
        }
        expect(visible, findsOneWidget);
        await tester.tap(visible);
        if (settle) await tester.pumpAndSettle();
      }

      Future<void> scan({bool settle = true}) async {
        await tap(consent);
        await tap(start, settle: settle);
      }

      await openReview(tester, session: session);
      await scan();
      await tap(find.text('By permission'));
      await tap(find.text('Foreground location'));
      expect(find.text('Requested: 1\nGranted: 0'), findsOneWidget);
      await tap(find.text('Start a new review'));
      await scan();
      expect(find.textContaining('Partial results'), findsOneWidget);
      await tap(find.widgetWithText(ChoiceChip, 'Security Findings'));
      expect(find.text('Apps assessed: 1'), findsOneWidget);
      expect(find.textContaining('Showing earlier findings'), findsOneWidget);
      await tap(find.widgetWithText(ChoiceChip, 'By app'));
      await tap(find.text('Start a new review'));
      await scan(settle: false);
      await tester.pump();
      final cancel = find.widgetWithText(TextButton, 'Cancel');
      await tester.ensureVisible(cancel);
      await tester.tap(cancel);
      await tester.pumpAndSettle();
      pending.complete({'processed': 1, 'apps': []});
      await tester.pumpAndSettle();
      expect(find.text('Apps inspected: 1'), findsOneWidget);
      expect(
        find.textContaining('Previous results are still available'),
        findsOneWidget,
      );
      await tap(find.widgetWithText(ChoiceChip, 'Security Findings'));
      expect(find.textContaining('Showing earlier findings'), findsOneWidget);

      await tap(find.text('Start a new review'));
      await scan();
      await tap(find.text('Changes'));
      await tap(find.text('Newly reported as granted'));
      expect(find.text('Permission Test Fixture'), findsOneWidget);
      session.dispose();
      await tester.pumpAndSettle();
      expect(find.text('Review fixture'), findsOneWidget);
      expect(find.text('Permission Test Fixture'), findsNothing);
      expect(calls.where((call) => call.method == 'clear'), hasLength(4));
    },
  );

  testWidgets(
    'unsupported platforms offer the existing scanner without the inventory',
    (tester) async {
      final session = CitizenSafetySession();
      addTearDown(session.dispose);
      var scannerOpened = false;
      final locale = lookupAppLocalizations(const Locale('en'));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ScanSystemPage(
              session: session,
              onOpenScanner: () => scannerOpened = true,
            ),
          ),
        ),
      );
      await tester.tap(find.text(locale.premiumMobile));
      await tester.pumpAndSettle();
      expect(find.text(locale.deviceReviewUnavailable), findsOneWidget);
      expect(find.text(locale.deviceReviewTitle), findsNothing);
      await tester.tap(find.text(locale.premiumCheckFile));
      expect(scannerOpened, true);
    },
    variant: const TargetPlatformVariant({TargetPlatform.iOS}),
  );
}
