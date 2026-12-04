import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/cyber_design_system.dart';
import '../../l10n/app_localizations.dart';
import '../../services/citizen_build_info.dart';
import '../../services/citizen_preferences.dart';
import '../../services/reload_citizen_app.dart';
import '../../services/localization_service.dart';
import '../../widgets/cyber_status_dialog.dart';
import '../home/widgets/premium_citizen_style.dart';

class ProfilePanel extends StatelessWidget {
  const ProfilePanel({
    super.key,
    required this.title,
    required this.icon,
    required this.children,
  });
  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => CitizenSurface(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            CitizenGlyph(icon, size: 39),
            const SizedBox(width: 11),
            Expanded(child: CitizenSectionTitle(title)),
          ],
        ),
        const SizedBox(height: 14),
        ...children,
      ],
    ),
  );
}

class ProfilePreferencesPanel extends StatelessWidget {
  const ProfilePreferencesPanel(this.l, {super.key, required this.locale});
  final AppLocalizations l;
  final String locale;

  Future<void> _apply(BuildContext context, Future<bool> change) async {
    if (await change || !context.mounted) return;
    await showCyberStatusDialog(
      context,
      title: l.profPreferences,
      message: l.profPrefsNotSaved,
      primaryLabel: MaterialLocalizations.of(context).okButtonLabel,
      tone: CyberDialogTone.warning,
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = CitizenPreferenceStore.instance;
    return ValueListenableBuilder<CitizenPreferences>(
      valueListenable: store,
      builder: (context, prefs, _) => ProfilePanel(
        title: l.profPreferences,
        icon: Icons.tune_rounded,
        children: [
          Text(
            l.profAppearance,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          DropdownButton<ThemeMode>(
            key: const ValueKey('citizen-appearance'),
            isExpanded: true,
            value: prefs.theme,
            items: [
              DropdownMenuItem(
                value: ThemeMode.light,
                child: Text(l.profLight),
              ),
              DropdownMenuItem(value: ThemeMode.dark, child: Text(l.profDark)),
              DropdownMenuItem(
                value: ThemeMode.system,
                child: Text(l.profSystem),
              ),
            ],
            onChanged: (value) {
              if (value != null) _apply(context, store.setTheme(value));
            },
          ),
          const Divider(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.language),
            title: Text(
              LocalizationService.instance.translate('profile_language'),
            ),
            subtitle: Text(CyberAccountPreferences.languageName(locale)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => CyberAccountPreferences.chooseLanguage(context),
          ),
          const Divider(),
          const SizedBox(height: 6),
          Text(l.profAccess, style: Theme.of(context).textTheme.titleMedium),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.profMotion),
            value: prefs.reduceMotion,
            onChanged: (value) =>
                _apply(context, store.setReducedMotion(value)),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.profContrast),
            value: prefs.highContrast,
            onChanged: (value) => _apply(context, store.setHighContrast(value)),
          ),
        ],
      ),
    );
  }
}

class ProfileUpdatesPanel extends StatefulWidget {
  const ProfileUpdatesPanel(this.l, {super.key});
  final AppLocalizations l;
  @override
  State<ProfileUpdatesPanel> createState() => _ProfileUpdatesPanelState();
}

class _ProfileUpdatesPanelState extends State<ProfileUpdatesPanel> {
  bool _checking = false;
  CitizenUpdateState? _state;
  CitizenBuildInfo? _hosted;

  Future<void> _check() async {
    if (_checking) return;
    setState(() => _checking = true);
    final result = await CitizenBuildInfo.checkWeb();
    if (!mounted) return;
    setState(() {
      _checking = false;
      _state = result.state;
      _hosted = result.hosted;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    final build = CitizenBuildInfo.loaded;
    final message = switch (_state) {
      CitizenUpdateState.newer => l.profNewBuild,
      CitizenUpdateState.current => l.profUpToDate,
      CitizenUpdateState.older => l.profRemoteOlder,
      CitizenUpdateState.unavailable => l.profCheckFailed,
      null => null,
    };
    return ProfilePanel(
      title: l.profAbout,
      icon: Icons.info_outline,
      children: [
        Text(
          build.known
              ? '${l.profVersion}: ${build.label}'
              : l.profVersionMissing,
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.open_in_new),
          title: Text(l.profWebsite),
          subtitle: const Text('cyberuday.in'),
          onTap: () => openProfileLink(context, l, Uri.https('cyberuday.in')),
        ),
        if (!kIsWeb)
          Text(l.profNativeUpdate)
        else ...[
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: _checking ? null : _check,
              icon: _checking
                  ? const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.update),
              label: Text(l.profCheckUpdates),
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 9),
            Semantics(
              liveRegion: true,
              child: Text(
                [message, if (_hosted != null) _hosted!.label].join(' '),
              ),
            ),
          ],
          if (_state == CitizenUpdateState.newer)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () async {
                  final confirmed = await showCyberStatusDialog(
                    context,
                    title: l.profReload,
                    message: l.profReloadWarning,
                    primaryLabel: l.profReload,
                    secondaryLabel: MaterialLocalizations.of(
                      context,
                    ).cancelButtonLabel,
                    tone: CyberDialogTone.warning,
                  );
                  if (mounted && confirmed) reloadCitizenApp();
                },
                child: Text(l.profReload),
              ),
            ),
        ],
      ],
    );
  }
}

class ProfileHelpPanel extends StatelessWidget {
  const ProfileHelpPanel(this.l, {super.key, this.onEmergency});
  final AppLocalizations l;
  final VoidCallback? onEmergency;

  @override
  Widget build(BuildContext context) => ProfilePanel(
    title: l.profHelp,
    icon: Icons.help_outline,
    children: [
      Text(l.profFaq, style: Theme.of(context).textTheme.titleMedium),
      for (final (title, message) in [
        (l.profFaqReports, l.betaSubmissionUnavailable),
        (l.profFaqScans, l.profFaqScanAnswer),
        (l.profPrivacy, l.profPrivacyHelp),
        (l.profRecovery, l.profRecoveryHelp),
      ])
        ExpansionTile(
          expansionAnimationStyle: MediaQuery.disableAnimationsOf(context)
              ? AnimationStyle.noAnimation
              : null,
          tilePadding: EdgeInsets.zero,
          childrenPadding: const EdgeInsets.only(bottom: 14),
          title: Text(title),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(alignment: Alignment.centerLeft, child: Text(message)),
          ],
        ),
      if (onEmergency != null)
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: onEmergency,
            icon: const Icon(Icons.emergency_outlined),
            label: Text(l.citizenOpenEmergency),
          ),
        ),
    ],
  );
}

Future<void> openProfileLink(
  BuildContext context,
  AppLocalizations l,
  Uri destination,
) async {
  var opened = false;
  try {
    opened = await launchUrl(destination, mode: LaunchMode.externalApplication);
  } catch (_) {
    // Some clients block a new window.
  }
  if (opened || !context.mounted) return;
  await showCyberStatusDialog(
    context,
    title: l.profHelp,
    message: l.profLinkFailed,
    primaryLabel: MaterialLocalizations.of(context).okButtonLabel,
    tone: CyberDialogTone.error,
  );
}
