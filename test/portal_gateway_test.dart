import 'package:cyberuday/l10n/app_localizations.dart';
import 'package:cyberuday/screens/portals/portal_routes.dart';
import 'package:cyberuday/screens/portals/portal_screens.dart';
import 'package:cyberuday/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Keep coverage of the preserved synthetic components as isolated fixtures.
// These preview routes are no longer registered by the application.
final demoBuilders = <String, WidgetBuilder>{
  PortalRoutes.gateway: (_) => const PortalGatewayScreen(),
  PortalRoutes.teamDemo: (_) => const PortalDemoScreen(),
  PortalRoutes.cellProposal: (_) => const PortalDemoScreen(collaboration: true),
};

Widget app({String locale = 'en', String? route, Widget? home}) => MaterialApp(
  theme: AppTheme.lightTheme,
  locale: Locale(locale),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  routes: {
    ...demoBuilders,
    if (route != null) '/': (_) => const Text('Existing citizen launch'),
  },
  initialRoute: route,
  onGenerateInitialRoutes: route == null
      ? null
      : (name) => [
          MaterialPageRoute<void>(
            settings: RouteSettings(name: name),
            builder: demoBuilders[name]!,
          ),
        ],
  home: route == null ? home ?? const Text('Existing citizen launch') : null,
);

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('citizen gateway round trip preserves the existing route', (
    tester,
  ) async {
    var visits = 0;
    await tester.pumpWidget(
      app(
        home: Builder(
          builder: (context) {
            return Scaffold(
              body: TextButton(
                onPressed: () {
                  visits++;
                  Navigator.pushNamed(context, PortalRoutes.gateway);
                },
                child: const Text('Citizen gateway entry'),
              ),
            );
          },
        ),
      ),
    );
    await tapVisible(tester, find.text('Citizen gateway entry'));
    expect(find.byType(PortalGatewayScreen), findsOneWidget);
    await tapVisible(tester, find.text('Continue to Citizen Portal'));
    expect(find.text('Citizen gateway entry'), findsOneWidget);
    expect(visits, 1);
  });

  testWidgets(
    'gateway opens both demos and returns without operational actions',
    (tester) async {
      await tester.pumpWidget(app(route: PortalRoutes.gateway));
      await tester.pumpAndSettle();
      for (final label in ['View demonstration', 'View proposal']) {
        await tapVisible(tester, find.text(label));
        expect(find.byType(PortalDemoScreen), findsOneWidget);
        final action = tester.widget<OutlinedButton>(
          find.byType(OutlinedButton),
        );
        expect(action.onPressed, isNull);
        await tapVisible(tester, find.text('View sample details'));
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(find.text('DEMO-REF-001'), findsOneWidget);
        await tapVisible(tester, find.text('Close'));
        await tester.tap(find.byTooltip('Back to Portal Gateway').first);
        await tester.pumpAndSettle();
        expect(find.byType(PortalGatewayScreen), findsOneWidget);
      }
    },
  );

  testWidgets(
    'direct preview routes do not launch citizen flow or grant access',
    (tester) async {
      for (final route in [PortalRoutes.teamDemo, PortalRoutes.cellProposal]) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(app(route: route));
        await tester.pumpAndSettle();
        expect(find.text('Existing citizen launch'), findsNothing);
        expect(find.byType(PortalDemoScreen), findsOneWidget);
        await tester.tap(find.byTooltip('Back to Portal Gateway').first);
        await tester.pumpAndSettle();
        expect(find.text('Existing citizen launch'), findsOneWidget);
      }
      expect(
        PortalRoutes.builders.keys,
        unorderedEquals([
          '/login/team',
          '/login/cyber-cell',
          '/team/demo',
          '/cyber-cell/demo',
        ]),
      );
    },
  );

  testWidgets(
    'English Hindi Marathi screens and sections fit mobile and desktop',
    (tester) async {
      addTearDown(() => tester.binding.setSurfaceSize(null));
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      for (final locale in ['en', 'hi', 'mr']) {
        final l = lookupAppLocalizations(Locale(locale));
        expect(l.portalGateway, isNotEmpty);
        if (locale != 'en') expect(l.portalGateway, isNot('Portal Gateway'));
        for (final size in [
          const Size(320, 740),
          const Size(768, 1024),
          const Size(1440, 900),
        ]) {
          await tester.binding.setSurfaceSize(size);
          tester.view.physicalSize = size;
          for (final route in demoBuilders.keys) {
            await tester.pumpWidget(const SizedBox());
            await tester.pumpWidget(app(locale: locale, route: route));
            await tester.pumpAndSettle();
            expect(
              tester.takeException(),
              isNull,
              reason: '$locale $size $route',
            );
            if (route == PortalRoutes.gateway) {
              expect(find.text(l.portalChoose), findsOneWidget);
            } else {
              final cell = route == PortalRoutes.cellProposal;
              expect(
                find.text(cell ? l.portalProposed : l.portalDemo),
                findsOneWidget,
              );
              for (final section in [
                cell ? l.portalReferrals : l.portalQueue,
                cell ? l.portalEvidence : l.portalActivity,
              ]) {
                if (size.width < 900) {
                  tester
                      .state<ScaffoldState>(find.byType(Scaffold))
                      .openDrawer();
                  await tester.pumpAndSettle();
                }
                final sectionTile = find.widgetWithText(ListTile, section);
                if (sectionTile.evaluate().isEmpty && size.width < 900) {
                  await tester.scrollUntilVisible(
                    sectionTile,
                    100,
                    scrollable: find
                        .descendant(
                          of: find.byType(Drawer),
                          matching: find.byType(Scrollable),
                        )
                        .first,
                  );
                }
                expect(
                  sectionTile,
                  findsOneWidget,
                  reason: '$locale $size $route $section',
                );
                await tapVisible(tester, sectionTile);
                expect(
                  tester.takeException(),
                  isNull,
                  reason: '$locale $size $section',
                );
                expect(find.text(section), findsWidgets);
              }
            }
          }
        }
      }
    },
  );

  testWidgets(
    'demo stays light under a dark system preference and large text',
    (tester) async {
      tester.binding.platformDispatcher.platformBrightnessTestValue =
          Brightness.dark;
      addTearDown(
        tester.binding.platformDispatcher.clearPlatformBrightnessTestValue,
      );
      await tester.binding.setSurfaceSize(const Size(320, 740));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        app(
          home: const MediaQuery(
            data: MediaQueryData(
              size: Size(320, 740),
              textScaler: TextScaler.linear(1.5),
            ),
            child: PortalDemoScreen(collaboration: true),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.byType(PortalDemoScreen))).brightness,
        Brightness.light,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
