import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../services/localization_service.dart';
import '../../../widgets/cyber_status_dialog.dart';
import '../widgets/citizen_feature_state.dart';
import '../widgets/premium_citizen_style.dart';

class DevelopersPage extends StatelessWidget {
  const DevelopersPage({super.key, this.standalone = false});

  final bool standalone;

  static const _developers = [
    _Developer(
      order: 0,
      featured: true,
      name: 'Cyber Uday Studio',
      role: 'developers_role_founder',
      expertise: [
        'developers_skill_cybersecurity',
        'developers_skill_architecture',
      ],
      icon: Icons.shield_outlined,
      accent: CitizenPalette.deep,
    ),
    _Developer(
      order: 1,
      name: 'Backend Engineering',
      role: 'developers_role_backend',
      expertise: ['Spring Boot', 'developers_skill_architecture'],
      icon: Icons.dns_outlined,
      accent: Color(0xFF89501C),
    ),
    _Developer(
      order: 2,
      name: 'Intelligent Interfaces',
      role: 'developers_role_ai_frontend',
      expertise: ['AI', 'developers_skill_frontend'],
      icon: Icons.auto_awesome_outlined,
      accent: Color(0xFF9A3B56),
    ),
    _Developer(
      order: 3,
      name: 'Product Design',
      role: 'developers_role_design',
      expertise: ['developers_skill_web_ui', 'UX'],
      icon: Icons.design_services_outlined,
      accent: Color(0xFF67508B),
    ),
    _Developer(
      order: 4,
      name: 'Applied Flutter',
      role: 'developers_role_flutter_ai',
      expertise: ['Flutter', 'AI'],
      icon: Icons.code_rounded,
      accent: CitizenPalette.blue,
    ),
    _Developer(
      order: 5,
      name: 'Flutter Development',
      role: 'developers_role_flutter',
      expertise: ['Flutter'],
      icon: Icons.phone_iphone_rounded,
      accent: Color(0xFF12635E),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final localization = LocalizationService.instance;
    final ordered = [..._developers]
      ..sort((a, b) => a.order.compareTo(b.order));
    final featured = ordered.where((member) => member.featured);
    final engineers = ordered.where((member) => !member.featured).toList();
    return ValueListenableBuilder<String>(
      valueListenable: localization.currentLocale,
      builder: (context, _, _) {
        final content = ListView(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 64),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1160),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _TeamReveal(
                      slot: 0,
                      child: _TeamBanner(count: ordered.length),
                    ),
                    const SizedBox(height: 24),
                    CitizenSectionTitle(
                      localization.translate('developers_leadership'),
                    ),
                    const SizedBox(height: 10),
                    for (final founder in featured)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _TeamReveal(
                          slot: 1,
                          child: _MemberCard(member: founder),
                        ),
                      ),
                    const SizedBox(height: 16),
                    CitizenSectionTitle(
                      localization.translate('developers_header'),
                    ),
                    const SizedBox(height: 10),
                    _EngineeringGrid(members: engineers),
                  ],
                ),
              ),
            ),
          ],
        );
        if (!standalone) return content;
        return Scaffold(
          appBar: AppBar(title: Text(localization.translate('developers'))),
          backgroundColor: CitizenPalette.canvasFor(context),
          body: SafeArea(child: content),
        );
      },
    );
  }
}

