import 'package:cyberuday/core/cyber_design_system.dart';
import 'package:cyberuday/screens/home/pages/developers_page.dart';
import 'package:cyberuday/screens/home/widgets/premium_citizen_style.dart';
import 'package:cyberuday/services/localization_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final localization = LocalizationService.instance;
  const page = DevelopersPage(standalone: true);
  const dialogKey = ValueKey('developer-profile-dialog');

  setUp(() => localization.setLocale('en'));
  tearDown(() => localization.setLocale('en'));

  Future<void> size(WidgetTester tester, Size value) async {
    await tester.binding.setSurfaceSize(value);
    addTearDown(() => tester.binding.setSurfaceSize(null));
  }

  testWidgets(
    'founder is featured, real count is displayed, and cards open profiles',
    (tester) async {
      await size(tester, const Size(1160, 1024));
      await tester.pumpWidget(
        MaterialApp(theme: CyberTheme.lightTheme, home: page),
      );
      await tester.pumpAndSettle();

      expect(find.text('Building a safer digital tomorrow.'), findsOneWidget);
      expect(find.text('6 team members'), findsOneWidget);
      expect(find.byType(CitizenSurface), findsNWidgets(6));
      final founder = find.text('Cyber Uday Studio');
      final firstEngineer = find.text('Backend Engineering');
      expect(
        tester.getTopLeft(founder).dy,
        lessThan(tester.getTopLeft(firstEngineer).dy),
      );
      expect(
        tester.getTopLeft(firstEngineer).dy,
        tester.getTopLeft(find.text('Intelligent Interfaces')).dy,
      );

      await tester.tap(founder);
      await tester.pumpAndSettle();
      expect(find.byKey(dialogKey), findsOneWidget);
      expect(
        find.descendant(of: find.byKey(dialogKey), matching: find.byType(TextButton)),
        findsNothing,
      );
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      final yadnesh = find.text('Flutter Development');
      await tester.ensureVisible(yadnesh);
      await tester.tap(yadnesh);
      await tester.pumpAndSettle();
      final profile = find.byKey(dialogKey);
      expect(find.descendant(of: profile, matching: yadnesh), findsOneWidget);
      expect(
        find.descendant(of: profile, matching: find.text('Flutter Developer')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: profile, matching: find.byType(TextButton)),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('tablet uses two columns between founder and mobile layouts', (
    tester,
  ) async {
    await size(tester, const Size(768, 1024));
    await tester.pumpWidget(const MaterialApp(home: page));
    await tester.pumpAndSettle();
    final first = tester.getTopLeft(find.text('Backend Engineering'));
    final second = tester.getTopLeft(find.text('Intelligent Interfaces'));
    final third = tester.getTopLeft(find.text('Product Design'));
    expect(second.dy, first.dy);
    expect(second.dx, greaterThan(first.dx));
    expect(third.dy, greaterThan(first.dy));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'dark mobile theme supports Hindi and Marathi without page animations',
    (tester) async {
      await size(tester, const Size(390, 760));
      localization.setLocale('hi');
      await tester.pumpWidget(
        MaterialApp(
          theme: CyberTheme.darkTheme,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(disableAnimations: true, highContrast: true),
            child: child!,
          ),
          home: page,
        ),
      );
      expect(find.byKey(const ValueKey('developer-reveal-0')), findsNothing);
      expect(find.text('इंजीनियरिंग टीम से मिलें'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Flutter Development'), 270);
      expect(find.text('Flutter डेवलपर'), findsOneWidget);
      localization.setLocale('mr');
      await tester.pumpAndSettle();
      expect(find.text('Flutter डेव्हलपर'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('hero starts before the last card and both settle', (
    tester,
  ) async {
    await size(tester, const Size(1160, 1024));
    await tester.pumpWidget(const MaterialApp(home: page));
    await tester.pump(const Duration(milliseconds: 110));
    double opacity(int slot) => tester
        .widget<Opacity>(
          find
              .descendant(
                of: find.byKey(ValueKey('developer-reveal-$slot')),
                matching: find.byType(Opacity),
              )
              .first,
        )
        .opacity;
    expect(opacity(0), greaterThan(0));
    expect(opacity(6), 0);
    await tester.pumpAndSettle();
    expect(opacity(0), 1);
    expect(opacity(6), 1);
  });
}
