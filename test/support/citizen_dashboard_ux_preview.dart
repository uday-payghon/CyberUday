// Isolated local UI verification only. No authentication or production route.
import 'package:cyberuday/core/cyber_design_system.dart';
import 'package:cyberuday/l10n/app_localizations.dart';
import 'package:cyberuday/screens/home_screen.dart';
import 'package:cyberuday/services/citizen_firebase_boundary.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

void main() {
  if (!kDebugMode ||
      !CitizenFirebaseBoundary.cloudDisabled ||
      (Uri.base.host != '127.0.0.1' && Uri.base.host != 'localhost')) {
    throw StateError('Local UI preview requires a debug, loopback-only build.');
  }
  runApp(
    MaterialApp(
      title: 'Cyber Uday - Local UI Preview (not signed in)',
      debugShowCheckedModeBanner: false,
      theme: CyberTheme.lightTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: HomeScreen(
        currentUser: () => null,
        latestNewsFuture: Future.value(const []),
      ),
    ),
  );
}
