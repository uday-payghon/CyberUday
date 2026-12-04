// Actual release-mode no-SDK-access probe, never the production entrypoint.
import 'package:cyberuday/services/firebase_service.dart';
import 'package:cyberuday/services/citizen_firebase_boundary.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cyberuday/l10n/app_localizations.dart';
import 'package:cyberuday/screens/home/pages/report_crime_page.dart';
import 'package:cyberuday/screens/home/pages/threat_scanner_page.dart';
import 'package:cyberuday/screens/portals/portal_routes.dart';
import 'package:cyberuday/dev/team_portal/team_demo_workspace.dart';
import 'package:cyberuday/dev/portal_demo/cell_demo_screen.dart';
import 'package:cyberuday/dev/local_staff/local_staff_integration.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kReleaseMode) throw StateError('Release probe only.');
  if (TeamDemoWorkspace.instance.begin() ||
      cellDemoSession.begin() ||
      await LocalStaffIntegration.instance.initialize()) {
    throw StateError('Release privilege gate failed.');
  }
  final service = FirebaseService.instance;
  for (final write in <Future<Object?> Function()>[
    () => service.submitReport({}),
    () => service.submitThreat({}),
    () => service.logEmergencyAction('synthetic', {}),
    () => service.connectBankPermission({}),
    () => service.submitNews({}),
  ]) {
    try {
      await write();
      throw StateError('Unexpected persistence success.');
    } on CitizenFirebaseUnavailable {
      /* Expected before SDK access. */
    }
  }
  for (final read in <Stream<Object?>>[
    service.getUserBankPermission(),
    service.getCyberNews(),
    service.getUserConnectedBanksCount(),
    service.getUserData(),
  ]) {
    try {
      await read.toList();
      throw StateError('Unexpected Firebase read.');
    } on CitizenFirebaseUnavailable {
      /* Expected before SDK access. */
    }
  }
  if (Firebase.apps.isNotEmpty) {
    throw StateError('Firebase unexpectedly initialized.');
  }
  runApp(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      onGenerateRoute: PortalRoutes.restrictedRoute,
      routes: {
        ...PortalRoutes.builders,
        '/scanner': (_) => const Scaffold(body: ThreatScannerPage()),
        '/report': (_) => const Scaffold(body: ReportCrimePage()),
      },
      home: Scaffold(
        body: Text(
          'Release data boundary passed: 9 operations denied before Firebase',
        ),
      ),
    ),
  );
}
