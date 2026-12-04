import 'dart:async';

import 'package:cyberuday/screens/auth_gate.dart';
import 'package:cyberuday/screens/home_screen.dart';
import 'package:cyberuday/screens/login_screen.dart';
import 'package:cyberuday/services/onboarding_preference_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('auth stream errors fail closed and retry can restore login', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      OnboardingPreferenceService.completionKey: true,
    });
    final first = StreamController<User?>();
    final second = StreamController<User?>();
    addTearDown(first.close);
    addTearDown(second.close);
    var subscriptions = 0;
    Stream<User?> watch() =>
        ++subscriptions == 1 ? first.stream : second.stream;

    await tester.pumpWidget(MaterialApp(home: AuthGate(watchSession: watch)));
    await tester.pump();
    first.addError(StateError('private Firebase SDK details'));
    await tester.pumpAndSettle();
    expect(find.text('Sign-in is temporarily unavailable'), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.textContaining('private Firebase'), findsNothing);

    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pump();
    expect(subscriptions, 2);
    second.add(null);
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);

    await tester.pumpWidget(MaterialApp(home: AuthGate(watchSession: watch)));
    await tester.pumpAndSettle();
    expect(
      subscriptions,
      2,
      reason: 'A rebuild does not reattach Firebase Auth.',
    );
    expect(find.byType(LoginScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
