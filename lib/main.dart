import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'core/cyber_design_system.dart';
import 'l10n/app_localizations.dart';
import 'models/incoming_share_payload.dart';
import 'services/auth_service.dart';
import 'services/app_check_service.dart';
import 'screens/splash_screen.dart';
import 'screens/share_to_scan_screen.dart';
import 'screens/portals/portal_routes.dart';
import 'services/incoming_share_service.dart';
import 'services/localization_service.dart';
import 'services/language_preference_service.dart';
import 'services/citizen_preferences.dart';
import 'theme/app_theme.dart';
import 'core/cyber_branding.dart';
import 'services/browser_title.dart';
import 'services/url_threat_analysis_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final Future<void> startupInitialization = _initializeStartup();
  // Dedicated deep links may skip SplashScreen, which handles this error on
  // the citizen route. Attach a listener even when no splash is mounted.
  unawaited(startupInitialization.then<void>((_) {}, onError: (Object _) {}));
  runApp(CyberUApp(startupInitialization: startupInitialization));
}

/// Starts the work required before the app becomes usable without delaying the
/// first branded Flutter frame. SplashScreen still waits for completion before
/// routing to an authentication or protected surface.
Future<void> _initializeStartup() async {
  // Deep-linked portal logins bypass SplashScreen's language resolution.
  await LanguagePreferenceService.instance.load();
  await CitizenPreferenceStore.instance.load();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await AppCheckService.instance.initialize();
  await Future.wait<void>(<Future<void>>[
    PublicSuffixDomainParser.initialize(),
    AuthService.instance.initializePersistence(),
    IncomingShareService.instance.initialize(),
  ]);
}

class CyberUApp extends StatefulWidget {
  const CyberUApp({super.key, this.startupInitialization});

  final Future<void>? startupInitialization;

  @override
  State<CyberUApp> createState() => _CyberUAppState();
}

class _CyberUAppState extends State<CyberUApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  late Future<void>? _startupInitialization = widget.startupInitialization;
  StreamSubscription<IncomingSharePayload>? _liveShareSubscription;
  bool _isPresentingShare = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      applyCyberUdayBrowserTitle();
    });
    _liveShareSubscription = IncomingShareService.instance.liveShares.listen(
      _presentLiveShare,
    );
  }

  @override
  void dispose() {
    _liveShareSubscription?.cancel();
    super.dispose();
  }

  Future<void> _presentLiveShare(IncomingSharePayload payload) async {
    if (_isPresentingShare) return;
    _isPresentingShare = true;
    try {
      await Future<void>.delayed(Duration.zero);
      final NavigatorState? navigator = _navigatorKey.currentState;
      if (navigator == null || !mounted) return;
      await navigator.push<void>(
        MaterialPageRoute<void>(
          builder: (_) => ShareToScanScreen(payload: payload),
        ),
      );
    } finally {
      _isPresentingShare = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: LocalizationService.instance.currentLocale,
      builder: (context, localeCode, child) {
        final bool isSupported = AppLocalizations.supportedLocales.any(
          (locale) => locale.languageCode == localeCode,
        );
        return ValueListenableBuilder<CitizenPreferences>(
          valueListenable: CitizenPreferenceStore.instance,
          builder: (context, prefs, _) => MaterialApp(
            navigatorKey: _navigatorKey,
            title: cyberUdayBrowserTitle,
            debugShowCheckedModeBanner: false,
            theme: prefs.highContrast
                ? CyberTheme.highContrast(AppTheme.lightTheme)
                : AppTheme.lightTheme,
            darkTheme: prefs.highContrast
                ? CyberTheme.highContrast(CyberTheme.darkTheme)
                : CyberTheme.darkTheme,
            highContrastTheme: CyberTheme.highContrast(AppTheme.lightTheme),
            highContrastDarkTheme: CyberTheme.highContrast(
              CyberTheme.darkTheme,
            ),
            themeMode: prefs.theme,
            themeAnimationDuration:
                prefs.reduceMotion ||
                    (MediaQuery.maybeOf(context)?.disableAnimations ??
                        WidgetsBinding
                            .instance
                            .platformDispatcher
                            .accessibilityFeatures
                            .disableAnimations)
                ? Duration.zero
                : CyberMotion.standard,
            locale: isSupported ? Locale(localeCode) : const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routes: {...PortalRoutes.builders, '/': (_) => _citizenSplash()},
            onGenerateInitialRoutes: (name) =>
                PortalRoutes.initialRoutes(name, _citizenSplash()),
            onGenerateRoute: PortalRoutes.restrictedRoute,
            builder: (context, child) => CitizenPreferenceStore.mediaOverrides(
              context,
              CyberAmbientPointer(child: child ?? const SizedBox.shrink()),
              prefs,
            ),
          ),
        );
      },
    );
  }

  Widget _citizenSplash() => SplashScreen(
    startupInitialization: _startupInitialization,
    retryStartup: () => _startupInitialization = _initializeStartup(),
  );
}
