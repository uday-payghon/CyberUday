import 'dart:convert';
import 'dart:typed_data';
import 'package:cyberuday/core/cyber_design_system.dart';
import 'package:cyberuday/l10n/app_localizations.dart';
import 'package:cyberuday/models/local_report_draft.dart';
import 'package:cyberuday/screens/home/pages/report_crime_page.dart';
import 'package:cyberuday/screens/home/pages/threat_scanner_page.dart';
import 'package:cyberuday/services/local_report_draft_store.dart';
import 'package:cyberuday/services/manual_file_picker.dart';
import 'package:cyberuday/services/localization_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EvidencePicker implements ManualFilePicker {
  @override
  Future<ManualPickedFile?> pickFile({
    required bool apkOnly,
    required int maxBytes,
  }) async {
    final bytes = Uint8List.fromList(utf8.encode('Harmless local evidence'));
    return ManualPickedFile(
      name: 'test-note.txt',
      sizeBytes: bytes.length,
      bytes: bytes,
    );
  }
}

Widget app(Widget page) => MaterialApp(
  theme: CyberTheme.lightTheme,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: page),
);
Future<void> tap(WidgetTester t, String label) async {
  final f = find.text(label).last;
  await t.ensureVisible(f);
  await t.tap(f);
  await t.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LocalizationService.instance.setLocale('en');
  });
  Future<void> prepare(WidgetTester t) async {
    t.view.physicalSize = const Size(1200, 1800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
  }

  testWidgets(
    'unsupported PDF shows a specific error without clearing Unicode',
    (t) async {
      await prepare(t);
      await t.pumpWidget(
        app(
          ReportCrimePage(
            exportPdf: (_) async {
              throw const FormatException('unsupported glyph');
            },
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField).first, 'नमस्ते सुरक्षित मसौदा');
      await tap(t, 'Generate PDF report');
      expect(find.text('नमस्ते सुरक्षित मसौदा'), findsOneWidget);
      expect(
        find.textContaining(
          'PDF export currently supports basic Latin text only.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'real scanner hands off original input, not a later unscanned edit',
    (t) async {
      await prepare(t);
      ScanReportSnapshot? snapshot;
      await t.pumpWidget(
        app(ThreatScannerPage(onCreateReport: (s) => snapshot = s)),
      );
      await t.enterText(find.byType(TextField).first, 'https://example.com/');
      await tap(t, 'Check safely');
      expect(find.text('Create report from this scan'), findsOneWidget);
      await t.enterText(find.byType(TextField).first, 'unscanned later edit');
      await tap(t, 'Create report from this scan');
      expect(snapshot, isNotNull);
      expect(snapshot!.summary, contains('https://example.com/'));
      expect(snapshot!.summary, isNot(contains('unscanned later edit')));
      expect(snapshot!.limitations, isNotEmpty);
    },
  );
  testWidgets(
    'report attaches, saves, reopens, edits and exports current local draft',
    (t) async {
      await prepare(t);
      final store = LocalReportDraftStore(ownerScope: 'synthetic-citizen');
      Map<String, dynamic>? pdf;
      String? evidenceName, evidenceMime;
      Uint8List? evidenceBytes;
      Widget page() => app(
        ReportCrimePage(
          draftStore: store,
          evidencePicker: EvidencePicker(),
          exportPdf: (m) async {
            pdf = m;
          },
          exportEvidence: (name, bytes, mime) async {
            evidenceName = name;
            evidenceBytes = bytes;
            evidenceMime = mime;
          },
        ),
      );
      await t.pumpWidget(page());
      await t.pumpAndSettle();
      await t.enterText(
        find.byType(TextField).first,
        'Harmless incident details',
      );
      await tap(t, 'Attach local evidence');
      expect(find.text('test-note.txt'), findsOneWidget);
      await tap(t, 'Download evidence file');
      expect(evidenceName, 'test-note.txt');
      expect(evidenceMime, 'text/plain');
      expect(utf8.decode(evidenceBytes!), 'Harmless local evidence');
      await t.ensureVisible(find.byType(CheckboxListTile));
      await t.tap(find.byType(CheckboxListTile));
      await t.pumpAndSettle();
      await tap(t, 'Keep draft for this session');
      expect(
        (await store.list()).single.attachments.single.name,
        'test-note.txt',
      );
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(page());
      await t.pumpAndSettle();
      await tap(t, 'Harmless incident details');
      expect(find.text('test-note.txt'), findsOneWidget);
      await t.enterText(find.byType(TextField).first, 'Edited local incident');
      await t.pump();
      expect(
        find.text(
          'Unsaved edits. Keep this draft in the current session before leaving this page.',
        ),
        findsOneWidget,
      );
      await tap(t, 'Generate PDF report');
      expect(pdf!['description'], 'Edited local incident');
      expect(pdf!['evidence'], contains('SHA-256'));
      expect(pdf!['evidence'], isNot(contains('Harmless local evidence')));
    },
  );
  testWidgets('save requires privacy consent and a valid description', (
    t,
  ) async {
    await prepare(t);
    final store = LocalReportDraftStore(ownerScope: 'synthetic');
    await t.pumpWidget(app(ReportCrimePage(draftStore: store)));
    await t.pumpAndSettle();
    await tap(t, 'Keep draft for this session');
    expect(await store.list(), isEmpty);
    await t.ensureVisible(find.byType(CheckboxListTile));
    await t.tap(find.byType(CheckboxListTile));
    await t.pumpAndSettle();
    await tap(t, 'Keep draft for this session');
    expect(
      find.text(
        'Describe the incident first. Keep each text field within 10,000 characters.',
      ),
      findsOneWidget,
    );
    expect(await store.list(), isEmpty);
  });
}
