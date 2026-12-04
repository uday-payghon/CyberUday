import 'package:cyberuday/l10n/app_localizations.dart';
import 'package:cyberuday/screens/home/citizen_safety_session.dart';
import 'package:cyberuday/screens/home/pages/reward_curriculum.dart';
import 'package:cyberuday/screens/home/pages/rewards_page.dart';
import 'package:cyberuday/services/citizen_reward_wallet.dart';
import 'package:cyberuday/services/localization_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LocalizationService.instance.setLocale('en');
  });

  test(
    'multi-user wallets persist only deduplicated completion markers',
    () async {
      final a = CitizenRewardWallet('account-a');
      final b = CitizenRewardWallet('account-b');
      await Future.wait([
        a.complete(RewardChallenge.twoFactor),
        a.complete(RewardChallenge.twoFactor),
        a.complete(RewardChallenge.passwords),
      ]);
      expect(await CitizenRewardWallet('account-a').completed(), {
        RewardChallenge.twoFactor,
        RewardChallenge.passwords,
      });
      expect(await b.completed(), isEmpty);
      final guest = CitizenRewardWallet(null);
      await guest.complete(RewardChallenge.phishing);
      expect(await guest.completed(), {RewardChallenge.phishing});
      expect(await CitizenRewardWallet(null).completed(), isEmpty);
      final store = await SharedPreferences.getInstance();
      expect(store.getKeys(), hasLength(2));
      expect(store.getKeys().any((key) => key.contains('account-a')), isFalse);
    },
  );

  test(
    'every challenge has a different scenario and complete answers in all locales',
    () {
      for (final locale in AppLocalizations.supportedLocales) {
        final l = lookupAppLocalizations(locale);
        for (final challenge in RewardChallenge.values) {
          final lessons = RewardAgeBand.values
              .map((age) => rewardLesson(l, challenge, age))
              .toList();
          expect(
            lessons.map((lesson) => lesson.questions.first.prompt).toSet(),
            hasLength(3),
          );
          for (final lesson in lessons) {
            expect(lesson.guide, isNotEmpty);
            expect(lesson.practice, isNotEmpty);
            expect(lesson.questions, hasLength(2));
            for (final question in lesson.questions) {
              expect(question.options.toSet(), hasLength(3));
              expect(question.options[question.correct], isNotEmpty);
              expect(question.explanation, isNotEmpty);
            }
          }
        }
      }
    },
  );

  testWidgets(
    'age selection gates assessment and wrong answers never award coins',
    (tester) async {
      final session = CitizenSafetySession(ownerUid: 'fixture-owner');
      addTearDown(session.dispose);
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: RewardsPage(session: session)),
        ),
      );
      await tester.pumpAndSettle();

      final l = lookupAppLocalizations(const Locale('en'));
      Future<void> tap(String text) async {
        final finder = find.text(text).hitTestable();
        final fallback = find.text(text);
        if (finder.evaluate().isEmpty) {
          await tester.ensureVisible(fallback);
          await tester.pumpAndSettle();
        }
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      final coins = find.byKey(const ValueKey('reward-coins'));
      expect(tester.widget<Text>(coins).data, '0 coins');
      expect(find.text(l.rewardCashUnavailable), findsOneWidget);
      expect(find.text(l.rewardTwoFactor), findsNothing);
      await tap(l.rewardAgeChild);
      await tap(l.rewardTwoFactor);
      expect(find.text(l.rewardTwoFactorChildPractice), findsOneWidget);
      await tap(l.rewardStartAssessment);
      expect(find.text(l.rewardTwoFactorChildScenario), findsOneWidget);
      await tap(l.rewardShareCode);
      await tap(l.rewardCheckAnswer);
      expect(find.text(l.rewardIncorrect), findsOneWidget);
      expect(await session.rewardWallet.completed(), isEmpty);
      await tap(l.rewardKeepCode);
      await tap(l.rewardCheckAnswer);
      await tap(l.premiumNext);
      await tap(l.rewardPrivateCodes);
      await tap(l.rewardCheckAnswer);
      await tap(l.rewardFinish);
      expect(tester.widget<Text>(coins).data, '30 coins');

      await tap(l.rewardAgeAdult);
      await tap(l.rewardTwoFactor);
      await tap(l.rewardStartAssessment);
      expect(find.text(l.rewardTwoFactorAdultScenario), findsOneWidget);
      await tap(l.rewardKeepCode);
      await tap(l.rewardCheckAnswer);
      await tap(l.premiumNext);
      await tap(l.rewardPrivateCodes);
      await tap(l.rewardCheckAnswer);
      await tap(l.rewardFinish);
      expect(tester.widget<Text>(coins).data, '30 coins');
      expect(await CitizenRewardWallet('fixture-owner').completed(), {
        RewardChallenge.twoFactor,
      });
      expect(tester.takeException(), isNull);
    },
  );
}
