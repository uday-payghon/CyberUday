import '../../../l10n/app_localizations.dart';
import '../../../services/citizen_reward_wallet.dart';

enum RewardAgeBand { under13, teens, adults }

typedef RewardQuestion = ({
  String prompt,
  List<String> options,
  int correct,
  String explanation,
});

typedef RewardLesson = ({
  String title,
  String guide,
  String practice,
  List<RewardQuestion> questions,
});

String rewardAgeLabel(AppLocalizations l, RewardAgeBand age) => switch (age) {
  RewardAgeBand.under13 => l.rewardAgeChild,
  RewardAgeBand.teens => l.rewardAgeTeen,
  RewardAgeBand.adults => l.rewardAgeAdult,
};

RewardLesson rewardLesson(
  AppLocalizations l,
  RewardChallenge challenge,
  RewardAgeBand age,
) => switch (challenge) {
  RewardChallenge.twoFactor => (
    title: l.rewardTwoFactor,
    guide: l.rewardTwoFactorGuide,
    practice: age == RewardAgeBand.under13
        ? l.rewardTwoFactorChildPractice
        : l.rewardTwoFactorPractice,
    questions: [
      (
        prompt: switch (age) {
          RewardAgeBand.under13 => l.rewardTwoFactorChildScenario,
          RewardAgeBand.teens => l.rewardTwoFactorTeenScenario,
          RewardAgeBand.adults => l.rewardTwoFactorAdultScenario,
        },
        options: [
          l.rewardShareCode,
          l.rewardKeepCode,
          l.rewardReplyWithPassword,
        ],
        correct: 1,
        explanation: l.rewardCodeExplanation,
      ),
      (
        prompt: l.rewardRecoveryQuestion,
        options: [
          l.rewardPublicCodes,
          l.rewardInboxCodes,
          l.rewardPrivateCodes,
        ],
        correct: 2,
        explanation: l.rewardRecoveryExplanation,
      ),
    ],
  ),
  RewardChallenge.phishing => (
    title: l.rewardPhishing,
    guide: l.rewardPhishingGuide,
    practice: l.rewardPhishingPractice,
    questions: [
      (
        prompt: switch (age) {
          RewardAgeBand.under13 => l.rewardPhishingChildScenario,
          RewardAgeBand.teens => l.rewardPhishingTeenScenario,
          RewardAgeBand.adults => l.rewardPhishingAdultScenario,
        },
        options: [
          l.rewardDirectCheck,
          l.rewardClickMessage,
          l.rewardForwardMessage,
        ],
        correct: 0,
        explanation: l.rewardDirectExplanation,
      ),
      (
        prompt: l.rewardScamClue,
        options: [l.rewardClueLogo, l.rewardClueUrgency, l.rewardClueGreeting],
        correct: 1,
        explanation: l.rewardClueExplanation,
      ),
    ],
  ),
  RewardChallenge.passwords => (
    title: l.rewardPasswords,
    guide: l.rewardPasswordsGuide,
    practice: age == RewardAgeBand.under13
        ? l.rewardPasswordsChildPractice
        : l.rewardPasswordsPractice,
    questions: [
      (
        prompt: switch (age) {
          RewardAgeBand.under13 => l.rewardPasswordsChildScenario,
          RewardAgeBand.teens => l.rewardPasswordsTeenScenario,
          RewardAgeBand.adults => l.rewardPasswordsAdultScenario,
        },
        options: [l.rewardReuse, l.rewardSmallVariation, l.rewardUnique],
        correct: 2,
        explanation: l.rewardReuseExplanation,
      ),
      (
        prompt: l.rewardManagerQuestion,
        options: [
          l.rewardManagerGenerate,
          l.rewardManagerShare,
          l.rewardManagerSame,
        ],
        correct: 0,
        explanation: l.rewardManagerExplanation,
      ),
    ],
  ),
};
