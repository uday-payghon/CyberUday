import 'package:cyberuday/core/cyber_branding.dart';
import 'package:cyberuday/core/cyber_design_system.dart';
import 'package:cyberuday/screens/login_screen.dart';
import 'package:cyberuday/screens/signup_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('product theme and browser title have one release contract', () {
    expect(CyberTheme.lightTheme.brightness, Brightness.light);
    expect(cyberUdayBrowserTitle, 'Cyber Uday – A Digital Bodyguard');
  });

  testWidgets('login respects the selected dark theme', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: ThemeData.dark(), home: const LoginScreen()),
    );

    final field = tester.element(find.byType(TextField).first);
    expect(Theme.of(field).brightness, Brightness.dark);
  });

  testWidgets('sign up respects the selected dark theme', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: ThemeData.dark(), home: const SignUpScreen()),
    );

    final field = tester.element(find.byType(TextField).first);
    expect(Theme.of(field).brightness, Brightness.dark);
  });
}
