import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/cyber_design_system.dart';
import '../core/localization/app_localizations_helper.dart';
import '../l10n/app_localizations.dart';
import '../services/auth_service.dart';
import '../services/citizen_account.dart';
import '../services/citizen_phone_auth.dart';
import '../services/localization_service.dart';
import '../widgets/citizen_phone_dialog.dart';
import 'home/widgets/citizen_feature_state.dart';
import 'home/widgets/premium_citizen_style.dart';
import 'profile/profile_editors.dart';
import 'profile/profile_panels.dart';

class ProfileIdentity {
  const ProfileIdentity({this.displayName, this.email, this.photoUrl});

  factory ProfileIdentity.fromUser(User? user) => ProfileIdentity(
    displayName: user?.displayName,
    email: user?.email,
    photoUrl: user?.photoURL,
  );
  final String? displayName;
  final String? email;
  final String? photoUrl;
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    this.account,
    this.user,
    this.identity,
    this.onHelpTap,
    this.signOut,
    this.phoneVerification,
  });

  final CitizenAccount? account;
  final User? user;
  final ProfileIdentity? identity;
  final VoidCallback? onHelpTap;
  final Future<void> Function()? signOut;
  final CitizenPhoneVerification? phoneVerification;

  @override
  Widget build(BuildContext context) {
    final state = account;
    return ValueListenableBuilder<String>(
      valueListenable: LocalizationService.instance.currentLocale,
      builder: (context, locale, _) => state == null
          ? _profile(context, locale, user)
          : ListenableBuilder(
              listenable: state,
              builder: (context, _) => _profile(context, locale, state.user),
            ),
    );
  }

  Widget _profile(BuildContext context, String locale, User? current) {
    final l = appLocalizationsFor(locale);
    final t = LocalizationService.instance.translate;
    final editable = account != null && current != null;
    final data = current != null
        ? ProfileIdentity.fromUser(current)
        : identity ?? const ProfileIdentity();
    final verified = current == null || current.email == null
        ? l.profVerifyUnknown
        : current.emailVerified
        ? l.profVerified
        : l.profUnverified;
    return Scaffold(
      appBar: AppBar(title: Text(t('profile_title'))),
      backgroundColor: CitizenPalette.canvasFor(context),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 42),
              children: [
                CitizenPageEntrance(
                  child: _IdentityHero(
                    identity: data,
                    l: l,
                    accountLabel: t('profile_account_label'),
                    verified: verified,
                    avatar: account?.avatar,
                    onEdit: editable
                        ? () => openProfileEditor(
                            context,
                            l,
                            account!,
                            ProfileEditorKind.name,
                          )
                        : null,
                    onPhoto: editable
                        ? () => openProfileEditor(
                            context,
                            l,
                            account!,
                            ProfileEditorKind.avatar,
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, box) {
                    final preferences = ProfilePreferencesPanel(
                      l,
                      locale: locale,
                    );
                    final privacy = _security(context, l, current, verified);
                    final updates = ProfileUpdatesPanel(l);
                    final help = ProfileHelpPanel(l, onEmergency: onHelpTap);
                    Widget stack(Widget first, Widget second) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [first, const SizedBox(height: 16), second],
                    );
                    return box.maxWidth >= 760
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: stack(privacy, help)),
                              const SizedBox(width: 16),
                              Expanded(child: stack(preferences, updates)),
                            ],
                          )
                        : stack(
                            stack(privacy, preferences),
                            stack(updates, help),
                          );
                  },
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.logout),
                    label: Text(t('profile_sign_out')),
                    onPressed: () => CyberAccountPreferences.confirmSignOut(
                      context,
                      onConfirm: () async {
                        if (context.mounted && Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                        }
                        await (signOut ?? AuthService.instance.logout)();
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _security(
    BuildContext context,
    AppLocalizations l,
    User? current,
    String verification,
  ) {
    final providers =
        current?.providerData.map((data) => data.providerId).toSet() ?? {};
    final describe = providers
        .map(
          (provider) => switch (provider) {
            'password' => l.profPasswordProvider,
            'google.com' => 'Google',
            'phone' => l.phoneProvider,
            final other => other,
          },
        )
        .join(' · ');
    return ProfilePanel(
      title: l.profSecurity,
      icon: Icons.lock_outline,
      children: [
        Text(l.profProvider, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(describe.isEmpty ? l.profUnavailable : describe),
        const SizedBox(height: 4),
        Text(verification),
        if (current != null && current.phoneNumber != null) ...[
          const SizedBox(height: 12),
          Text(l.phoneVerifiedLabel),
          Text(current.phoneNumber!),
        ],
        if (kDebugMode &&
            current != null &&
            account != null &&
            phoneVerification != null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () async {
                final saved = await showCitizenPhoneDialog(
                  context,
                  l,
                  phoneVerification!,
                  ownerUid: current.uid,
                  replacing: current.phoneNumber != null,
                );
                if (saved) account!.refreshSessionDetails();
              },
              icon: const Icon(Icons.smartphone),
              label: Text(
                current.phoneNumber == null ? l.phoneAdd : l.phoneChange,
              ),
            ),
          ),
        if (account?.hasPassword ?? false)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => openProfileEditor(
                context,
                l,
                account!,
                ProfileEditorKind.password,
              ),
              icon: const Icon(Icons.password_rounded),
              label: Text(l.profPassword),
            ),
          )
        else if (providers.contains('google.com')) ...[
          const SizedBox(height: 12),
          Text(l.profGoogleSecurity),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => openProfileLink(
                context,
                l,
                Uri.https('myaccount.google.com', '/security'),
              ),
              child: const Text('Google Account'),
            ),
          ),
        ],
        const Divider(),
        ExpansionTile(
          expansionAnimationStyle: MediaQuery.disableAnimationsOf(context)
              ? AnimationStyle.noAnimation
              : null,
          tilePadding: EdgeInsets.zero,
          title: Text(l.profRecovery),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(l.profRecoveryHelp),
            ),
          ],
        ),
        ExpansionTile(
          expansionAnimationStyle: MediaQuery.disableAnimationsOf(context)
              ? AnimationStyle.noAnimation
              : null,
          tilePadding: EdgeInsets.zero,
          title: Text(l.profPrivacy),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(l.profPrivacyHelp),
            ),
          ],
        ),
      ],
    );
  }
}

