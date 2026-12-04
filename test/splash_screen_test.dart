import 'dart:async';

import 'package:cyberuday/screens/language_selection_screen.dart';
import 'package:cyberuday/screens/splash_screen.dart';
import 'package:cyberuday/widgets/auth_unavailable_notice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('early startup error fails closed and can be retried', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final initial = Completer<void>();
    final retry = Completer<void>();
    var attempts = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: SplashScreen(
          startupInitialization: initial.future,
          retryStartup: () {
            attempts++;
            return retry.future;
          },
        ),
      ),
    );
    initial.completeError(StateError('private initialization details'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(SplashScreen), findsOneWidget);
    await tester.pump(SplashScreen.visibleDuration);
    await tester.pump();
    expect(find.byType(AuthUnavailableNotice), findsOneWidget);
    expect(find.textContaining('private initialization'), findsNothing);
    expect(find.byType(LanguageSelectionScreen), findsNothing);
    await tester.tap(find.text('Try again'));
    await tester.tap(find.text('Try again'));
    expect(attempts, 1);
    retry.complete();
    await tester.pumpAndSettle();
    expect(find.byType(LanguageSelectionScreen), findsOneWidget);
  });

  testWidgets('splash shows the Cyber Uday identity', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: const SplashScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('CYBER UDAY'), findsOneWidget);
    expect(find.text('Your Digital Bodyguard'), findsOneWidget);
    expect(find.text('Preparing your workspace'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('branded splash remains visible for its three-second minimum', (
    WidgetTester tester,
  ) async {
    final Completer<void> initialization = Completer<void>();
    await tester.pumpWidget(
      MaterialApp(
        home: SplashScreen(startupInitialization: initialization.future),
      ),
    );

    await tester.pump(const Duration(seconds: 2, milliseconds: 999));
    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1));
    expect(find.byType(SplashScreen), findsOneWidget);
  });
}
