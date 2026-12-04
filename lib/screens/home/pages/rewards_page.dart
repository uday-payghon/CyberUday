import 'package:flutter/material.dart';

import '../../../core/localization/app_localizations_helper.dart';
import '../../../l10n/app_localizations.dart';
import '../../../services/citizen_reward_wallet.dart';
import '../../../services/localization_service.dart';
import '../../../widgets/cyber_status_dialog.dart';
import '../citizen_safety_session.dart';
import '../widgets/citizen_learning_widgets.dart';
import '../widgets/premium_citizen_style.dart';
import 'reward_curriculum.dart';

class RewardsPage extends StatefulWidget {
  const RewardsPage({super.key, required this.session});
  final CitizenSafetySession session;

  @override
  State<RewardsPage> createState() => _RewardsPageState();
}

class _RewardsPageState extends State<RewardsPage> {
  RewardAgeBand? _age;
  Set<RewardChallenge> _completed = {};
  RewardChallenge? _unsaved;
  bool _loading = true;
  bool _loadFailed = false;
  bool _busy = false;

  CitizenRewardWallet get _wallet => widget.session.rewardWallet;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final completed = await _wallet.completed();
      if (!mounted) return;
      setState(() {
        _completed = completed;
        _loadFailed = false;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadFailed = true;
        _loading = false;
      });
    }
  }

  Future<void> _save(RewardChallenge challenge) async {
    try {
      await _wallet.complete(challenge);
      if (!mounted) return;
      setState(() {
        _completed.add(challenge);
        _unsaved = null;
      });
    } catch (_) {
      if (mounted) setState(() => _unsaved = challenge);
    }
  }

  Future<void> _open(AppLocalizations l, RewardChallenge challenge) async {
    final age = _age;
    if (age == null || _loading || _loadFailed || _busy || _unsaved != null) {
      return;
    }
    setState(() => _busy = true);
    try {
      final passed = await showCyberFormDialog<bool>(
        context,
        (_) => _Assessment(lesson: rewardLesson(l, challenge, age), l: l),
      );
      if (mounted && passed == true && !_completed.contains(challenge)) {
        await _save(challenge);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = appLocalizationsFor(
      LocalizationService.instance.currentLocale.value,
    );
    final total = _completed.fold<int>(
      0,
      (sum, challenge) => sum + challenge.coins,
    );
    final age = _age;
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 72),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CitizenSurface(
                  background: CitizenPalette.aqua,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l.rewardTitle,
                              style: theme.textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              l.rewardSubtitle,
                              style: theme.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 16),
                            Wrap(
                              spacing: 16,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                CitizenGlyph(
                                  Icons.toll_rounded,
                                  size: 38,
                                  tint: const Color(0xFF8A5500),
                                  fill: const Color(0xFFFFEDBD),
                                ),
                                Text(
                                  _loading
                                      ? l.rewardLoading
                                      : _loadFailed
                                      ? l.rewardWalletUnavailable
                                      : l.rewardBalance(total),
                                  key: const ValueKey('reward-coins'),
                                  style: theme.textTheme.titleMedium,
                                ),
                                if (!_loading && !_loadFailed)
                                  Text(
                                    l.rewardProgress(
                                      _completed.length,
                                      RewardChallenge.values.length,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _wallet.persistent
                                  ? l.rewardLocal
                                  : l.rewardGuest,
                            ),
                            const SizedBox(height: 4),
                            Text(l.rewardCashUnavailable),
                          ],
                        ),
                      ),
                      if (MediaQuery.sizeOf(context).width >= 1080)
                        SizedBox(
                          width: 188,
                          height: 138,
                          child: Image.asset(
                            'assets/premium_password_tip.png',
                            fit: BoxFit.contain,
                            excludeFromSemantics: true,
                          ),
                        ),
                    ],
                  ),
                ),
                if (_loadFailed || _unsaved != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _loadFailed
                              ? l.rewardWalletUnavailable
                              : l.rewardSaveFailed,
                        ),
                      ),
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () async {
                                setState(() => _busy = true);
                                try {
                                  final receipt = _unsaved;
                                  if (receipt == null) {
                                    await _load();
                                  } else {
                                    await _save(receipt);
                                  }
                                } finally {
                                  if (mounted) setState(() => _busy = false);
                                }
                              },
                        child: Text(l.rewardRetry),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 22),
                CitizenSectionTitle(
                  l.rewardAgeTitle,
                  subtitle: l.rewardAgePrivacy,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final candidate in RewardAgeBand.values)
                      ChoiceChip(
                        label: Text(rewardAgeLabel(l, candidate)),
                        selected: age == candidate,
                        onSelected: _busy
                            ? null
                            : (_) => setState(() => _age = candidate),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                CitizenSectionTitle(l.rewardChallengeList),
                const SizedBox(height: 12),
                if (age == null)
                  Text(l.rewardPickAge)
                else
                  LayoutBuilder(
                    builder: (context, box) {
                      const gap = 12.0;
                      final columns = box.maxWidth >= 790
                          ? 3
                          : box.maxWidth >= 490
                          ? 2
                          : 1;
                      final width =
                          ((box.maxWidth - gap * (columns - 1)) / columns)
                              .floorToDouble();
                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: [
                          for (final challenge in RewardChallenge.values)
                            SizedBox(
                              width: width,
                              child: _ChallengeCard(
                                l: l,
                                title: rewardLesson(l, challenge, age).title,
                                challenge: challenge,
                                completed: _completed.contains(challenge),
                                onOpen:
                                    _loading ||
                                        _loadFailed ||
                                        _busy ||
                                        _unsaved != null
                                    ? null
                                    : () => _open(l, challenge),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                const SizedBox(height: 24),
                Material(
                  type: MaterialType.transparency,
                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    expansionAnimationStyle:
                        MediaQuery.disableAnimationsOf(context)
                        ? AnimationStyle.noAnimation
                        : null,
                    title: Text(
                      l.rewardQuickPractice,
                      style: theme.textTheme.titleMedium,
                    ),
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: ListenableBuilder(
                          listenable: widget.session,
                          builder: (context, _) => Text(
                            '${widget.session.learningPoints} · ${l.premiumPoints}',
                            key: const ValueKey('citizen-learning-points'),
                          ),
                        ),
                      ),
                      for (final lesson in SafetyLesson.values)
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: SafetyLessonCard(
                            l: l,
                            session: widget.session,
                            lesson: lesson,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  const _ChallengeCard({
    required this.l,
    required this.title,
    required this.challenge,
    required this.completed,
    required this.onOpen,
  });

  final AppLocalizations l;
  final String title;
  final RewardChallenge challenge;
  final bool completed;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final (glyph, tint, fill) = switch (challenge) {
      RewardChallenge.twoFactor => (
        Icons.security,
        CitizenPalette.deep,
        CitizenPalette.aqua,
      ),
      RewardChallenge.phishing => (
        Icons.phishing_rounded,
        CitizenPalette.blue,
        CitizenPalette.paleBlue,
      ),
      RewardChallenge.passwords => (
        Icons.password,
        const Color(0xFF8A5500),
        const Color(0xFFFFEDBD),
      ),
    };
    return CitizenSurface(
      minHeight: 142,
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CitizenGlyph(glyph, size: 39, tint: tint, fill: fill),
              const Spacer(),
              if (completed)
                Icon(Icons.task_alt, semanticLabel: l.rewardCompleted)
              else
                Text(l.rewardBalance(challenge.coins)),
            ],
          ),
          const SizedBox(height: 10),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  completed ? l.rewardReviewChallenge : l.rewardOpenChallenge,
                ),
              ),
              const Icon(Icons.chevron_right_rounded, size: 18),
            ],
          ),
        ],
      ),
    );
  }
}

