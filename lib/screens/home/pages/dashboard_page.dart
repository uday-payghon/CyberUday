import 'dart:math' as math;
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/cyber_design_system.dart';
import '../../../core/localization/app_localizations_helper.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/threat_analysis.dart';
import '../../../services/citizen_firebase_boundary.dart';
import '../../../services/hacker_news_service.dart';
import '../../../services/localization_service.dart';
import '../citizen_safety_session.dart';
import '../widgets/citizen_learning_widgets.dart';
import '../widgets/cyber_news_preview.dart';
import '../widgets/premium_citizen_style.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.user,
    required this.onNavigate,
    this.onDevelopersTap,
    this.latestNewsFuture,
    this.session,
    this.localPhoto,
  });

  final User? user;
  final ValueChanged<int> onNavigate;
  final VoidCallback? onDevelopersTap;
  final Future<List<HackerNewsStory>>? latestNewsFuture;
  final CitizenSafetySession? session;
  final Uint8List? localPhoto;

  @override
  Widget build(BuildContext context) {
    final locales = LocalizationService.instance;
    final l = appLocalizationsFor(locales.currentLocale.value);
    final displayName = user?.displayName?.trim();
    final emailName = user?.email?.split('@').first.trim();
    final fallbackName = l.premiumGuest;
    final name = displayName != null && displayName.isNotEmpty
        ? displayName
        : emailName != null && emailName.isNotEmpty
        ? emailName
        : fallbackName;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final pad = width < 500 ? 14.0 : 22.0;
        final activity = session;
        final page = Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1480),
            child: ListView(
              padding: EdgeInsets.fromLTRB(pad, 14, pad, 72),
              children: [
                _Hero(
                  title: '${locales.translate('dashboard_greeting')}, $name',
                  tagline: locales.translate('dashboard_intro'),
                  actionLabel: l.premiumProtect,
                  onScan: () => onNavigate(1),
                  identityPhoto: localPhoto == null
                      ? null
                      : CyberAccountAvatar(
                          displayName: user?.displayName,
                          localPhoto: localPhoto,
                          semanticLabel: l.profAvatar,
                          radius: 12,
                        ),
                ),
                const SizedBox(height: 18),
                CitizenSectionTitle(
                  locales.translate('dashboard_quick_actions'),
                ),
                const SizedBox(height: 12),
                _QuickActions(onNavigate: onNavigate),
                const SizedBox(height: 18),
                _DashboardRow(
                  first: _Overview(l, activity),
                  second: _ActivityBuilder(
                    activity,
                    builder: (_) => SafetyProgressCard(l, activity),
                  ),
                ),
                const SizedBox(height: 16),
                _DashboardRow(
                  first: _FeaturedTip(l),
                  second: activity == null
                      ? const SizedBox.shrink()
                      : SafetyLessonCard(
                          l: l,
                          session: activity,
                          featured: true,
                        ),
                ),
                const SizedBox(height: 18),
                _DashboardRow(
                  first: _RecentActivity(l, activity),
                  second: SafetyInsights(l),
                ),
                const SizedBox(height: 22),
                CyberNewsPreview(
                  onViewAll: () => onNavigate(5),
                  storiesFuture: latestNewsFuture,
                ),
                if (onDevelopersTap != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: onDevelopersTap,
                      child: Text(locales.translate('developers')),
                    ),
                  ),
              ],
            ),
          ),
        );
        return page;
      },
    );
  }
}

