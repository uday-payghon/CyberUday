import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/cyber_design_system.dart';
import '../core/localization/app_localizations_helper.dart';
import '../core/localization/supported_language.dart';
import '../services/auth_service.dart';
import '../services/language_preference_service.dart';
import '../services/localization_service.dart';
import 'home/pages/dashboard_page.dart';
import 'home/pages/report_crime_page.dart';
import 'home/pages/threat_scanner_page.dart';
import 'home/pages/cyber_news_page.dart';
import 'home/pages/rewards_page.dart';
import 'home/pages/scan_system_page.dart';
import 'home/pages/emergency_contacts_page.dart';
import 'home/pages/bank_security_page.dart';
import 'home/pages/developers_page.dart';
import 'home/pages/contact_us_page.dart';
import 'profile_screen.dart';
import '../widgets/cyber_smart_assistant.dart';
import '../services/hacker_news_service.dart';
import 'home/widgets/citizen_feature_state.dart';
import '../models/local_report_draft.dart';
import '../services/local_report_draft_store.dart';
import 'home/citizen_safety_session.dart';
import 'home/widgets/premium_citizen_style.dart';
import 'home/widgets/citizen_learning_widgets.dart';
import 'home/widgets/citizen_search.dart';
import '../services/citizen_account.dart';
import '../services/citizen_phone_auth.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.currentUser,
    this.latestNewsFuture,
    this.signOut,
    this.phoneVerification,
  });
  final Future<void> Function()? signOut;
  final CitizenPhoneVerification? phoneVerification;

  // View dependencies for isolated UI checks; AuthGate still owns real access.
  final User? Function()? currentUser;
  final Future<List<HackerNewsStory>>? latestNewsFuture;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  LocalReportDraft? _reportFromScan;
  CitizenSafetySession _safety = CitizenSafetySession();
  String? _ownerScope;
  bool _sidebarCollapsed = false;
  CitizenAccount? _account;

  User? _currentUser() => widget.currentUser != null
      ? widget.currentUser!()
      : AuthService.instance.currentUser;

  void _accountChanged() {
    if (mounted) setState(() {});
  }

  void _navigate(int index) {
    if (_selectedIndex == index) return;
    if (index == 2) _safety.openEmergency();
    setState(() => _selectedIndex = index);
  }

  @override
  void dispose() {
    _safety.dispose();
    _account?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool mobile = MediaQuery.sizeOf(context).width < 900;

    return ValueListenableBuilder<String>(
      valueListenable: LocalizationService.instance.currentLocale,
      builder: (context, locale, _) {
        final ThemeData theme = Theme.of(context);
        final l = appLocalizationsFor(locale);
        final user = _currentUser();
        final owner = user?.uid ?? 'isolated-local-ui-preview';
        if (_ownerScope != owner) {
          _safety.dispose();
          _safety = CitizenSafetySession(ownerUid: user?.uid);
          _ownerScope = owner;
          _selectedIndex = 0;
          _reportFromScan = null;
          _account?.dispose();
          _account = CitizenAccount(_currentUser)
            ..addListener(_accountChanged)
            ..loadAvatar();
        }
        final safety = _safety;
        final drafts = LocalReportDraftStore(ownerScope: owner);
        final List<_ShellDestination> destinations = [
          _ShellDestination(
            title: LocalizationService.instance.translate('dashboard'),
            icon: Icons.dashboard_rounded,
            section: LocalizationService.instance.translate('nav_protection'),
            builder: (context) => DashboardPage(
              user: user,
              localPhoto: _account?.avatar,
              session: safety,
              latestNewsFuture: widget.latestNewsFuture,
              onNavigate: _navigate,
              onDevelopersTap: () => _navigate(10),
            ),
          ),
          _ShellDestination(
            title: LocalizationService.instance.translate('threat_scanner'),
            icon: Icons.travel_explore_rounded,
            section: LocalizationService.instance.translate('nav_protection'),
            builder: (context) => ThreatScannerPage(
              onAnalysisFinished: safety.recordScan,
              onCreateReport: (snapshot) => setState(() {
                _reportFromScan = LocalReportDraft.blank(scan: snapshot);
                _selectedIndex = 3;
              }),
            ),
          ),
          _ShellDestination(
            title: LocalizationService.instance.translate('emergency'),
            icon: Icons.emergency_rounded,
            section: LocalizationService.instance.translate('nav_protection'),
            builder: (context) => const EmergencyContactsPage(),
          ),
          _ShellDestination(
            title: LocalizationService.instance.translate('report_crime'),
            status: l.citizenLocalOnly,
            icon: Icons.campaign_rounded,
            section: LocalizationService.instance.translate('nav_protection'),
            builder: (context) => ReportCrimePage(
              key: ValueKey(_reportFromScan?.id ?? 'new-local-report'),
              initialDraft: _reportFromScan,
              draftStore: drafts,
              onDraftKept: safety.keepDraft,
            ),
          ),
          _ShellDestination(
            title: LocalizationService.instance.translate('bank_security'),
            icon: Icons.account_balance_outlined,
            section: LocalizationService.instance.translate('nav_protection'),
            status: l.citizenWebUnavailable,
            builder: (context) =>
                BankSecurityPage(onOpenEmergency: () => _navigate(2)),
          ),
          _ShellDestination(
            title: LocalizationService.instance.translate('cyber_news'),
            icon: Icons.newspaper_rounded,
            section: l.premiumTools,
            builder: (context) =>
                CyberNewsPage(storiesFuture: widget.latestNewsFuture),
          ),
          _ShellDestination(
            title: LocalizationService.instance.translate('scan_system'),
            icon: Icons.phonelink_lock_rounded,
            section: l.premiumTools,
            builder: (context) => ScanSystemPage(
              session: safety,
              onOpenScanner: () => _navigate(1),
              onCreateReport: (snapshot) => setState(() {
                _reportFromScan = LocalReportDraft.blank(scan: snapshot);
                _selectedIndex = 3;
              }),
            ),
          ),
          _ShellDestination(
            title: LocalizationService.instance.translate('rewards'),
            icon: Icons.workspace_premium_rounded,
            section: l.premiumEngagement,
            builder: (context) => RewardsPage(session: safety),
          ),
          _ShellDestination(
            title: LocalizationService.instance.translate('sessions'),
            icon: Icons.groups_rounded,
            section: l.premiumAccount,
            status: l.citizenComingSoon,
            builder: (context) => CitizenFeatureState(
              title: LocalizationService.instance.translate('sessions'),
              status: l.citizenComingSoon,
              description: l.citizenSessionsNotice,
              icon: Icons.groups_outlined,
              actionLabel: l.citizenOpenEmergency,
              onAction: () => _navigate(2),
            ),
          ),
          _ShellDestination(
            title: LocalizationService.instance.translate('contact_us'),
            icon: Icons.support_agent_rounded,
            section: l.premiumAccount,
            builder: (context) =>
                ContactUsPage(onEmergency: () => _navigate(2)),
          ),
          _ShellDestination(
            title: LocalizationService.instance.translate('developers'),
            icon: Icons.engineering_rounded,
            section: l.premiumAccount,
            builder: (context) => const DevelopersPage(),
          ),
        ];

        final destination = destinations[_selectedIndex];
        void search() => showCitizenSearch(context, l, [
          for (final (index, entry) in destinations.indexed)
            (
              title: entry.title,
              description: entry.status ?? '',
              icon: entry.icon,
              open: () => _navigate(index),
            ),
          for (final tip in safetyTips(l))
            (
              title: tip.title,
              description: tip.body,
              icon: tip.icon,
              open: () => openSafetyTip(context, tip),
            ),
        ]);

        return CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.keyK, control: true):
                search,
            const SingleActivator(LogicalKeyboardKey.keyK, meta: true): search,
          },
          child: Focus(
            autofocus: true,
            child: Scaffold(
              backgroundColor: CitizenPalette.canvasFor(context),
              appBar: AppBar(
                toolbarHeight: 60,
                leading: mobile
                    ? null
                    : IconButton(
                        tooltip: _sidebarCollapsed
                            ? l.premiumExpand
                            : l.premiumCollapse,
                        icon: Icon(
                          _sidebarCollapsed ? Icons.menu_open : Icons.menu,
                        ),
                        onPressed: () => setState(
                          () => _sidebarCollapsed = !_sidebarCollapsed,
                        ),
                      ),
                backgroundColor: theme.colorScheme.surface,
                foregroundColor: theme.colorScheme.onSurface,
                elevation: 0,
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(1),
                  child: Divider(
                    height: 1,
                    color: theme.colorScheme.outlineVariant,
                  ),
                ),
                title: mobile
                    ? Text(destination.title, overflow: TextOverflow.ellipsis)
                    : Align(
                        alignment: Alignment.centerLeft,
                        child: SizedBox(
                          width: 430,
                          child: OutlinedButton(
                            onPressed: search,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: CitizenPalette.canvasFor(
                                context,
                              ),
                              foregroundColor: CitizenPalette.inkFor(context),
                              side: const BorderSide(
                                color: CitizenPalette.border,
                              ),
                              shape: const RoundedRectangleBorder(
                                borderRadius: CitizenPalette.radius,
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.search, size: 19),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    l.premiumSearch,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  Theme.of(context).platform ==
                                          TargetPlatform.macOS
                                      ? '⌘ K'
                                      : 'Ctrl K',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                actions: [
                  if (mobile)
                    IconButton(
                      tooltip: l.premiumSearch,
                      onPressed: search,
                      icon: const Icon(Icons.search),
                    ),
                  _LanguageSelector(),
                  _ProfileButton(
                    user: user,
                    account: _account!,
                    signOut: widget.signOut,
                    phoneVerification: widget.phoneVerification,
                    onHelpTap: () => _navigate(2),
                  ),
                ],
              ),
              drawer: mobile
                  ? _ShellDrawer(
                      destinations: destinations,
                      selectedIndex: _selectedIndex,
                      onSelected: _navigate,
                    )
                  : null,
              body: Container(
                color: CitizenPalette.canvasFor(context),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      if (!mobile)
                        _ShellRail(
                          destinations: destinations,
                          selectedIndex: _selectedIndex,
                          collapsed: _sidebarCollapsed,
                          onSelected: _navigate,
                        ),
                      Expanded(
                        child: CitizenPageEntrance(
                          key: ValueKey((owner, _selectedIndex)),
                          child: destination.builder(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              floatingActionButton: CyberSmartAssistant(onNavigate: _navigate),
            ),
          ),
        );
      },
    );
  }
}

class _LanguageSelector extends StatelessWidget {
  Future<void> _saveLanguage(String code) async {
    final SupportedLanguage? language = SupportedLanguage.fromCode(code);
    if (language != null) {
      await LanguagePreferenceService.instance.save(language);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String locale = LocalizationService.instance.currentLocale.value;
    return PopupMenuButton<String>(
      tooltip: LocalizationService.instance.translate('profile_language'),
      offset: const Offset(0, 48),
      popUpAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : const AnimationStyle(
              duration: CyberMotion.standard,
              reverseDuration: CyberMotion.fast,
              curve: CyberMotion.standardCurve,
              reverseCurve: Curves.easeInCubic,
            ),
      shape: RoundedRectangleBorder(
        borderRadius: CyberRadius.standardRadius,
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      onSelected: (locale) => _saveLanguage(locale),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'en',
          child: Text(
            LocalizationService.instance.translate('language_english'),
          ),
        ),
        PopupMenuItem(
          value: 'hi',
          child: Text(LocalizationService.instance.translate('language_hindi')),
        ),
        PopupMenuItem(
          value: 'mr',
          child: Text(
            LocalizationService.instance.translate('language_marathi'),
          ),
        ),
      ],
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Semantics(
          button: true,
          label:
              '${LocalizationService.instance.translate('profile_language')}: ${_languageName(locale)}',
          child: Container(
            height: 36,
            margin: const EdgeInsets.only(right: CyberSpacing.xs),
            padding: const EdgeInsets.symmetric(horizontal: CyberSpacing.sm),
            decoration: BoxDecoration(
              borderRadius: CyberRadius.standardRadius,
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.language_rounded,
                  size: CyberDimensions.iconMedium,
                  color: theme.colorScheme.secondary,
                ),
                CyberSpacing.horizontal(CyberSpacing.xs),
                Text(_languageName(locale), style: theme.textTheme.labelMedium),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _languageName(String code) {
    return SupportedLanguage.fromCode(code)?.nativeName ?? 'English';
  }
}

class _ProfileButton extends StatelessWidget {
  const _ProfileButton({
    required this.user,
    required this.account,
    this.onHelpTap,
    this.signOut,
    this.phoneVerification,
  });
  final Future<void> Function()? signOut;
  final CitizenPhoneVerification? phoneVerification;

  final User? user;
  final CitizenAccount account;
  final VoidCallback? onHelpTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: CyberAccountMenu(
        displayName: user?.displayName,
        email: user?.email,
        photoUrl: user?.photoURL,
        localPhoto: account.avatar,
        onProfile: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ProfileScreen(
                account: account,
                onHelpTap: () {
                  Navigator.of(context).pop();
                  onHelpTap?.call();
                },
                signOut: signOut,
                phoneVerification: phoneVerification,
              ),
            ),
          );
        },
        onSignOut: () => CyberAccountPreferences.confirmSignOut(
          context,
          onConfirm: signOut ?? () => AuthService.instance.logout(),
        ),
      ),
    );
  }
}

class _ShellDestination {
  const _ShellDestination({
    required this.title,
    required this.icon,
    required this.section,
    required this.builder,
    this.status,
  });

  final String title;
  final IconData icon;
  final String section;
  final WidgetBuilder builder;
  final String? status;
}

class _ShellRail extends StatelessWidget {
  const _ShellRail({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.collapsed,
  });

  final List<_ShellDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool collapsed;

  @override
  Widget build(BuildContext context) {
    final List<Widget> railItems = <Widget>[];
    String? currentSection;
    for (int index = 0; index < destinations.length; index++) {
      final _ShellDestination destination = destinations[index];
      if (destination.section != currentSection) {
        if (currentSection != null) {
          railItems.add(const SizedBox(height: CyberSpacing.md));
        }
        if (!collapsed) {
          railItems.add(_ShellSectionLabel(title: destination.section));
        }
        currentSection = destination.section;
      }
      if (index > 0 && destination.section == currentSection) {
        railItems.add(const SizedBox(height: CyberSpacing.xs));
      }
      final selected = selectedIndex == index;
      railItems.add(
        collapsed
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: IconButton(
                  key: ValueKey('citizen-nav-$index'),
                  tooltip: destination.title,
                  isSelected: selected,
                  selectedIcon: Icon(destination.icon, color: Colors.white),
                  style: IconButton.styleFrom(
                    backgroundColor: selected ? CitizenPalette.deep : null,
                  ),
                  icon: Icon(destination.icon, color: CitizenPalette.deep),
                  onPressed: () => onSelected(index),
                ),
              )
            : _RailItem(
                key: ValueKey('citizen-nav-$index'),
                destination: destination,
                selected: selected,
                onTap: () => onSelected(index),
              ),
      );
    }
    return Container(
      width: collapsed ? 64 : 220,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            CitizenPalette.adaptiveSurface(context, const Color(0xFFF0FAF8)),
            CitizenPalette.adaptiveSurface(context, const Color(0xFFF4FBFA)),
            CitizenPalette.adaptiveSurface(context, const Color(0xFFDDF5F2)),
          ],
        ),
        border: Border(right: BorderSide(color: CitizenPalette.border)),
      ),
      child: CustomPaint(
        painter: const CitizenWaveArtwork(vertical: true),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            collapsed ? 7 : 13,
            16,
            collapsed ? 7 : 13,
            12,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!collapsed)
                const Padding(
                  padding: EdgeInsets.only(left: 6, bottom: 16),
                  child: _BrandBlock(),
                )
              else
                Image.asset(
                  'assets/cyber_uday_mark.png',
                  width: 35,
                  height: 35,
                  excludeFromSemantics: true,
                ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(children: railItems),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RailItem extends StatelessWidget {
  const _RailItem({
    super.key,
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final _ShellDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Duration motion = CyberMotion.duration(context, CyberMotion.standard);
    return Semantics(
      selected: selected,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: InkWell(
          borderRadius: CyberRadius.standardRadius,
          hoverColor: theme.colorScheme.secondary.withValues(alpha: 0.06),
          focusColor: theme.colorScheme.secondary.withValues(alpha: 0.12),
          highlightColor: theme.colorScheme.secondary.withValues(alpha: 0.1),
          onTap: onTap,
          child: AnimatedContainer(
            duration: motion,
            curve: CyberMotion.standardCurve,
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
            constraints: const BoxConstraints(minHeight: 42),
            decoration: BoxDecoration(
              borderRadius: CyberRadius.standardRadius,
              color: selected ? CitizenPalette.deep : Colors.transparent,
              border: Border.all(
                color: selected
                    ? theme.colorScheme.secondary.withValues(alpha: 0.3)
                    : Colors.transparent,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  destination.icon,
                  size: 20,
                  color: selected
                      ? Colors.white
                      : CitizenPalette.accentFor(context),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        destination.title,
                        style: TextStyle(
                          fontSize: 13,
                          color: selected
                              ? Colors.white
                              : CitizenPalette.inkFor(context),
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                      if (destination.status != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          destination.status!,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: selected
                                ? Colors.white
                                : CitizenPalette.mutedFor(context),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ShellDrawer extends StatelessWidget {
  const _ShellDrawer({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<_ShellDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<Widget> drawerItems = <Widget>[];
    String? currentSection;
    for (int index = 0; index < destinations.length; index++) {
      final _ShellDestination destination = destinations[index];
      if (destination.section != currentSection) {
        drawerItems.add(_ShellSectionLabel(title: destination.section));
        currentSection = destination.section;
      }
      drawerItems.add(
        ListTile(
          key: ValueKey('citizen-nav-$index'),
          selected: selectedIndex == index,
          leading: Icon(destination.icon),
          title: Text(destination.title),
          subtitle: destination.status == null
              ? null
              : Text(destination.status!),
          mouseCursor: SystemMouseCursors.click,
          hoverColor: theme.colorScheme.secondary.withValues(alpha: 0.06),
          focusColor: theme.colorScheme.secondary.withValues(alpha: 0.12),
          onTap: () {
            Navigator.of(context).pop();
            onSelected(index);
          },
        ),
      );
    }
    return Drawer(
      backgroundColor: CitizenPalette.adaptiveSurface(
        context,
        const Color(0xFFF0FAF8),
      ),
      child: SafeArea(
        child: Column(
          children: [
            const Padding(padding: EdgeInsets.all(16), child: _BrandBlock()),
            Expanded(child: ListView(children: drawerItems)),
          ],
        ),
      ),
    );
  }
}

class _BrandBlock extends StatelessWidget {
  const _BrandBlock();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 43,
          height: 43,
          child: Image.asset(
            'assets/cyber_uday_mark.png',
            fit: BoxFit.contain,
            excludeFromSemantics: true,
          ),
        ),
        const SizedBox(height: 7),
        Text('CYBER UDAY', style: theme.textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          LocalizationService.instance.translate('brand_tagline'),
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _ShellSectionLabel extends StatelessWidget {
  const _ShellSectionLabel({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: CyberSpacing.xs),
        child: Text(
          title.toUpperCase(),
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.58),
            letterSpacing: 0,
          ),
        ),
      ),
    );
  }
}
