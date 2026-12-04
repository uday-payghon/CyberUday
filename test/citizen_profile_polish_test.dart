import 'dart:convert';
import 'dart:typed_data';

import 'package:cyberuday/core/cyber_design_system.dart';
import 'package:cyberuday/l10n/app_localizations.dart';
import 'package:cyberuday/screens/home_screen.dart';
import 'package:cyberuday/services/citizen_account.dart';
import 'package:cyberuday/services/citizen_build_info.dart';
import 'package:cyberuday/services/citizen_preferences.dart';
import 'package:cyberuday/services/local_profile_avatar.dart';
import 'package:cyberuday/services/localization_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image/image.dart' as image;
import 'package:shared_preferences/shared_preferences.dart';

class _ProfileUser extends Fake implements User {
  _ProfileUser(this.uid, this.displayName);
  @override
  final String uid;
  @override
  String? displayName;
  @override
  String get email => 'profile@example.test';
  @override
  bool get emailVerified => false;
  @override
  String? get photoURL => null;
  @override
  String? get phoneNumber => null;
  @override
  List<UserInfo> get providerData => const [];
  @override
  Future<void> updateDisplayName(String? name) async => displayName = name;
  @override
  Future<void> reload() async {}
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    CitizenPreferenceStore.instance.value = CitizenPreferenceStore.defaults;
    LocalizationService.instance.setLocale('en');
  });

  test(
    'avatar is cropped and stripped, with per-UID reload and removal',
    () async {
      final source = image.Image(width: 50, height: 32)
        ..textData = {'note': 'private'};
      final pixels = LocalProfileAvatar.normalize(image.encodePng(source));
      final decoded = image.decodePng(pixels)!;
      expect((decoded.width, decoded.height), (128, 128));
      expect(decoded.textData, isNull);
      final storage = LocalProfileAvatar();
      await storage.save('owner-a', pixels);
      expect(await LocalProfileAvatar().read('owner-a'), pixels);
      expect(await storage.read('owner-b'), isNull);
      await storage.save('owner-a', null);
      expect(await storage.read('owner-a'), isNull);
    },
  );

  test('avatar rejects SVG, malformed, oversized and excessive dimensions', () {
    for (final input in [
      Uint8List.fromList(
        utf8.encode('<svg xmlns="http://www.w3.org/2000/svg"/>'),
      ),
      Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 0]),
      Uint8List(LocalProfileAvatar.maxInputBytes + 1),
      image.encodePng(image.Image(width: 2049, height: 1)),
    ]) {
      expect(() => LocalProfileAvatar.normalize(input), throwsFormatException);
    }
    expect(
      LocalProfileAvatar.normalize(
        image.encodeJpg(image.Image(width: 40, height: 50)),
      ),
      isNotEmpty,
    );
  });

  test(
    'Unicode names are normalized; account switch forbids stale operations',
    () async {
      final first = _ProfileUser('first', 'Synthetic citizen');
      User active = first;
      final account = CitizenAccount(() => active);
      addTearDown(account.dispose);
      await account.rename('  उमा   देशमुख  ');
      expect(first.displayName, 'उमा देशमुख');
      expect(first.uid, 'first');
      for (final invalid in ['', 'a' * 49, 'Hi \u202E', 'Name\nNext']) {
        expect(
          () => CitizenAccount.normalizeName(invalid),
          throwsFormatException,
        );
      }
      active = _ProfileUser('second', 'Other citizen');
      expect(account.user, isNull);
      expect(account.avatar, isNull);
      await expectLater(
        account.rename('Should not write'),
        throwsA(isA<FirebaseAuthException>()),
      );
      expect(active.displayName, 'Other citizen');
    },
  );

  test(
    'device preferences survive a fresh store without changing system motion',
    () async {
      final store = CitizenPreferenceStore();
      await store.setTheme(ThemeMode.dark);
      await store.setReducedMotion(true);
      await store.setHighContrast(true);
      final restored = CitizenPreferenceStore();
      await restored.load();
      expect(restored.value, (
        theme: ThemeMode.dark,
        reduceMotion: true,
        highContrast: true,
      ));
      store.dispose();
      restored.dispose();
    },
  );

  test(
    'update check uses same-host metadata and distinguishes newer, older and invalid',
    () async {
      final page = Uri.parse('http://localhost:8952/#/profile');
      for (final (version, build, expected) in [
        ('1.0.0', '2', CitizenUpdateState.older),
        ('1.0.0', '3', CitizenUpdateState.current),
        ('1.0.0', '4', CitizenUpdateState.newer),
        ('2.0.0', '1', CitizenUpdateState.newer),
        ('not-a-version', '4', CitizenUpdateState.unavailable),
      ]) {
        final client = MockClient((request) async {
          expect(request.url.origin, page.origin);
          expect(request.url.path, '/version.json');
          expect(request.url.queryParameters['check'], isNotNull);
          return http.Response(
            jsonEncode({
              'version': version,
              'build_number': build,
              'package_name': 'cyberuday',
            }),
            200,
          );
        });
        final result = await CitizenBuildInfo.checkWeb(
          current: const CitizenBuildInfo('1.0.0', '3'),
          page: page,
          transport: client,
        );
        expect(result.state, expected);
      }
    },
  );

  testWidgets(
    'settings route and live theming preserve a typed incident draft',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 1020);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final user = _ProfileUser('profile-fixture', 'Synthetic citizen');
      final store = CitizenPreferenceStore.instance;
      await tester.pumpWidget(
        ValueListenableBuilder<CitizenPreferences>(
          valueListenable: store,
          builder: (_, prefs, _) => MaterialApp(
            theme: CyberTheme.lightTheme,
            darkTheme: CyberTheme.darkTheme,
            themeMode: prefs.theme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HomeScreen(
              currentUser: () => user,
              latestNewsFuture: Future.value(const []),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('citizen-nav-3')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField).first,
        'Synthetic incident, unsaved',
      );
      await tester.tap(find.byType(CyberAccountMenu));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('citizen-appearance')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dark').last);
      await tester.pumpAndSettle();
      expect(store.value.theme, ThemeMode.dark);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Synthetic incident, unsaved'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
