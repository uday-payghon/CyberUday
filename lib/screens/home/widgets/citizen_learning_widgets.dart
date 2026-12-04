import 'package:flutter/material.dart';

import '../../../core/cyber_design_system.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/cyber_status_dialog.dart';
import '../citizen_safety_session.dart';
import 'premium_citizen_style.dart';

typedef SafetyTip = ({String title, String body, IconData icon});

List<SafetyTip> safetyTips(AppLocalizations l) => [
  (
    title: l.premiumTipPasswords,
    body: l.premiumTipPasswordsBody,
    icon: Icons.key_outlined,
  ),
  (
    title: l.premiumTipUpi,
    body: l.premiumTipUpiBody,
    icon: Icons.account_balance_wallet_outlined,
  ),
  (
    title: l.premiumTipPhishing,
    body: l.premiumTipPhishingBody,
    icon: Icons.mark_email_unread_outlined,
  ),
  (
    title: l.premiumTipOtp,
    body: l.premiumTipOtpBody,
    icon: Icons.password_rounded,
  ),
  (
    title: l.premiumTipQr,
    body: l.premiumTipQrBody,
    icon: Icons.qr_code_2_rounded,
  ),
  (
    title: l.premiumTipRecovery,
    body: l.premiumTipRecoveryBody,
    icon: Icons.phonelink_lock_outlined,
  ),
  (
    title: l.premiumMobile,
    body: l.premiumMobileIntro,
    icon: Icons.phone_android,
  ),
];

Future<void> openSafetyTip(BuildContext context, SafetyTip tip) async {
  await showCyberStatusDialog(
    context,
    title: tip.title,
    message: tip.body,
    primaryLabel: MaterialLocalizations.of(context).closeButtonLabel,
  );
}

String _habitLabel(AppLocalizations l, SafetyHabit habit) => switch (habit) {
  SafetyHabit.passwords => l.premiumPasswords,
  SafetyHabit.twoFactor => l.premiumMfa,
  SafetyHabit.updates => l.premiumUpdates,
  SafetyHabit.lock => l.premiumLock,
  SafetyHabit.recovery => l.premiumRecovery,
  SafetyHabit.phishing => l.premiumPhishing,
};

Future<void> showSafetyChecklist(
  BuildContext context,
  AppLocalizations l,
  CitizenSafetySession session, {
  List<SafetyHabit> habits = SafetyHabit.values,
  String? title,
}) => showDialog<void>(
  context: context,
  animationStyle: MediaQuery.disableAnimationsOf(context)
      ? AnimationStyle.noAnimation
      : null,
  builder: (context) => AlertDialog(
    title: Text(title ?? l.premiumChecklist),
    scrollable: true,
    content: ListenableBuilder(
      listenable: session,
      builder: (context, _) => SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.premiumSession),
            for (final habit in habits)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(_habitLabel(l, habit)),
                value: session.hasHabit(habit),
                onChanged: (value) => session.setHabit(habit, value ?? false),
              ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: Navigator.of(context).pop,
        child: Text(MaterialLocalizations.of(context).closeButtonLabel),
      ),
    ],
  ),
);

class SafetyProgressCard extends StatelessWidget {
  const SafetyProgressCard(this.l, this.session, {super.key});
  final AppLocalizations l;
  final CitizenSafetySession? session;

