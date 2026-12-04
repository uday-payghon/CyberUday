import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import '../core/cyber_design_system.dart';
import '../core/localization/app_localizations_helper.dart';
import '../core/localization/auth_error_localizer.dart';
import '../dev/demo_dashboard_screen.dart';
import '../dev/development_access.dart';
import '../dev/team_portal/team_demo_workspace.dart';
import '../dev/portal_demo/cell_demo_screen.dart';
import '../dev/portal_demo/demo_referral_store.dart';
import '../dev/local_staff/local_staff_integration.dart';
import '../l10n/app_localizations.dart';
import '../services/auth_service.dart';
import '../services/citizen_phone_auth.dart';
import '../services/localization_service.dart';
import '../widgets/citizen_phone_dialog.dart';
import '../widgets/cyber_status_dialog.dart';
import 'signup_screen.dart';
import 'home/widgets/premium_citizen_style.dart';
import 'portals/restricted_portal.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    this.portal,
    this.signIn,
    this.googleSignIn,
    this.sendPasswordReset,
    this.phoneVerification,
  });

  final RestrictedPortal? portal;

  /// Optional authentication adapters for widget tests; production uses AuthService.
  /// These never grant portal authorization, even on successful completion.
  final Future<void> Function(String email, String password)? signIn;
  final Future<void> Function()? googleSignIn;
  final Future<void> Function(String email)? sendPasswordReset;
  final CitizenPhoneVerification? phoneVerification;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _emailFocus = FocusNode(debugLabel: 'Citizen login email');

  bool _loading = false;
  bool _showingDialog = false;
  bool get _busy => _loading || _showingDialog;
  bool _restrictedSignedIn = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    super.dispose();
  }

  AppLocalizations get _localizations =>
      appLocalizationsFor(LocalizationService.instance.currentLocale.value);

  Future<void> _login() async {
    if (_busy || (kReleaseMode && widget.portal != null)) return;
    final FormState? form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    setState(() => _loading = true);
    try {
      if (LocalStaffIntegration.instance.available) {
        final portal = widget.portal;
        if (portal == null) throw const LocalStaffAccessDenied();
        await LocalStaffIntegration.instance.signIn(
          portal,
          _emailController.text.trim(),
          _passwordController.text,
        );
        _passwordController.clear();
        if (mounted) {
          Navigator.of(
            context,
          ).pushReplacementNamed(LocalStaffIntegration.routeFor(portal));
        }
        return;
      }
      if (widget.signIn case final signIn?) {
        await signIn(_emailController.text.trim(), _passwordController.text);
      } else {
        await AuthService.instance.login(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      }
      _afterSignIn();
    } catch (error) {
      if (!mounted) return;
      await _presentDialog(
        () => showCyberAuthError(
          context,
          _localizations,
          error,
          messageOverride: error is LocalStaffAccessDenied
              ? error.toString()
              : null,
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loginWithGoogle() async {
    if (_busy ||
        LocalStaffIntegration.instance.available ||
        (kReleaseMode && widget.portal != null)) {
      return;
    }
    var focusEmail = false;
    setState(() => _loading = true);
    try {
      if (widget.googleSignIn case final signIn?) {
        await signIn();
      } else {
        await AuthService.instance.signInWithGoogle();
      }
      _afterSignIn();
    } catch (error) {
      if (!mounted) return;
      focusEmail = await _presentDialog(
        () => showCyberAuthError(context, _localizations, error, google: true),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
        if (focusEmail) _emailFocus.requestFocus();
      }
    }
  }

  void _afterSignIn() {
    if (!mounted || widget.portal == null) return;
    _passwordController.clear();
    // Identity verification is not staff authorization. Never open a demo or
    // protected dashboard from this client-only destination selection.
    setState(() => _restrictedSignedIn = true);
  }

  Future<void> _loginWithPhone() async {
    final verification = widget.phoneVerification;
    if (!kDebugMode ||
        widget.portal != null ||
        verification == null ||
        _busy ||
        LocalStaffIntegration.instance.available) {
      return;
    }
    await _presentDialog(
      () => showCitizenPhoneDialog(context, _localizations, verification),
    );
    if (mounted) setState(() {});
  }

  void _backToCitizen() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed('/');
    }
  }

  Future<void> _resetPassword() async {
    if (_busy ||
        LocalStaffIntegration.instance.available ||
        (kReleaseMode && widget.portal != null)) {
      return;
    }
    final AppLocalizations localizations = _localizations;
    final String email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      _emailFocus.requestFocus();
      await _presentDialog(
        () => showCyberStatusDialog(
          context,
          title: localizations.authResetDialogTitle,
          message: localizations.authResetEmailPrompt,
          primaryLabel: MaterialLocalizations.of(context).okButtonLabel,
        ),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      try {
        await (widget.sendPasswordReset ??
            AuthService.instance.sendPasswordResetEmail)(email);
      } catch (error) {
        // Keep the confirmation neutral even if the project reveals unknown users.
        if (authErrorCode(error) != 'user-not-found') rethrow;
      }
      if (!mounted) return;
      await _presentDialog(
        () => showCyberStatusDialog(
          context,
          title: localizations.authResetDialogTitle,
          message: localizations.authResetDialogMessage,
          primaryLabel: MaterialLocalizations.of(context).okButtonLabel,
          tone: CyberDialogTone.success,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      await _presentDialog(
        () => showCyberAuthError(context, localizations, error),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<bool> _presentDialog(Future<bool> Function() show) async {
    _showingDialog = true;
    setState(() => _loading = false);
    try {
      return await show();
    } finally {
      _showingDialog = false;
    }
  }

  void _openSignUp() {
    if (_loading) return;
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const SignUpScreen()));
  }

  void _openDemoDashboard() {
    if (!cyberUdayDevelopmentAccessEnabled || _loading) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const DemoDashboardScreen()),
    );
  }

  void _openTeamDemo() {
    if (widget.portal != RestrictedPortal.team || !teamDemoEnabled) {
      return;
    }
    final navigator = Navigator.of(context);
    if (TeamDemoWorkspace.instance.begin()) {
      navigator.pushReplacementNamed(TeamDemoWorkspace.routeName);
    }
  }

  void _openCellDemo() {
    if (widget.portal != RestrictedPortal.cyberCell || !cellDemoEnabled) return;
    if (cellDemoSession.begin()) {
      Navigator.of(context).pushReplacementNamed(cellDemoRoute);
    }
  }

  Future<void> _passkeyLogin() async {
    final portal = widget.portal;
    if (portal == null || _loading) return;
    setState(() => _loading = true);
    try {
      await LocalStaffIntegration.instance.signInWithPasskey(portal);
      if (mounted) {
        Navigator.of(
          context,
        ).pushReplacementNamed(LocalStaffIntegration.routeFor(portal));
      }
    } catch (_) {
      if (mounted) {
        await _presentDialog(
          () => showCyberAuthError(
            context,
            _localizations,
            const AuthFailure('Passkey unavailable'),
            messageOverride:
                'Passkey unavailable or cancelled. Use email/password to recover local access.',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: LocalizationService.instance.currentLocale,
      builder: (BuildContext context, String localeCode, Widget? child) {
        final AppLocalizations localizations = appLocalizationsFor(localeCode);
        final ThemeData authTheme = Theme.of(context);
        final portal = widget.portal;
        final localIntegration = LocalStaffIntegration.instance.available;
        final portalTitle = portal == RestrictedPortal.team
            ? localizations.portalTeamLogin
            : localizations.portalCellLogin;
        final form = _SignInForm(
          formKey: _formKey,
          emailController: _emailController,
          emailFocus: _emailFocus,
          passwordController: _passwordController,
          localizations: localizations,
          loading: _loading,
          heading: portal == null ? null : portalTitle,
          localIntegration: localIntegration,
          onLogin: _login,
          onGoogleLogin: _loginWithGoogle,
          onPhoneLogin:
              kDebugMode &&
                  portal == null &&
                  !localIntegration &&
                  widget.phoneVerification != null
              ? _loginWithPhone
              : null,
          onResetPassword: _resetPassword,
          onCreateAccount: portal == null && !localIntegration
              ? _openSignUp
              : null,
          onDemoAccess: portal == null && cyberUdayDevelopmentAccessEnabled
              ? _openDemoDashboard
              : null,
        );
        return Theme(
          data: authTheme,
          child: Scaffold(
            backgroundColor: authTheme.scaffoldBackgroundColor,
            appBar: portal == null
                ? null
                : AppBar(
                    leading: IconButton(
                      tooltip: localizations.portalBackCitizen,
                      onPressed: _loading ? null : _backToCitizen,
                      icon: const Icon(Icons.arrow_back),
                    ),
                    title: Text(
                      portalTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    actions: const [CyberLanguageButton()],
                  ),
            body: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final bool wide = constraints.maxWidth >= 1000;
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: wide
                                ? CyberSpacing.page
                                : CyberSpacing.md,
                            vertical: CyberSpacing.xl,
                          ),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: portal == null ? 1120 : 560,
                            ),
                            child: portal != null
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      _CitizenBrandPanel(
                                        localizations: localizations,
                                        alignStart: true,
                                        compact: true,
                                      ),
                                      CyberSpacing.vertical(CyberSpacing.lg),
                                      if (portal ==
                                              RestrictedPortal.cyberCell &&
                                          cellDemoEnabled) ...[
                                        FilledButton.icon(
                                          key: const ValueKey(
                                            'cell-demo-login',
                                          ),
                                          onPressed: _openCellDemo,
                                          icon: const Icon(
                                            Icons.science_outlined,
                                          ),
                                          label: Text(
                                            localizations.cpDemoLogin,
                                          ),
                                        ),
                                        CyberSpacing.vertical(CyberSpacing.xs),
                                        Text(localizations.cpDemoNotice),
                                        Text(localizations.cpSessionNotice),
                                        const Divider(height: CyberSpacing.xxl),
                                      ],
                                      if (portal == RestrictedPortal.team &&
                                          teamDemoEnabled) ...[
                                        Text(
                                          localizations.teamIdentity,
                                          style: authTheme.textTheme.titleLarge,
                                        ),
                                        CyberSpacing.vertical(CyberSpacing.md),
                                        FilledButton.icon(
                                          key: const ValueKey(
                                            'team-demo-login',
                                          ),
                                          style: FilledButton.styleFrom(
                                            minimumSize: const Size.fromHeight(
                                              56,
                                            ),
                                          ),
                                          onPressed: _openTeamDemo,
                                          icon: const Icon(
                                            Icons.science_outlined,
                                          ),
                                          label: Text(
                                            localizations.teamDemoContinue,
                                          ),
                                        ),
                                        CyberSpacing.vertical(CyberSpacing.xs),
                                        Text(localizations.teamDemoCaption),
                                        CyberSpacing.vertical(CyberSpacing.xs),
                                        Text(
                                          localizations.teamDemoRefresh,
                                          style: authTheme.textTheme.bodySmall,
                                        ),
                                        const Divider(height: CyberSpacing.xxl),
                                        if (!localIntegration)
                                          Text(
                                            localizations.teamStaffRestricted,
                                            style:
                                                authTheme.textTheme.titleMedium,
                                          ),
                                        CyberSpacing.vertical(CyberSpacing.sm),
                                      ],
                                      Icon(
                                        Icons.lock_outline,
                                        size: 40,
                                        color: CyberColors.brandAccent,
                                      ),
                                      CyberSpacing.vertical(CyberSpacing.md),
                                      Text(
                                        localIntegration
                                            ? 'LOCAL INTEGRATION - Firebase Auth emulator and scoped local PostgreSQL. Synthetic test accounts only.'
                                            : localizations.portalRestriction,
                                      ),
                                      if (portal ==
                                          RestrictedPortal.cyberCell) ...[
                                        CyberSpacing.vertical(CyberSpacing.md),
                                        Text(localizations.portalNoAffiliation),
                                      ],
                                      CyberSpacing.vertical(CyberSpacing.lg),
                                      if (_restrictedSignedIn) ...[
                                        Text(
                                          localizations.portalRestricted,
                                          style:
                                              authTheme.textTheme.headlineSmall,
                                        ),
                                        CyberSpacing.vertical(CyberSpacing.md),
                                        Text(
                                          localizations
                                              .portalSignedInRestricted,
                                        ),
                                      ] else if (localIntegration ||
                                          !kReleaseMode)
                                        form,
                                      if (localIntegration &&
                                          LocalStaffIntegration
                                              .instance
                                              .passkeysAvailable) ...[
                                        const SizedBox(height: 12),
                                        OutlinedButton.icon(
                                          onPressed: _loading
                                              ? null
                                              : _passkeyLogin,
                                          icon: const Icon(Icons.key),
                                          label: const Text(
                                            'Sign in with passkey',
                                          ),
                                        ),
                                      ],
                                      CyberSpacing.vertical(CyberSpacing.md),
                                      TextButton.icon(
                                        onPressed: _loading
                                            ? null
                                            : _backToCitizen,
                                        icon: const Icon(Icons.arrow_back),
                                        label: Text(
                                          localizations.portalBackCitizen,
                                        ),
                                      ),
                                    ],
                                  )
                                : wide
                                ? Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            _CitizenBrandPanel(
                                              localizations: localizations,
                                              alignStart: true,
                                            ),
                                            CyberSpacing.vertical(
                                              CyberSpacing.lg,
                                            ),
                                            _SecondaryLogins(
                                              localizations: localizations,
                                              enabled: !_loading,
                                              horizontal: true,
                                            ),
                                          ],
                                        ),
                                      ),
                                      CyberSpacing.horizontal(
                                        CyberSpacing.page,
                                      ),
                                      SizedBox(width: 420, child: form),
                                    ],
                                  )
                                : Column(
                                    children: [
                                      _CitizenBrandPanel(
                                        localizations: localizations,
                                      ),
                                      CyberSpacing.vertical(CyberSpacing.xxl),
                                      form,
                                      CyberSpacing.vertical(CyberSpacing.xl),
                                      _SecondaryLogins(
                                        localizations: localizations,
                                        enabled: !_loading,
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SecondaryLogins extends StatelessWidget {
  const _SecondaryLogins({
    required this.localizations,
    required this.enabled,
    this.horizontal = false,
  });
  final AppLocalizations localizations;
  final bool enabled;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    Widget button(RestrictedPortal portal) => OutlinedButton.icon(
      style: horizontal
          ? OutlinedButton.styleFrom(minimumSize: const Size(0, 72))
          : null,
      onPressed: enabled
          ? () => Navigator.pushNamed(context, portal.routeName)
          : null,
      icon: Icon(
        portal == RestrictedPortal.team
            ? Icons.groups_outlined
            : Icons.account_balance_outlined,
      ),
      label: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(
          portal == RestrictedPortal.team
              ? localizations.portalTeamLogin
              : localizations.portalCellLogin,
          textAlign: TextAlign.center,
        ),
      ),
    );
    return horizontal
        ? IntrinsicHeight(
            child: Row(
              key: const Key('secondary-logins'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: button(RestrictedPortal.team)),
                CyberSpacing.horizontal(CyberSpacing.sm),
                Expanded(child: button(RestrictedPortal.cyberCell)),
              ],
            ),
          )
        : Column(
            key: const Key('secondary-logins'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final portal in RestrictedPortal.values) ...[
                button(portal),
                CyberSpacing.vertical(CyberSpacing.sm),
              ],
            ],
          );
  }
}

class _CitizenBrandPanel extends StatelessWidget {
  const _CitizenBrandPanel({
    required this.localizations,
    this.alignStart = false,
    this.compact = false,
  });

  final AppLocalizations localizations;
  final bool alignStart;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    if (compact) {
      return Row(
        children: [
          Semantics(
            image: true,
            label: localizations.authBrandLine,
            child: const CitizenBrandMark(size: 64),
          ),
          CyberSpacing.horizontal(CyberSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('CYBER UDAY', style: theme.textTheme.titleLarge),
                Text(
                  localizations.authBrandLine,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.secondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }
    final CrossAxisAlignment axis = alignStart
        ? CrossAxisAlignment.start
        : CrossAxisAlignment.center;
    return Column(
      crossAxisAlignment: axis,
      children: [
        Semantics(
          image: true,
          label: localizations.authBrandLine,
          child: CitizenBrandMark(size: alignStart ? 112 : 88),
        ),
        CyberSpacing.vertical(CyberSpacing.lg),
        Text(
          'CYBER UDAY',
          style: theme.textTheme.headlineLarge,
          textAlign: alignStart ? TextAlign.left : TextAlign.center,
        ),
        CyberSpacing.vertical(CyberSpacing.xs),
        Text(
          localizations.authBrandLine,
          style: theme.textTheme.titleLarge?.copyWith(
            color: theme.colorScheme.secondary,
          ),
          textAlign: alignStart ? TextAlign.left : TextAlign.center,
        ),
        CyberSpacing.vertical(CyberSpacing.md),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Text(
            localizations.authSignInIntro,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
            ),
            textAlign: alignStart ? TextAlign.left : TextAlign.center,
          ),
        ),
      ],
    );
  }
}

class _SignInForm extends StatelessWidget {
  const _SignInForm({
    required this.formKey,
    required this.emailController,
    required this.emailFocus,
    required this.passwordController,
    required this.localizations,
    required this.loading,
    required this.onLogin,
    required this.onGoogleLogin,
    this.onPhoneLogin,
    required this.onResetPassword,
    required this.onCreateAccount,
    this.onDemoAccess,
    this.heading,
    this.localIntegration = false,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final FocusNode emailFocus;
  final TextEditingController passwordController;
  final AppLocalizations localizations;
  final bool loading;
  final VoidCallback onLogin;
  final VoidCallback onGoogleLogin;
  final VoidCallback? onPhoneLogin;
  final VoidCallback onResetPassword;
  final VoidCallback? onCreateAccount;
  final VoidCallback? onDemoAccess;
  final String? heading;
  final bool localIntegration;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return CyberCard(
      variant: CyberCardVariant.elevated,
      padding: const EdgeInsets.all(CyberSpacing.xl),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              heading ?? localizations.authWelcomeBack,
              style: theme.textTheme.headlineMedium,
            ),
            CyberSpacing.vertical(CyberSpacing.xs),
            Text(
              localizations.authSignInIntro,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            CyberSpacing.vertical(CyberSpacing.xl),
            TextFormField(
              controller: emailController,
              focusNode: emailFocus,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.username],
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: localizations.authEmailLabel,
                prefixIcon: const Icon(Icons.alternate_email_rounded),
              ),
              validator: (value) {
                final String text = value?.trim() ?? '';
                return text.isEmpty || !text.contains('@')
                    ? localizations.authEmailValidation
                    : null;
              },
            ),
            CyberSpacing.vertical(CyberSpacing.md),
            TextFormField(
              controller: passwordController,
              obscureText: true,
              autofillHints: const [AutofillHints.password],
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: localizations.authPasswordLabel,
                prefixIcon: const Icon(Icons.lock_outline_rounded),
              ),
              validator: (value) => (value ?? '').isEmpty
                  ? localizations.authPasswordValidation
                  : null,
              onFieldSubmitted: (_) => loading ? null : onLogin(),
            ),
            CyberSpacing.vertical(CyberSpacing.lg),
            CyberButton(
              label: localizations.authSignIn,
              onPressed: loading ? null : onLogin,
              isLoading: loading,
              expand: true,
              icon: const Icon(Icons.arrow_forward_rounded),
              semanticLabel: localizations.authSignIn,
            ),
            CyberSpacing.vertical(CyberSpacing.sm),
            if (!localIntegration)
              OutlinedButton.icon(
                onPressed: loading ? null : onGoogleLogin,
                icon: const Icon(Icons.g_mobiledata_rounded, size: 28),
                label: Text(localizations.authContinueGoogle),
              ),
            if (onPhoneLogin != null) ...[
              CyberSpacing.vertical(CyberSpacing.sm),
              OutlinedButton.icon(
                onPressed: loading ? null : onPhoneLogin,
                icon: const Icon(Icons.smartphone_rounded),
                label: Text(localizations.phoneContinue),
              ),
            ],
            CyberSpacing.vertical(CyberSpacing.sm),
            if (!localIntegration)
              _SecurityNotice(text: localizations.authSecurityNotice),
            if (!localIntegration)
              Align(
                alignment: Alignment.center,
                child: TextButton(
                  onPressed: loading ? null : onResetPassword,
                  child: Text(localizations.authForgotPassword),
                ),
              ),
            if (onCreateAccount != null) ...[
              const Divider(height: CyberSpacing.lg),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: CyberSpacing.xxs,
                children: [
                  Text(
                    localizations.authNoAccount,
                    style: theme.textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  TextButton(
                    onPressed: loading ? null : onCreateAccount,
                    child: Text(localizations.authCreateAccount),
                  ),
                ],
              ),
            ],
            if (onDemoAccess != null) ...[
              const Divider(height: CyberSpacing.lg),
              Text(
                localizations.authDevPreview,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.64),
                ),
              ),
              CyberSpacing.vertical(CyberSpacing.xs),
              CyberButton(
                label: localizations.authDevAccessDashboard,
                variant: CyberButtonVariant.secondary,
                icon: const Icon(Icons.visibility_outlined),
                expand: true,
                onPressed: loading ? null : onDemoAccess,
                semanticLabel: localizations.authDevAccessDashboard,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SecurityNotice extends StatelessWidget {
  const _SecurityNotice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.verified_user_outlined,
          size: 16,
          color: theme.colorScheme.secondary,
        ),
        CyberSpacing.horizontal(CyberSpacing.xs),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.64),
            ),
          ),
        ),
      ],
    );
  }
}