class _TeamBanner extends StatelessWidget {
  const _TeamBanner({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    final t = LocalizationService.instance.translate;
    final text = Theme.of(context).textTheme;
    final muted = CitizenPalette.mutedFor(context);
    final fill = CitizenPalette.adaptiveSurface(context, CitizenPalette.aqua);

    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 690;
        return ClipRRect(
          borderRadius: CitizenPalette.radius,
          child: ColoredBox(
            color: fill,
            child: Stack(
              children: [
                if (wide)
                  Positioned.fill(
                    child: ExcludeSemantics(
                      child: CustomPaint(
                        painter: CitizenPalette.dark(context)
                            ? null
                            : const CitizenWaveArtwork(),
                      ),
                    ),
                  ),
                if (wide)
                  const PositionedDirectional(
                    end: 16,
                    top: 0,
                    bottom: 0,
                    width: 305,
                    child: _TeamArtwork(),
                  ),
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    wide ? 26 : 18,
                    22,
                    wide ? 315 : 18,
                    22,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const CitizenBrandMark(size: 32),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              'Cyber Uday',
                              style: text.labelLarge?.copyWith(
                                color: CitizenPalette.accentFor(context),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (!wide)
                            const SizedBox(
                              width: 72,
                              height: 42,
                              child: _TeamArtwork(),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Semantics(
                        header: true,
                        child: Text(
                          t('developers_mission_title'),
                          style:
                              (wide ? text.headlineLarge : text.headlineSmall)
                                  ?.copyWith(
                                    color: CitizenPalette.inkFor(context),
                                    fontWeight: FontWeight.w800,
                                  ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        t('developers_mission_subtitle'),
                        style: text.bodyLarge?.copyWith(color: muted),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Icon(
                            Icons.groups_2_outlined,
                            size: 19,
                            color: CitizenPalette.accentFor(context),
                          ),
                          const SizedBox(width: 7),
                          Flexible(
                            child: Text(
                              '$count ${t('developers_member_count')}',
                              style: text.labelLarge?.copyWith(
                                color: CitizenPalette.accentFor(context),
                              ),
                            ),
                          ),
                        ],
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

class _TeamArtwork extends StatelessWidget {
  const _TeamArtwork();

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/premium_security_laptop.png',
    fit: BoxFit.contain,
    excludeFromSemantics: true,
  );
}

class _EngineeringGrid extends StatelessWidget {
  const _EngineeringGrid({required this.members});
  final List<_Developer> members;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const gap = 14.0;
      final columns = switch (box.maxWidth) {
        >= 850 => 3,
        >= 550 => 2,
        _ => 1,
      };
      final width = ((box.maxWidth - gap * (columns - 1)) / columns)
          .floorToDouble();
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final (index, member) in members.indexed)
            SizedBox(
              width: width,
              child: _TeamReveal(
                slot: index + 2,
                child: _MemberCard(member: member),
              ),
            ),
        ],
      );
    },
  );
}

// The shared timeline staggers paint only, keeping the final layout stable.
class _TeamReveal extends StatelessWidget {
  const _TeamReveal({required this.slot, required this.child});
  final int slot;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context)) {
      return child;
    }
    final start = slot.clamp(0, 6) * .075;
    return TweenAnimationBuilder<double>(
      key: ValueKey('developer-reveal-$slot'),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 490),
      curve: Interval(start, start + .5, curve: Curves.easeOutCubic),
      child: child,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 10 * (1 - value)),
          child: child,
        ),
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({required this.member});
  final _Developer member;

  @override
  Widget build(BuildContext context) {
    final featured = member.featured;
    final tint = member.tint(context);
    final identity = _MemberIdentity(member: member);
    final card = CitizenSurface(
      minHeight: featured ? 0 : 168,
      background: featured ? CitizenPalette.aqua : Colors.white,
      onTap: () => showCyberFormDialog<void>(
        context,
        (_) => _DeveloperDialog(member: member),
      ),
      child: featured
          ? Row(
              children: [
                _DeveloperAvatar(member: member, size: 62),
                const SizedBox(width: 14),
                Expanded(child: identity),
                const SizedBox(width: 8),
                Icon(Icons.arrow_outward_rounded, color: tint, size: 19),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _DeveloperAvatar(member: member, size: 44),
                    const Spacer(),
                    Icon(member.icon, size: 20, color: tint),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.arrow_outward_rounded,
                      color: CitizenPalette.mutedFor(context),
                      size: 16,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                identity,
              ],
            ),
    );
    return MediaQuery.accessibleNavigationOf(context)
        ? card
        : CitizenHoverLift(child: card);
  }
}

class _MemberIdentity extends StatelessWidget {
  const _MemberIdentity({required this.member});
  final _Developer member;

