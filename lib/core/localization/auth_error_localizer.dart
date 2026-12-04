import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../services/auth_service.dart';
import '../../widgets/cyber_status_dialog.dart';

String? authErrorCode(Object error) => switch (error) {
  AuthFailure(:final code) => code,
  FirebaseAuthException(:final code) => code,
  _ => null,
};

String localizedAuthError(AppLocalizations localizations, Object error) {
  return switch (authErrorCode(error)) {
    'account-exists-with-different-credential' =>
      localizations.authErrorAccountDifferent,
    'invalid-credential' => localizations.authErrorInvalidCredential,
    'invalid-email' => localizations.authErrorInvalidEmail,
    'user-not-found' ||
    'wrong-password' ||
    'invalid-login-credentials' => localizations.authErrorIncorrectCredentials,
    'email-already-in-use' => localizations.authErrorEmailInUse,
    'weak-password' => localizations.authErrorWeakPassword,
    'network-request-failed' => localizations.authErrorNetwork,
    'user-disabled' => localizations.authErrorUserDisabled,
    'too-many-requests' => localizations.authErrorTooManyRequests,
    'captcha-check-failed' ||
    'invalid-app-credential' ||
    'missing-recaptcha-token' ||
    'captcha-required' => localizations.authErrorSecurityCheck,
    'popup-blocked' => localizations.authErrorPopupBlocked,
    'operation-not-allowed' => localizations.authErrorOperationDisabled,
    'unauthorized-domain' ||
    'auth-domain-config-required' ||
    'operation-not-supported-in-this-environment' =>
      localizations.authErrorWebConfiguration,
    'popup-closed-by-user' ||
    'google-cancelled' => localizations.authErrorGoogleCancelled,
    'google-failed' => localizations.authErrorGoogleFailed,
    'google-redirect-started' => localizations.authErrorGoogleRedirecting,
    'login-failed' => localizations.authErrorSignInFailed,
    'signup-failed' => localizations.authErrorSignUpFailed,
    'reset-failed' => localizations.authErrorResetFailed,
    _ => localizations.authErrorGeneric,
  };
}

Future<bool> showCyberAuthError(
  BuildContext context,
  AppLocalizations l,
  Object error, {
  bool google = false,
  String? messageOverride,
}) {
  final code = authErrorCode(error);
  final (title, message) = switch (code) {
    'unauthorized-domain' ||
    'auth-domain-config-required' ||
    'operation-not-supported-in-this-environment' ||
    'operation-not-allowed' when google => (
      l.authGoogleUnavailableTitle,
      l.authErrorWebConfiguration,
    ),
    'popup-blocked' => (l.authPopupBlockedTitle, l.authErrorPopupBlocked),
    'popup-closed-by-user' ||
    'google-cancelled' => (l.authGoogleCancelledTitle, l.authGoogleClosedHelp),
    'account-exists-with-different-credential' => (
      l.authProviderConflictTitle,
      l.authProviderConflictHelp,
    ),
    'network-request-failed' => (l.authNetworkTitle, l.authErrorNetwork),
    'captcha-check-failed' ||
    'invalid-app-credential' ||
    'missing-recaptcha-token' ||
    'captcha-required' ||
    'too-many-requests' ||
    'user-disabled' => (l.authSecurityTitle, localizedAuthError(l, error)),
    _ => (l.authAttentionTitle, localizedAuthError(l, error)),
  };
  final material = MaterialLocalizations.of(context);
  return showCyberStatusDialog(
    context,
    title: title,
    message: messageOverride ?? message,
    primaryLabel: google ? l.authContinueEmail : material.okButtonLabel,
    secondaryLabel: google ? material.closeButtonLabel : null,
    tone: CyberDialogTone.error,
  );
}