class _IdentityHero extends StatelessWidget {
  const _IdentityHero({
    required this.identity,
    required this.l,
    required this.accountLabel,
    required this.verified,
    this.avatar,
    this.onEdit,
    this.onPhoto,
  });
  final ProfileIdentity identity;
  final AppLocalizations l;
  final String accountLabel;
  final String verified;
  final Uint8List? avatar;
  final VoidCallback? onEdit;
  final VoidCallback? onPhoto;

  @override
  Widget build(BuildContext context) {
    final email = identity.email?.trim();
    final display = identity.displayName?.trim();
    final name = display != null && display.isNotEmpty
        ? display
        : email != null && email.isNotEmpty
        ? email.split('@').first
        : LocalizationService.instance.translate('profile_citizen_fallback');
    return ClipRRect(
      borderRadius: CitizenPalette.radius,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              CitizenPalette.adaptiveSurface(context, const Color(0xFFF0FBF9)),
              CitizenPalette.adaptiveSurface(context, const Color(0xFFBFECE8)),
            ],
          ),
          borderRadius: CitizenPalette.radius,
        ),
        child: CustomPaint(
          painter: const CitizenWaveArtwork(),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: LayoutBuilder(
              builder: (context, box) {
                final wide = box.maxWidth >= 580;
                final photo = CyberAccountAvatar(
                  displayName: display,
                  email: email,
                  photoUrl: identity.photoUrl,
                  localPhoto: avatar,
                  semanticLabel: LocalizationService.instance.translate(
                    'profile_avatar_label',
                  ),
                  radius: wide ? 44 : 38,
                );
                final detail = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      accountLabel,
                      style: TextStyle(
                        color: CitizenPalette.accentFor(context),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Semantics(
                      header: true,
                      child: Text(
                        name,
                        style: Theme.of(context).textTheme.headlineMedium,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (email != null && email.isNotEmpty)
                      SelectableText(
                        email,
                        style: TextStyle(
                          color: CitizenPalette.mutedFor(context),
                        ),
                      ),
                    const SizedBox(height: 6),
                    Text(verified),
                    if (onEdit != null || onPhoto != null) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (onEdit != null)
                            FilledButton.icon(
                              onPressed: onEdit,
                              icon: const Icon(Icons.edit_outlined),
                              label: Text(l.profEdit),
                            ),
                          if (onPhoto != null)
                            OutlinedButton.icon(
                              onPressed: onPhoto,
                              icon: const Icon(Icons.add_a_photo_outlined),
                              label: Text(l.profAvatar),
                            ),
                        ],
                      ),
                    ],
                  ],
                );
                if (!wide) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [photo, const SizedBox(height: 13), detail],
                  );
                }
                return Row(
                  children: [
                    photo,
                    const SizedBox(width: 20),
                    Expanded(child: detail),
                    if (box.maxWidth >= 800)
                      Image.asset(
                        'assets/premium_security_laptop.png',
                        width: 220,
                        height: 135,
                        fit: BoxFit.contain,
                        excludeFromSemantics: true,
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