  @override
  Widget build(BuildContext context) {
    final state = session;
    final total = SafetyHabit.values.length;
    final complete = state?.completedHabits ?? 0;
    return CitizenSurface(
      minHeight: MediaQuery.sizeOf(context).width >= 1000 ? 158 : 0,
      background: const Color(0xFFF4FBFC),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox.square(
            dimension: 68,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: complete / total),
              duration: CyberMotion.duration(
                context,
                const Duration(milliseconds: 500),
              ),
              builder: (context, progress, _) => Stack(
                fit: StackFit.expand,
                alignment: Alignment.center,
                children: [
                  ExcludeSemantics(
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 6,
                      strokeCap: StrokeCap.round,
                      backgroundColor: CitizenPalette.aqua,
                      color: CitizenPalette.teal,
                    ),
                  ),
                  Center(
                    child: Text(
                      '$complete/$total',
                      key: const ValueKey('citizen-safety-progress'),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: CitizenPalette.accentFor(context),
                        fontSize: 17,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.premiumChecklist,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  l.premiumChecklistHelp,
                  style: TextStyle(color: CitizenPalette.mutedFor(context)),
                ),
                if (state != null)
                  TextButton(
                    key: const ValueKey('citizen-open-checklist'),
                    onPressed: () => showSafetyChecklist(context, l, state),
                    child: Text(l.premiumImprove),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SafetyInsights extends StatefulWidget {
  const SafetyInsights(this.l, {super.key});
  final AppLocalizations l;

  @override
  State<SafetyInsights> createState() => _SafetyInsightsState();
}

class _SafetyInsightsState extends State<SafetyInsights> {
  int _index = 0;
  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    final tips = safetyTips(l);
    final tip = tips[_index];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CitizenSectionTitle(l.premiumInsights),
        const SizedBox(height: 10),
        CitizenSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedSwitcher(
                duration: CyberMotion.duration(context, CyberMotion.standard),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(.025, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                layoutBuilder: (child, previous) => Stack(
                  alignment: Alignment.topLeft,
                  children: [...previous, ?child],
                ),
                child: Row(
                  key: ValueKey(_index),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CitizenGlyph(tip.icon, size: 54),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tip.title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            tip.body,
                            style: TextStyle(
                              color: CitizenPalette.mutedFor(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TextButton(
                    onPressed: () => openSafetyTip(context, tip),
                    child: Text(l.premiumLearn),
                  ),
                  IconButton(
                    tooltip: l.premiumPrevious,
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () =>
                        setState(() => _index = (_index - 1) % tips.length),
                  ),
                  Semantics(
                    liveRegion: true,
                    child: Text('${_index + 1} / ${tips.length}'),
                  ),
                  IconButton(
                    tooltip: l.premiumNext,
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () =>
                        setState(() => _index = (_index + 1) % tips.length),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

typedef _Lesson = ({
  String title,
  String prompt,
  String correct,
  String incorrect,
  SafetyTip tip,
});

_Lesson _content(AppLocalizations l, SafetyLesson lesson) {
  final tips = safetyTips(l);
  return switch (lesson) {
    SafetyLesson.phishing => (
      title: l.premiumLessonPhishing,
      prompt: l.premiumPhishingPrompt,
      correct: l.premiumPhishingRight,
      incorrect: l.premiumPhishingWrong,
      tip: tips[2],
    ),
    SafetyLesson.otp => (
      title: l.premiumTipOtp,
      prompt: l.premiumOtpPrompt,
      correct: l.premiumOtpRight,
      incorrect: l.premiumOtpWrong,
      tip: tips[3],
    ),
    SafetyLesson.qr => (
      title: l.premiumTipQr,
      prompt: l.premiumQrPrompt,
      correct: l.premiumQrRight,
      incorrect: l.premiumQrWrong,
      tip: tips[4],
    ),
  };
}

class SafetyLessonCard extends StatelessWidget {
  const SafetyLessonCard({
    super.key,
    required this.l,
    required this.session,
    this.lesson = SafetyLesson.phishing,
    this.featured = false,
  });
  final AppLocalizations l;
  final CitizenSafetySession session;
  final SafetyLesson lesson;
  final bool featured;

  @override
  Widget build(BuildContext context) {
    final data = _content(l, lesson);
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) {
        final done = session.hasLesson(lesson);
        return CitizenSurface(
          background: featured ? const Color(0xFFFFF2F1) : Colors.white,
          child: LayoutBuilder(
            builder: (context, constraints) => Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!featured) ...[
                  CitizenGlyph(
                    done ? Icons.task_alt : data.tip.icon,
                    size: 54,
                    tint: CitizenPalette.blue,
                    fill: const Color(0xFFDCEAFE),
                  ),
                  const SizedBox(width: 14),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (featured) ...[
                        Text(
                          l.premiumLessons,
                          style: TextStyle(
                            color: CitizenPalette.dark(context)
                                ? Theme.of(context).colorScheme.error
                                : CitizenPalette.coral,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 7),
                      ],
                      Text(
                        data.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (featured || done) ...[
                        const SizedBox(height: 4),
                        Text(
                          done ? l.premiumLessonDone : l.premiumLessonSummary,
                          style: TextStyle(
                            color: CitizenPalette.mutedFor(context),
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                      TextButton.icon(
                        onPressed: () => _openLesson(context, data),
                        icon: const Icon(Icons.arrow_forward),
                        label: Text(
                          done ? l.premiumReview : l.premiumStartLesson,
                        ),
                      ),
                    ],
                  ),
                ),
                if (featured && constraints.maxWidth >= 285)
                  SizedBox(
                    width: constraints.maxWidth * .40,
                    height: 110,
                    child: Image.asset(
                      'assets/premium_phishing_lesson.png',
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openLesson(BuildContext context, _Lesson data) =>
      showDialog<void>(
        context: context,
        animationStyle: MediaQuery.disableAnimationsOf(context)
            ? AnimationStyle.noAnimation
            : null,
        builder: (context) {
          bool? correct;
          return StatefulBuilder(
            builder: (context, setState) => AlertDialog(
              title: Text(data.title),
              scrollable: true,
              content: SizedBox(
                width: 410,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(data.prompt),
                    const SizedBox(height: 14),
                    OutlinedButton(
                      onPressed: correct == true
                          ? null
                          : () => setState(() => correct = false),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(data.incorrect),
                      ),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: correct == true
                          ? null
                          : () {
                              session.completeLesson(lesson);
                              setState(() => correct = true);
                            },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(data.correct),
                      ),
                    ),
                    if (correct != null) ...[
                      const SizedBox(height: 14),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          correct! ? l.premiumGood : l.premiumIncorrect,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(data.tip.body),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: Navigator.of(context).pop,
                  child: Text(
                    MaterialLocalizations.of(context).closeButtonLabel,
                  ),
                ),
              ],
            ),
          );
        },
      );
}