class _DashboardRow extends StatelessWidget {
  const _DashboardRow({required this.first, required this.second});
  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => constraints.maxWidth >= 730
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 11, child: first),
              const SizedBox(width: 16),
              Expanded(flex: 10, child: second),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [first, const SizedBox(height: 14), second],
          ),
  );
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.title,
    required this.tagline,
    required this.actionLabel,
    required this.onScan,
    this.identityPhoto,
  });
  final String title;
  final String tagline;
  final String actionLabel;
  final VoidCallback onScan;
  final Widget? identityPhoto;

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 520;
        final artWidth = compact
            ? 112.0
            : math.min(450.0, constraints.maxWidth * .42);
        return ClipRRect(
          borderRadius: CitizenPalette.radius,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.bottomRight,
                colors: [
                  CitizenPalette.adaptiveSurface(
                    context,
                    const Color(0xFFF0FBF9),
                  ),
                  CitizenPalette.adaptiveSurface(
                    context,
                    const Color(0xFFDDF5F2),
                  ),
                  CitizenPalette.adaptiveSurface(
                    context,
                    const Color(0xFFACE7E7),
                  ),
                ],
              ),
            ),
            child: Stack(
              children: [
                const Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(painter: CitizenWaveArtwork()),
                  ),
                ),
                Positioned(
                  right: compact ? -8 : 6,
                  top: compact ? 0 : -22,
                  bottom: compact ? 0 : -15,
                  width: artWidth,
                  child: IgnorePointer(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: reducedMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 1200),
                      curve: Curves.easeOutCubic,
                      child: Image.asset(
                        'assets/premium_security_laptop.png',
                        fit: BoxFit.contain,
                        excludeFromSemantics: true,
                      ),
                      builder: (context, value, child) => Stack(
                        fit: StackFit.expand,
                        alignment: Alignment.center,
                        children: [
                          Transform.translate(
                            offset: Offset(0, 7 * (1 - value)),
                            child: Opacity(
                              opacity: .7 + .3 * value,
                              child: child,
                            ),
                          ),
                          if (!compact)
                            CustomPaint(painter: _OrbitAccent(value)),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    compact ? 16 : 28,
                    compact ? 17 : 20,
                    artWidth * (compact ? .82 : .94),
                    compact ? 17 : 20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          identityPhoto ?? const CitizenBrandMark(size: 24),
                          const SizedBox(width: 7),
                          Flexible(
                            child: Text(
                              'Cyber Uday',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: CitizenPalette.accentFor(context),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: TextStyle(
                            color: CitizenPalette.inkFor(context),
                            fontWeight: FontWeight.w800,
                            fontSize: compact ? 25 : 32,
                            height: 1.11,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        tagline,
                        style: TextStyle(
                          color: CitizenPalette.inkFor(context),
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 13),
                      FilledButton.icon(
                        onPressed: onScan,
                        icon: const Icon(Icons.radar_outlined),
                        label: Text(actionLabel),
                        style: FilledButton.styleFrom(
                          backgroundColor: CitizenPalette.deep,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.onNavigate});
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    String t(String key) => LocalizationService.instance.translate(key);
    final l = appLocalizationsFor(
      LocalizationService.instance.currentLocale.value,
    );
    final actions = [
      (
        title: t('dashboard_action_scanner'),
        body: l.premiumScannerAction,
        icon: Icons.radar_rounded,
        index: 1,
        color: CitizenPalette.teal,
        fill: CitizenPalette.aqua,
        backdrop: const Color(0xFFF1FCFA),
      ),
      (
        title: t('dashboard_action_report'),
        body: l.premiumDraftAction,
        icon: Icons.campaign_outlined,
        index: 3,
        color: CitizenPalette.deep,
        fill: const Color(0xFFD7EFEE),
        backdrop: const Color(0xFFF2FAFC),
      ),
      (
        title: t('dashboard_action_emergency'),
        body: t('dashboard_get_help'),
        icon: Icons.emergency_outlined,
        index: 2,
        color: CitizenPalette.coral,
        fill: const Color(0xFFFFDDD4),
        backdrop: const Color(0xFFFFF3F0),
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final tiled = constraints.maxWidth >= 680;
        final width = tiled
            ? (constraints.maxWidth - 26) / 3
            : constraints.maxWidth;
        return Wrap(
          spacing: 13,
          runSpacing: 10,
          children: [
            for (final (i, action) in actions.indexed)
              SizedBox(
                width: width,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: CyberMotion.duration(
                    context,
                    Duration(milliseconds: 220 + 65 * i),
                  ),
                  builder: (context, completion, child) => Opacity(
                    opacity: completion,
                    child: Transform.translate(
                      offset: Offset(0, 6 * (1 - completion)),
                      child: child,
                    ),
                  ),
                  child: _QuickAction(
                    title: action.title,
                    body: action.body,
                    icon: action.icon,
                    color: action.color,
                    fill: action.fill,
                    backdrop: action.backdrop,
                    onTap: () => onNavigate(action.index),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Brief orbital highlight, then a static decorative line with no idle ticker.
class _OrbitAccent extends CustomPainter {
  const _OrbitAccent(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final oval = Rect.fromCenter(
      center: Offset(size.width * .53, size.height * .52),
      width: size.width * .76,
      height: size.height * .32,
    );
    canvas.drawArc(
      oval,
      math.pi * (.94 + progress * .14),
      math.pi * .32,
      false,
      Paint()
        ..color = const Color(0x99FFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_OrbitAccent oldDelegate) =>
      oldDelegate.progress != progress;
}

class _QuickAction extends StatefulWidget {
  const _QuickAction({
    required this.title,
    required this.body,
    required this.icon,
    required this.color,
    required this.fill,
    required this.backdrop,
    required this.onTap,
  });
  final String title;
  final String body;
  final IconData icon;
  final Color color;
  final Color fill;
  final Color backdrop;
  final VoidCallback onTap;
  @override
  State<_QuickAction> createState() => _QuickActionState();
}

class _QuickActionState extends State<_QuickAction> {
  bool _hover = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _hover = true),
    onExit: (_) => setState(() => _hover = false),
    child: CitizenSurface(
      onTap: widget.onTap,
      background: widget.backdrop,
      padding: const EdgeInsets.all(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 51),
        child: Row(
          children: [
            CitizenGlyph(
              widget.icon,
              tint: widget.color,
              fill: widget.fill,
              size: 48,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: widget.color == CitizenPalette.coral
                          ? (CitizenPalette.dark(context)
                                ? Theme.of(context).colorScheme.error
                                : CitizenPalette.coral)
                          : CitizenPalette.inkFor(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.body,
                    style: TextStyle(
                      color: CitizenPalette.mutedFor(context),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            AnimatedSlide(
              offset: _hover && !MediaQuery.disableAnimationsOf(context)
                  ? const Offset(.14, 0)
                  : Offset.zero,
              duration: CyberMotion.duration(context, CyberMotion.fast),
              child: Icon(
                Icons.arrow_forward_rounded,
                size: 20,
                color: widget.color,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Overview extends StatelessWidget {
  const _Overview(this.l, this.session);
  final AppLocalizations l;
  final CitizenSafetySession? session;

  @override
  Widget build(BuildContext context) => _ActivityBuilder(
    session,
    builder: (context) {
      final kinds = [
        (CitizenActivityKind.link, l.premiumLinks, Icons.link_rounded),
        (
          CitizenActivityKind.message,
          l.premiumMessages,
          Icons.chat_bubble_outline_rounded,
        ),
        (
          CitizenActivityKind.file,
          l.premiumFiles,
          Icons.snippet_folder_outlined,
        ),
        (
          CitizenActivityKind.report,
          l.premiumReports,
          Icons.assignment_outlined,
        ),
      ];
      return CitizenSurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CitizenSectionTitle(
              LocalizationService.instance.translate(
                'dashboard_protection_title',
              ),
              subtitle: l.premiumSession,
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 450 ? 4 : 2;
                final w = (constraints.maxWidth - (columns - 1) * 8) / columns;
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (kind, label, icon) in kinds)
                      SizedBox(
                        width: w,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: CitizenPalette.canvasFor(context),
                            borderRadius: CitizenPalette.radius,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      icon,
                                      size: 16,
                                      color: CitizenPalette.teal,
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        '${session?.count(kind) ?? 0}',
                                        key: ValueKey('activity-${kind.name}'),
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  label,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: CitizenPalette.mutedFor(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      );
    },
  );
}

class _ActivityBuilder extends StatelessWidget {
  const _ActivityBuilder(this.session, {required this.builder});
  final CitizenSafetySession? session;
  final WidgetBuilder builder;
  @override
  Widget build(BuildContext context) {
    final state = session;
    return state == null
        ? builder(context)
        : ListenableBuilder(
            listenable: state,
            builder: (context, _) => builder(context),
          );
  }
}

class _FeaturedTip extends StatelessWidget {
  const _FeaturedTip(this.l);
  final AppLocalizations l;
  @override
  Widget build(BuildContext context) {
    final tip = safetyTips(l).first;
    return CitizenSurface(
      background: const Color(0xFFE7F9F6),
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.premiumFeatured,
                    style: TextStyle(
                      color: CitizenPalette.accentFor(context),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    tip.title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l.premiumMfa,
                    style: TextStyle(color: CitizenPalette.mutedFor(context)),
                  ),
                  TextButton.icon(
                    onPressed: () => openSafetyTip(context, tip),
                    icon: const Icon(Icons.arrow_forward),
                    label: Text(l.premiumLearn),
                  ),
                ],
              ),
            ),
            if (constraints.maxWidth >= 275)
              SizedBox(
                width: constraints.maxWidth * .37,
                height: 108,
                child: Image.asset(
                  'assets/premium_password_tip.png',
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RecentActivity extends StatelessWidget {
  const _RecentActivity(this.l, this.session);
  final AppLocalizations l;
  final CitizenSafetySession? session;

  @override
  Widget build(BuildContext context) => _ActivityBuilder(
    session,
    builder: (context) {
      final events = session?.recent ?? const <CitizenActivity>[];
      return CitizenSurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CitizenSectionTitle(
              LocalizationService.instance.translate(
                'dashboard_activity_title',
              ),
            ),
            const SizedBox(height: 10),
            if (events.isEmpty)
              Row(
                children: [
                  const CitizenGlyph(Icons.inbox_outlined),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l.premiumEmpty,
                      style: TextStyle(color: CitizenPalette.mutedFor(context)),
                    ),
                  ),
                ],
              ),
            for (final event in events.take(5)) ...[
              const Divider(height: 11),
              _entry(context, event),
            ],
            if (CitizenFirebaseBoundary.cloudDisabled) ...[
              const SizedBox(height: 10),
              Text(
                l.betaHistoryUnavailable,
                style: TextStyle(
                  fontSize: 12,
                  color: CitizenPalette.mutedFor(context),
                ),
              ),
            ],
          ],
        ),
      );
    },
  );

  Widget _entry(BuildContext context, CitizenActivity e) {
    final (title, icon) = switch (e.kind) {
      CitizenActivityKind.link => (l.scannerTypeLink, Icons.link),
      CitizenActivityKind.message => (
        l.scannerTypeMessage,
        Icons.chat_bubble_outline,
      ),
      CitizenActivityKind.file => (
        l.premiumFiles,
        Icons.insert_drive_file_outlined,
      ),
      CitizenActivityKind.report => (
        l.premiumDraftEvent,
        Icons.assignment_outlined,
      ),
      CitizenActivityKind.emergency => (
        l.premiumEmergencyEvent,
        Icons.emergency_outlined,
      ),
      CitizenActivityKind.lesson => (
        l.premiumLessonDone,
        Icons.school_outlined,
      ),
    };
    final outcome = switch (e.status) {
      ThreatResultStatus.complete => switch (e.verdict) {
        ThreatVerdict.unknown || null => l.premiumUnknown,
        ThreatVerdict.low => l.scannerRiskLow,
        ThreatVerdict.medium => l.scannerRiskCaution,
        ThreatVerdict.high => l.scannerRiskHigh,
        ThreatVerdict.critical => l.scannerRiskCritical,
      },
      ThreatResultStatus.partial => l.premiumPartial,
      ThreatResultStatus.analysisUnavailable => l.premiumUnavailable,
      ThreatResultStatus.error => l.premiumFailed,
      ThreatResultStatus.timeout => l.premiumTimeout,
      null => null,
    };
    final material = MaterialLocalizations.of(context);
    final time = e.time.toLocal();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CitizenGlyph(icon, size: 32),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(
                [
                  ?outcome,
                  material.formatShortDate(time),
                  material.formatTimeOfDay(TimeOfDay.fromDateTime(time)),
                ].join(' · '),
                style: TextStyle(
                  fontSize: 12,
                  color: CitizenPalette.mutedFor(context),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
