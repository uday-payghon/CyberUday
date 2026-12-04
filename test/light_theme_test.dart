import 'package:cyberuday/main.dart';
import 'package:cyberuday/screens/splash_screen.dart';
import 'package:cyberuday/services/citizen_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('application keeps light as default and exposes a dark scheme', (
    WidgetTester tester,
  ) async {
    CitizenPreferenceStore.instance.value = CitizenPreferenceStore.defaults;
    await tester.pumpWidget(const CyberUApp());

    final MaterialApp app = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );
    expect(app.theme?.brightness, Brightness.light);
    expect(app.darkTheme?.brightness, Brightness.dark);
    expect(app.themeMode, ThemeMode.light);
    expect(
      Theme.of(tester.element(find.byType(SplashScreen))).brightness,
      Brightness.light,
    );
  });
}
