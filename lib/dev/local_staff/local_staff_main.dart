// Explicit local entrypoint. Release/flag-off/non-loopback exits before Auth/HTTP.
import 'package:flutter/material.dart';
import '../../core/cyber_design_system.dart';
import '../../l10n/app_localizations.dart';
import '../../screens/login_screen.dart';
import '../../screens/portals/portal_routes.dart';
import '../../services/language_preference_service.dart';
import '../../services/localization_service.dart';
import 'local_staff_integration.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final enabled = await LocalStaffIntegration.instance.initialize();
  if (!enabled) {
    runApp(
      const MaterialApp(
        home: Scaffold(body: Center(child: Text('Integration unavailable'))),
      ),
    );
    return;
  }
  await LanguagePreferenceService.instance.load();
  runApp(
    ValueListenableBuilder<String>(
      valueListenable: LocalizationService.instance.currentLocale,
      builder: (_, code, _) => MaterialApp(
        title: 'Cyber Uday - Local staff integration',
        theme: CyberTheme.lightTheme,
        themeMode: ThemeMode.light,
        locale: Locale(code),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routes: {...PortalRoutes.builders, '/': (_) => const LoginScreen()},
        onGenerateInitialRoutes: (name) =>
            PortalRoutes.initialRoutes(name, const LoginScreen()),
        onGenerateRoute: PortalRoutes.restrictedRoute,
      ),
    ),
  );
}
