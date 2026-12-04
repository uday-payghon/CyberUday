import 'package:cyberuday/core/cyber_design_system.dart';
import 'package:cyberuday/screens/home/pages/cyber_news_page.dart';
import 'package:cyberuday/services/citizen_firebase_boundary.dart';
import 'package:cyberuday/services/localization_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'unavailable exception contains no implementation/credential details',
    () {
      expect(
        const CitizenFirebaseUnavailable().toString(),
        'Citizen cloud data is unavailable in this beta.',
      );
    },
  );
  testWidgets(
    'news dependency failure is not silently an empty or successful feed',
    (tester) async {
      LocalizationService.instance.setLocale('en');
      await tester.pumpWidget(
        MaterialApp(
          theme: CyberTheme.lightTheme,
          home: Scaffold(
            body: RecentNewsCard(
              newsStream: Stream.error(const CitizenFirebaseUnavailable()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(
          LocalizationService.instance.translate('dashboard_action_failed'),
        ),
        findsOneWidget,
      );
      expect(
        find.text(LocalizationService.instance.translate('news_empty')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
