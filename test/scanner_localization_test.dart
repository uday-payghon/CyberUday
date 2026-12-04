import 'package:cyberuday/core/cyber_design_system.dart';
import 'package:cyberuday/l10n/app_localizations.dart';
import 'package:cyberuday/models/incoming_share_payload.dart';
import 'package:cyberuday/screens/home/pages/threat_scanner_page.dart';
import 'package:cyberuday/screens/share_to_scan_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget app(Widget child, Locale locale) => MaterialApp(
    theme: CyberTheme.lightTheme,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );

  final IncomingSharePayload sharedLink =
      IncomingSharePayload.fromPlatformMap(<Object?, Object?>{
        'id': 'localized-share',
        'receivedAt': 1,
        'text': 'https://example.test/login',
        'items': const <Object?>[],
      });

  testWidgets('scanner uses English generated copy', (tester) async {
    await tester.pumpWidget(app(const ThreatScannerPage(), const Locale('en')));
    expect(find.text('Scan. Detect. Stay Safe.'), findsOneWidget);
    expect(find.text('Check safely'), findsOneWidget);
    expect(find.text('Nothing is installed or opened.'), findsOneWidget);
  });

  testWidgets('scanner uses Hindi generated copy', (tester) async {
    await tester.pumpWidget(app(const ThreatScannerPage(), const Locale('hi')));
    expect(find.text('जाँचें। पहचानें। सुरक्षित रहें।'), findsOneWidget);
    expect(find.text('सुरक्षित जाँचें'), findsOneWidget);
  });

  testWidgets('scanner uses Marathi generated copy', (tester) async {
    await tester.pumpWidget(app(const ThreatScannerPage(), const Locale('mr')));
    expect(find.text('तपासा. ओळखा. सुरक्षित राहा.'), findsOneWidget);
    expect(find.text('सुरक्षितपणे तपासा'), findsOneWidget);
  });

  testWidgets('share-to-scan uses Hindi visible and semantic copy', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(ShareToScanScreen(payload: sharedLink), const Locale('hi')),
    );
    expect(find.text('खोलने से पहले इसे जाँचें।'), findsOneWidget);
    expect(find.text('सुरक्षित जाँचें'), findsOneWidget);
    expect(find.bySemanticsLabel('अभी नहीं'), findsWidgets);
    expect(find.text('https://example.test/login'), findsOneWidget);
  });

  testWidgets('share-to-scan uses Marathi copy', (tester) async {
    await tester.pumpWidget(
      app(ShareToScanScreen(payload: sharedLink), const Locale('mr')),
    );
    expect(find.text('उघडण्यापूर्वी हे तपासा.'), findsOneWidget);
    expect(find.text('सुरक्षितपणे तपासा'), findsOneWidget);
  });

  test(
    'scanner catalogue contains translated values for all active languages',
    () {
      final AppLocalizations english = lookupAppLocalizations(
        const Locale('en'),
      );
      final AppLocalizations hindi = lookupAppLocalizations(const Locale('hi'));
      final AppLocalizations marathi = lookupAppLocalizations(
        const Locale('mr'),
      );
      expect(hindi.scannerCheckSafely, isNot(english.scannerCheckSafely));
      expect(marathi.scannerCheckSafely, isNot(english.scannerCheckSafely));
      expect(hindi.shareHeading, isNot(english.shareHeading));
      expect(marathi.shareHeading, isNot(english.shareHeading));
    },
  );
}