  @override
  Widget build(BuildContext context) {
    final t = LocalizationService.instance.translate;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          member.name,
          style: (member.featured ? text.titleLarge : text.titleMedium)
              ?.copyWith(
                color: CitizenPalette.inkFor(context),
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          t(member.role),
          style: text.bodyMedium?.copyWith(
            color: CitizenPalette.mutedFor(context),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 5,
          children: [
            for (final label in member.expertise)
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.all(Radius.circular(4)),
                  color: member.tint(context).withValues(alpha: .1),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 4,
                  ),
                  child: Text(
                    t(label),
                    style: text.labelSmall?.copyWith(
                      color: CitizenPalette.inkFor(context),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _DeveloperAvatar extends StatelessWidget {
  const _DeveloperAvatar({required this.member, required this.size});
  final _Developer member;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tint = member.tint(context);
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: tint.withValues(alpha: .29)),
            color: tint.withValues(alpha: .11),
          ),
          child: member.avatarAsset == null
              ? Center(
                  child: Text(
                    member.initials,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: tint,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                )
              : ClipOval(
                  child: Image.asset(member.avatarAsset!, fit: BoxFit.cover),
                ),
        ),
      ),
    );
  }
}

class _DeveloperDialog extends StatelessWidget {
  const _DeveloperDialog({required this.member});
  final _Developer member;

  Future<void> _open(BuildContext context, Uri uri) async {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // A platform may not have a handler for this link.
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          LocalizationService.instance.translate('link_open_failed'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = LocalizationService.instance.translate;
    final material = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    return AlertDialog(
      key: const ValueKey('developer-profile-dialog'),
      constraints: const BoxConstraints(maxWidth: 440),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      scrollable: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Row(
        children: [
          _DeveloperAvatar(member: member, size: 48),
          const SizedBox(width: 12),
          Expanded(child: Text(member.name)),
        ],
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t(member.role), style: theme.textTheme.titleSmall),
          if (member.biography case final biography?) ...[
            const SizedBox(height: 12),
            Text(t(biography)),
          ],
          const SizedBox(height: 16),
          Text(t('developers_expertise'), style: theme.textTheme.labelLarge),
          const SizedBox(height: 4),
          Text(member.expertise.map(t).join(' · ')),
          if (member.links.isNotEmpty) ...[
            const Divider(height: 28),
            Wrap(
              runSpacing: 4,
              spacing: 4,
              children: [
                for (final link in member.links)
                  Tooltip(
                    message: '${link.kind.label(t)} · ${member.name}',
                    excludeFromSemantics: true,
                    child: TextButton.icon(
                      icon: FaIcon(link.kind.icon, size: 16),
                      label: Text(link.kind.label(t)),
                      onPressed: () => _open(context, link.uri),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
      actions: [
        FilledButton(
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(),
          child: Text(material.closeButtonLabel),
        ),
      ],
    );
  }
}

enum _LinkKind {
  email(FontAwesomeIcons.at),
  linkedin(FontAwesomeIcons.linkedin),
  github(FontAwesomeIcons.github),
  portfolio(FontAwesomeIcons.globe);

  const _LinkKind(this.icon);
  final FaIconData icon;

  String label(String Function(String) translate) => switch (this) {
    email => translate('developers_email'),
    linkedin => 'LinkedIn',
    github => 'GitHub',
    portfolio => translate('developers_portfolio'),
  };
}

class _DeveloperLink {
  const _DeveloperLink(this.kind, this.destination);
  final _LinkKind kind;
  final String destination;

  Uri get uri => kind == _LinkKind.email
      ? Uri(scheme: 'mailto', path: destination)
      : Uri.parse(destination);
}

class _Developer {
  const _Developer({
    required this.order,
    required this.name,
    required this.role,
    required this.expertise,
    required this.icon,
    required this.accent,
    this.featured = false,
    // ignore: unused_element_parameter
    this.links = const [],
    // Portraits and biographies are opt-in when approved content is supplied.
    // ignore: unused_element_parameter
    this.avatarAsset,
    // ignore: unused_element_parameter
    this.biography,
  });

  final int order;
  final String name;
  final String role;
  final List<String> expertise;
  final IconData icon;
  final Color accent;
  final bool featured;
  final List<_DeveloperLink> links;
  final String? avatarAsset;
  final String? biography;

  Color tint(BuildContext context) => MediaQuery.highContrastOf(context)
      ? CitizenPalette.inkFor(context)
      : CitizenPalette.dark(context)
      ? Color.lerp(accent, Theme.of(context).colorScheme.onSurface, .66)!
      : accent;

  String get initials => name
      .split(' ')
      .take(2)
      .map((part) => part.characters.first.toUpperCase())
      .join();
}
