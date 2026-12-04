import 'dart:typed_data';

import 'package:cyberuday/core/cyber_design_system.dart';
import 'package:cyberuday/l10n/app_localizations.dart';
import 'package:cyberuday/screens/home/pages/threat_scanner_page.dart';
import 'package:cyberuday/services/manual_file_picker.dart';
import 'package:cyberuday/services/manual_file_upload_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget app(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
    theme: CyberTheme.lightTheme,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );

  testWidgets('threat scanner exposes the unified safe intake', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(app(const ThreatScannerPage()));

    expect(find.text('Scan. Detect. Stay Safe.'), findsOneWidget);
    expect(find.text('What would you like to check?'), findsOneWidget);
    expect(find.text('FILE'), findsOneWidget);
    expect(find.text('LINK OR MESSAGE'), findsOneWidget);
    expect(find.text('Choose a file to check'), findsOneWidget);
    expect(find.text('Choose file'), findsOneWidget);
    expect(find.text('Paste a link or message'), findsOneWidget);
    expect(find.text('Check safely'), findsOneWidget);
    expect(find.text('Website or phishing link'), findsNothing);
    expect(find.text('App name or APK source link'), findsNothing);
    expect(find.text('Image or evidence note'), findsNothing);
    expect(find.text('Upload APK'), findsNothing);
    expect(find.text('Upload file'), findsNothing);
    expect(find.text('Submit to virtual team'), findsNothing);
  });

  testWidgets('unified safe intake remains reachable on a mobile viewport', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(app(const ThreatScannerPage()));

    await tester.ensureVisible(find.text('Check safely'));

    expect(find.text('FILE'), findsOneWidget);
    expect(find.text('Check safely'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Choose file invokes the picker and shows the selection', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final _FakePicker picker = _FakePicker(
      ManualPickedFile(
        name: 'screenshot.png',
        sizeBytes: 4,
        mimeType: 'image/png',
        bytes: Uint8List.fromList(const <int>[1, 2, 3, 4]),
      ),
    );
    await tester.pumpWidget(
      app(
        ThreatScannerPage(
          uploadService: ManualFileUploadService(picker: picker),
        ),
      ),
    );

    await tester.ensureVisible(find.text('Choose file'));
    await tester.tap(find.text('Choose file'));
    await tester.pumpAndSettle();

    expect(picker.calls, 1);
    expect(find.text('screenshot.png'), findsOneWidget);
    expect(find.text('File type: Image\nFile size: 4 B'), findsOneWidget);
    expect(find.text('Check safely'), findsOneWidget);
    expect(find.text('Change file'), findsOneWidget);

    await tester.tap(find.text('Change file'));
    await tester.pumpAndSettle();

    expect(find.text('screenshot.png'), findsNothing);
    expect(find.text('Choose file'), findsOneWidget);
  });

  testWidgets('cancel closes silently without a failure snackbar', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final _FakePicker picker = _FakePicker(null);
    await tester.pumpWidget(
      app(
        ThreatScannerPage(
          uploadService: ManualFileUploadService(picker: picker),
        ),
      ),
    );

    await tester.ensureVisible(find.text('Choose file'));
    await tester.tap(find.text('Choose file'));
    await tester.pumpAndSettle();

    expect(picker.calls, 1);
    expect(
      find.text('Cyber Uday could not open the file chooser.'),
      findsNothing,
    );
  });
}

class _FakePicker implements ManualFilePicker {
  _FakePicker(this.file);

  final ManualPickedFile? file;
  int calls = 0;

  @override
  Future<ManualPickedFile?> pickFile({
    required bool apkOnly,
    required int maxBytes,
  }) async {
    calls++;
    return file;
  }
}
