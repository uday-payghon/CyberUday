import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../services/citizen_phone_auth.dart';
import 'cyber_status_dialog.dart';

Future<bool> showCitizenPhoneDialog(
  BuildContext context,
  AppLocalizations l,
  CitizenPhoneVerification verification, {
  String? ownerUid,
  bool replacing = false,
}) async {
  final result = await showCyberFormDialog<bool>(
    context,
    (_) => _CitizenPhoneDialog(
      l: l,
      verification: verification,
      ownerUid: ownerUid,
      replacing: replacing,
    ),
  );
  return result == true;
}

class _CitizenPhoneDialog extends StatefulWidget {
  const _CitizenPhoneDialog({
    required this.l,
    required this.verification,
    required this.ownerUid,
    required this.replacing,
  });

  final AppLocalizations l;
  final CitizenPhoneVerification verification;
  final String? ownerUid;
  final bool replacing;

  @override
  State<_CitizenPhoneDialog> createState() => _CitizenPhoneDialogState();
}

class _CitizenPhoneDialogState extends State<_CitizenPhoneDialog> {
  final _number = TextEditingController();
  final _code = TextEditingController();
  final _numberFocus = FocusNode();
  final _codeFocus = FocusNode();
  CitizenPhoneCountry _country = CitizenPhoneCountry.india;
  CitizenPhoneChallenge? _challenge;
  Timer? _ticker;
  String? _sentTo;
  String? _numberError;
  String? _codeError;
  bool _consent = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _tickCooldown();
  }

  void _tickCooldown() {
    _ticker?.cancel();
    if (widget.verification.retryInSeconds == 0) return;
    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (widget.verification.retryInSeconds == 0) timer.cancel();
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _number.dispose();
    _code.dispose();
    _numberFocus.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy || !_consent || widget.verification.retryInSeconds != 0) return;
    final number = _sentTo ?? _country.formatNumber(_number.text);
    if (number == null) {
      setState(() => _numberError = widget.l.phoneInvalidNumber);
      _numberFocus.requestFocus();
      return;
    }
    setState(() {
      _busy = true;
      _numberError = null;
      _codeError = null;
    });
    CitizenPhoneChallenge? received;
    try {
      received = await widget.verification.request(
        number,
        ownerUid: widget.ownerUid,
        resendToken: _challenge?.resendToken,
      );
      if (!mounted) return;
      _code.clear();
      setState(() {
        _sentTo = number;
        _challenge = received;
      });
      _tickCooldown();
    } catch (error) {
      if (mounted) {
        setState(() => _busy = false);
        await _showError(error);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted || received == null) return;
    final active = received;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && identical(_challenge, active)) _codeFocus.requestFocus();
    });
    final automatic = active.automatic;
    if (automatic != null) {
      unawaited(
        automatic.then((complete) async {
          if (mounted && identical(_challenge, active) && complete != null) {
            await _verify(automatic: complete);
          }
        }),
      );
    }
  }

  Future<void> _verify({CompleteCitizenPhone? automatic}) async {
    if (_busy || _challenge == null) return;
    final callback = _challenge?.confirm;
    if (automatic == null) {
      if (callback == null) return;
      if (_code.text.length != 6) {
        setState(() => _codeError = widget.l.phoneCodeRequired);
        _codeFocus.requestFocus();
        return;
      }
    }
    setState(() {
      _busy = true;
      _codeError = null;
    });
    try {
      if (automatic != null) {
        await automatic();
      } else {
        await callback!(_code.text);
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      _code.clear();
      setState(() => _busy = false);
      await _showError(error);
      if (mounted) _codeFocus.requestFocus();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showError(Object error) {
    final l = widget.l;
    final code = error is FirebaseAuthException ? error.code : '';
    final message = switch (code) {
      'invalid-phone-number' || 'missing-phone-number' => l.phoneInvalidNumber,
      'invalid-verification-code' ||
      'missing-verification-code' => l.phoneInvalidCode,
      'session-expired' ||
      'invalid-verification-id' ||
      'code-expired' => l.phoneExpired,
      'too-many-requests' ||
      'quota-exceeded' ||
      'phone-cooldown' => l.phoneRateLimit,
      'billing-not-enabled' ||
      'operation-not-allowed' ||
      'unauthorized-domain' ||
      'app-not-authorized' => l.phoneUnavailable,
      'captcha-check-failed' ||
      'missing-recaptcha-token' ||
      'invalid-recaptcha-token' ||
      'recaptcha-not-enabled' ||
      'invalid-app-credential' ||
      'missing-app-credential' => l.phoneAppCheck,
      'network-request-failed' => l.authErrorNetwork,
      'credential-already-in-use' ||
      'account-exists-with-different-credential' ||
      'phone-number-already-exists' => l.phoneConflict,
      'requires-recent-login' ||
      'user-mismatch' ||
      'user-token-expired' => l.phoneRecentLogin,
      'phone-number-unchanged' ||
      'provider-already-linked' => l.phoneAlreadyLinked,
      _ => l.phoneGenericError,
    };
    return showCyberStatusDialog(
      context,
      title: l.phoneErrorTitle,
      message: message,
      primaryLabel: MaterialLocalizations.of(context).okButtonLabel,
      tone: CyberDialogTone.error,
    );
  }

  void _changeNumber() {
    setState(() {
      _sentTo = null;
      _challenge = null;
      _consent = false;
      _code.clear();
      _codeError = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _sentTo == null) _numberFocus.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    final material = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final waiting = widget.verification.retryInSeconds;
    final sentTo = _sentTo;
    final motion =
        !MediaQuery.disableAnimationsOf(context) &&
        !MediaQuery.accessibleNavigationOf(context);
    final title = sentTo != null
        ? l.phoneEnterCode
        : widget.ownerUid == null
        ? l.phoneContinue
        : widget.replacing
        ? l.phoneChange
        : l.phoneAdd;
    return PopScope(
      canPop: !_busy,
      child: AlertDialog(
        constraints: const BoxConstraints(maxWidth: 460),
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        scrollable: true,
        icon: CircleAvatar(
          backgroundColor: theme.colorScheme.secondaryContainer,
          foregroundColor: theme.colorScheme.onSecondaryContainer,
          radius: 26,
          child: AnimatedSwitcher(
            duration: motion
                ? const Duration(milliseconds: 180)
                : Duration.zero,
            child: Icon(
              sentTo == null
                  ? Icons.phone_iphone
                  : Icons.verified_user_outlined,
              key: ValueKey(sentTo != null),
            ),
          ),
        ),
        title: Text(title, textAlign: TextAlign.center),
        content: sentTo == null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.phonePrivacy),
                  const SizedBox(height: 8),
                  Text(l.phoneLocal),
                  const SizedBox(height: 16),
                  InputDecorator(
                    decoration: InputDecoration(labelText: l.phoneCountry),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<CitizenPhoneCountry>(
                        isExpanded: true,
                        isDense: true,
                        value: _country,
                        items: [
                          for (final a in CitizenPhoneCountry.values)
                            DropdownMenuItem(
                              value: a,
                              child: Text('${a.region}  ${a.dialCode}'),
                            ),
                        ],
                        onChanged: _busy
                            ? null
                            : (value) => setState(() {
                                _country = value ?? _country;
                                _numberError = null;
                              }),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _number,
                    focusNode: _numberFocus,
                    autofocus: true,
                    enabled: !_busy,
                    keyboardType: TextInputType.phone,
                    autofillHints: const [AutofillHints.telephoneNumber],
                    maxLength: 30,
                    decoration: InputDecoration(
                      labelText: l.phoneNumber,
                      errorText: _numberError,
                      counterText: '',
                    ),
                    onChanged: (_) {
                      if (_numberError != null) {
                        setState(() => _numberError = null);
                      }
                    },
                  ),
                  CheckboxListTile(
                    value: _consent,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(l.phoneConsent),
                    onChanged: _busy
                        ? null
                        : (value) => setState(() => _consent = value ?? false),
                  ),
                  if (waiting > 0) Text(l.phoneRetryIn(waiting)),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('${l.phoneCodeSent} ${maskCitizenPhone(sentTo)}'),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _code,
                    focusNode: _codeFocus,
                    enabled: !_busy && _challenge!.confirm != null,
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    autocorrect: false,
                    enableSuggestions: false,
                    textInputAction: TextInputAction.done,
                    textAlign: TextAlign.center,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    decoration: InputDecoration(
                      labelText: l.phoneCodeLabel,
                      errorText: _codeError,
                    ),
                    onChanged: (_) {
                      if (_codeError != null) setState(() => _codeError = null);
                    },
                    onSubmitted: (_) => _verify(),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 8,
                    children: [
                      TextButton(
                        onPressed: _busy ? null : _changeNumber,
                        child: Text(l.phoneChange),
                      ),
                      TextButton(
                        onPressed: _busy || waiting != 0 ? null : _send,
                        child: Text(
                          waiting == 0
                              ? l.phoneResend
                              : l.phoneRetryIn(waiting),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.of(context).pop(false),
            child: Text(material.cancelButtonLabel),
          ),
          FilledButton(
            onPressed: _busy
                ? null
                : sentTo == null
                ? (_consent && waiting == 0 ? _send : null)
                : (_challenge!.confirm != null ? _verify : null),
            child: _busy
                ? Semantics(
                    label: l.phoneWorking,
                    child: const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : Text(sentTo == null ? l.phoneSend : l.phoneVerify),
          ),
        ],
      ),
    );
  }
}
