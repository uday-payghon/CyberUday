import 'dart:convert';
import 'package:cyberuday/core/cyber_design_system.dart';
import 'package:cyberuday/l10n/app_localizations.dart';
import 'package:cyberuday/screens/home/pages/report_crime_page.dart';
import 'package:cyberuday/screens/home/pages/dashboard_page.dart';
import 'package:cyberuday/screens/home/pages/threat_scanner_page.dart';
import 'package:cyberuday/services/citizen_firebase_boundary.dart';
import 'package:cyberuday/services/firebase_service.dart';
import 'package:cyberuday/services/localization_service.dart';
import 'package:cyberuday/services/pdf_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> prepare(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    LocalizationService.instance.setLocale('en');
  }

  Widget app(Widget child) => MaterialApp(
    theme: CyberTheme.lightTheme,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
  test(
    'explicit disable flag denies methods and cloud streams before SDK initialization',
    () async {
      expect(CitizenFirebaseBoundary.cloudDisabled, isTrue);
      await expectLater(
        FirebaseService.instance.submitReport({}),
        throwsA(isA<CitizenFirebaseUnavailable>()),
      );
      await expectLater(
        FirebaseService.instance.submitThreat({}),
        throwsA(isA<CitizenFirebaseUnavailable>()),
      );
      await expectLater(
        FirebaseService.instance.getUserData().toList(),
        throwsA(isA<CitizenFirebaseUnavailable>()),
      );
      await expectLater(
        FirebaseService.instance.getAllReports().toList(),
        throwsA(isA<LegacyAdminAccessDisabled>()),
      );
      expect(Firebase.apps, isEmpty);
    },
  );
  testWidgets(
    'report entry shows unavailable submission/history and never exposes destination buttons',
    (tester) async {
      for (final locale in ['en', 'hi', 'mr']) {
        LocalizationService.instance.setLocale(locale);
        await tester.pumpWidget(app(const ReportCrimePage()));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('beta-submission-unavailable')),
          findsOneWidget,
        );
        expect(
          find.text(
            LocalizationService.instance.translate('report_submit_team'),
          ),
          findsNothing,
        );
        expect(
          find.text(
            LocalizationService.instance.translate('report_submit_cell'),
          ),
          findsNothing,
        );
        expect(Firebase.apps, isEmpty);
      }
      LocalizationService.instance.setLocale('en');
    },
  );
  testWidgets(
    'draft remains local; repeated PDF exports use current content, not stale cache',
    (tester) async {
      await prepare(tester);
      final exports = <Map<String, dynamic>>[];
      await tester.pumpWidget(
        app(
          ReportCrimePage(
            exportPdf: (draft) async => exports.add(Map.of(draft)),
          ),
        ),
      );
      await tester.enterText(
        find.byType(TextField).first,
        'Harmless first draft',
      );
      final button = find.text(
        LocalizationService.instance.translate('report_generate_pdf'),
      );
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField).first,
        'Harmless revised draft',
      );
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(exports.map((x) => x['description']), [
        'Harmless first draft',
        'Harmless revised draft',
      ]);
      expect((exports.first['id'] as String).length, greaterThanOrEqualTo(10));
      expect(exports.every((x) => x['id'] == exports.first['id']), isTrue);
      expect(Firebase.apps, isEmpty);
    },
  );
  testWidgets('export failure does not clear draft or claim saving', (
    tester,
  ) async {
    await prepare(tester);
    await tester.pumpWidget(
      app(
        ReportCrimePage(
          exportPdf: (_) async => throw StateError('test failure'),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField).first, 'Retained draft');
    final b = find.text(
      LocalizationService.instance.translate('report_generate_pdf'),
    );
    await tester.ensureVisible(b);
    await tester.tap(b);
    await tester.pumpAndSettle();
    expect(find.textContaining('could not be exported'), findsOneWidget);
    expect(find.text('Retained draft'), findsOneWidget);
  });
  test('unsupported PDF glyphs reject without silent data loss', () async {
    await expectLater(
      PdfService.buildReportPdf({'description': 'नमस्ते'}),
      throwsFormatException,
    );
  });
  testWidgets(
    'dashboard does not pretend unavailable cloud history is an empty feed',
    (tester) async {
      await prepare(tester);
      await tester.pumpWidget(
        app(
          DashboardPage(
            user: null,
            onNavigate: (_) {},
            latestNewsFuture: Future.value([]),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text(
          'Cloud report history is not available in this beta. Local PDF exports are not cloud records.',
        ),
        300,
      );
      expect(
        find.text(
          'Cloud report history is not available in this beta. Local PDF exports are not cloud records.',
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining('submit a report to get started'),
        findsNothing,
      );
      expect(Firebase.apps, isEmpty);
    },
  );
  test('PDF generation produces actual local PDF bytes', () async {
    final bytes = await PdfService.buildReportPdf({
      'id': 'Draft',
      'description': 'Harmless PDF fixture',
      'type': 'Cybercrime Draft',
    });
    expect(ascii.decode(bytes.take(5).toList()), '%PDF-');
    expect(bytes.length, greaterThan(500));
    expect(Firebase.apps, isEmpty);
  });
  testWidgets(
    'scanner save explains unavailable cloud before looking up a Firebase user',
    (tester) async {
      await prepare(tester);
      await tester.pumpWidget(app(const ThreatScannerPage()));
      await tester.enterText(
        find.byType(TextField).first,
        'A harmless synthetic message.',
      );
      await tester.ensureVisible(find.text('Check safely'));
      await tester.tap(find.text('Check safely'));
      await tester.pumpAndSettle();
      final save = find.text('Save report');
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Cloud saving is not available in this beta. You can keep a local draft or export a PDF.',
        ),
        findsOneWidget,
      );
      expect(find.text('Export local PDF'), findsOneWidget);
      expect(Firebase.apps, isEmpty);
    },
  );
}