class _Assessment extends StatefulWidget {
  const _Assessment({required this.lesson, required this.l});
  final RewardLesson lesson;
  final AppLocalizations l;

  @override
  State<_Assessment> createState() => _AssessmentState();
}

class _AssessmentState extends State<_Assessment> {
  bool _studying = true;
  bool _practiced = false;
  int _position = 0;
  int? _selected;
  bool? _correct;

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    final lesson = widget.lesson;
    final question = lesson.questions[_position];
    final last = _position == lesson.questions.length - 1;
    return AlertDialog(
      title: Text(lesson.title),
      constraints: const BoxConstraints(maxWidth: 510),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      scrollable: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_studying) ...[
            Text(l.rewardStudy, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 6),
            Text(lesson.guide),
            const SizedBox(height: 18),
            Text(
              l.rewardPractice,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            Text(lesson.practice),
            const SizedBox(height: 8),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(l.rewardPracticed),
              subtitle: Text(l.rewardPracticeNotVerified),
              value: _practiced,
              onChanged: (value) => setState(() => _practiced = value ?? false),
            ),
          ] else ...[
            Text(
              l.rewardQuestionProgress(_position + 1, lesson.questions.length),
            ),
            const SizedBox(height: 8),
            Text(
              question.prompt,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            RadioGroup<int>(
              groupValue: _selected,
              onChanged: (answer) {
                if (_correct == true) return;
                setState(() {
                  _selected = answer;
                  _correct = null;
                });
              },
              child: Column(
                children: [
                  for (final (index, option) in question.options.indexed)
                    RadioListTile<int>(
                      contentPadding: EdgeInsets.zero,
                      value: index,
                      enabled: _correct != true,
                      title: Text(option),
                    ),
                ],
              ),
            ),
            if (_correct != null)
              Semantics(
                liveRegion: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _correct! ? l.rewardCorrect : l.rewardIncorrect,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    Text(question.explanation),
                  ],
                ),
              ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(MaterialLocalizations.of(context).closeButtonLabel),
        ),
        FilledButton(
          onPressed: _studying
              ? () => setState(() => _studying = false)
              : _correct == true
              ? () {
                  if (last) {
                    Navigator.of(context).pop(true);
                  } else {
                    setState(() {
                      _position++;
                      _selected = null;
                      _correct = null;
                    });
                  }
                }
              : _selected == null || _correct == false
              ? null
              : () => setState(() => _correct = _selected == question.correct),
          child: Text(
            _studying
                ? l.rewardStartAssessment
                : _correct == true
                ? (last ? l.rewardFinish : l.premiumNext)
                : l.rewardCheckAnswer,
          ),
        ),
      ],
    );
  }
}
