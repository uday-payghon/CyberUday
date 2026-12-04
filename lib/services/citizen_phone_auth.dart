import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

enum CitizenPhoneCountry {
  india('IN', '+91', r'[6-9]\d{9}'),
  northAmerica('US / CA', '+1', r'[2-9]\d{9}'),
  unitedKingdom('GB', '+44', r'7\d{9}'),
  unitedArabEmirates('AE', '+971', r'5\d{8}'),
  australia('AU', '+61', r'4\d{8}');

  const CitizenPhoneCountry(this.region, this.dialCode, this.pattern);
  final String region;
  final String dialCode;
  final String pattern;

  String? formatNumber(String input) {
    var digits = input.trim().replaceAll(RegExp(r'[\s().-]'), '');
    if (digits.startsWith(dialCode)) {
      digits = digits.substring(dialCode.length);
    } else if (this != india &&
        this != northAmerica &&
        digits.startsWith('0')) {
      digits = digits.substring(1);
    }
    return RegExp('^$pattern\$').hasMatch(digits) ? '$dialCode$digits' : null;
  }
}

String maskCitizenPhone(String number) =>
    number.length > 4 ? '•••• ${number.substring(number.length - 4)}' : '••••';

typedef CompleteCitizenPhone = Future<void> Function();

class CitizenPhoneChallenge {
  const CitizenPhoneChallenge({this.confirm, this.automatic, this.resendToken});

  final Future<void> Function(String)? confirm;
  final Future<CompleteCitizenPhone?>? automatic;
  final int? resendToken;
}

abstract interface class CitizenPhoneVerification {
  int get retryInSeconds;

  Future<CitizenPhoneChallenge> request(
    String number, {
    String? ownerUid,
    int? resendToken,
  });
}

/// Main never installs this adapter. Only the isolated debug entry point
/// supplies its emulator-connected FirebaseAuth instance.
class FirebaseCitizenPhoneAuth implements CitizenPhoneVerification {
  FirebaseCitizenPhoneAuth._(this._auth);

  static const localEnabled =
      kDebugMode && bool.fromEnvironment('CYBER_UDAY_PHONE_EMULATOR');

  static FirebaseCitizenPhoneAuth? forLocalEmulator(FirebaseAuth auth) {
    if (!localEnabled ||
        !auth.app.options.projectId.startsWith('demo-') ||
        (kIsWeb && Uri.base.host != 'localhost')) {
      return null;
    }
    if (!kIsWeb &&
        defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return null;
    }
    return FirebaseCitizenPhoneAuth._(auth);
  }

  final FirebaseAuth _auth;
  final Stopwatch _clock = Stopwatch()..start();
  int _retryAt = 0;
  bool _requesting = false;

  @override
  int get retryInSeconds {
    final left = _retryAt - _clock.elapsedMilliseconds;
    return left > 0 ? (left + 999) ~/ 1000 : 0;
  }

  User? _checkOwner(String? uid) {
    final current = _auth.currentUser;
    if (current?.uid != uid) {
      throw FirebaseAuthException(code: 'user-mismatch');
    }
    return current;
  }

  @override
  Future<CitizenPhoneChallenge> request(
    String number, {
    String? ownerUid,
    int? resendToken,
  }) async {
    if (!RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(number)) {
      throw FirebaseAuthException(code: 'invalid-phone-number');
    }
    if (_requesting || retryInSeconds > 0) {
      throw FirebaseAuthException(code: 'phone-cooldown');
    }
    _requesting = true;
    try {
      final current = _checkOwner(ownerUid);
      if (current != null) {
        final since = (await current.getIdTokenResult()).authTime;
        if (since == null ||
            DateTime.now().difference(since) > const Duration(minutes: 5)) {
          throw FirebaseAuthException(code: 'requires-recent-login');
        }
      }
      _checkOwner(ownerUid);
      final replacing = current?.phoneNumber != null;
      if (current?.phoneNumber == number) {
        throw FirebaseAuthException(code: 'phone-number-unchanged');
      }
      final result = kIsWeb
          ? await _requestWeb(number, ownerUid, current, replacing)
          : await _requestNative(number, ownerUid, replacing, resendToken);
      _retryAt = _clock.elapsedMilliseconds + 60000;
      _checkOwner(ownerUid);
      return result;
    } finally {
      _requesting = false;
    }
  }

  Future<CitizenPhoneChallenge> _requestWeb(
    String number,
    String? uid,
    User? owner,
    bool replacing,
  ) async {
    // The SDK owns reCAPTCHA. Requesting a challenge does not sign in.
    final result = owner != null && !replacing
        ? await owner.linkWithPhoneNumber(number)
        : await _auth.signInWithPhoneNumber(number);
    return CitizenPhoneChallenge(
      confirm: (code) async {
        _checkOwner(uid);
        if (replacing) {
          await _applyCredential(
            uid,
            replacing,
            PhoneAuthProvider.credential(
              verificationId: result.verificationId,
              smsCode: code,
            ),
          );
          return;
        }
        final verified = await result.confirm(code);
        if (verified.user == null ||
            (uid != null && verified.user?.uid != uid)) {
          throw FirebaseAuthException(code: 'user-mismatch');
        }
        if (uid != null) await _checkOwner(uid)!.reload();
      },
    );
  }

  Future<void> _applyCredential(
    String? uid,
    bool replacing,
    PhoneAuthCredential credential,
  ) async {
    final owner = _checkOwner(uid);
    if (owner == null) {
      await _auth.signInWithCredential(credential);
    } else {
      if (replacing) {
        await owner.updatePhoneNumber(credential);
      } else {
        final linked = await owner.linkWithCredential(credential);
        if (linked.user?.uid != uid) {
          throw FirebaseAuthException(code: 'user-mismatch');
        }
      }
      await _checkOwner(uid)!.reload();
    }
  }

  Future<CitizenPhoneChallenge> _requestNative(
    String number,
    String? uid,
    bool replacing,
    int? resendToken,
  ) {
    final challenge = Completer<CitizenPhoneChallenge>();
    final automatic = Completer<CompleteCitizenPhone?>();
    void sent(String id, int? token) {
      if (challenge.isCompleted) return;
      challenge.complete(
        CitizenPhoneChallenge(
          resendToken: token,
          automatic: automatic.future,
          confirm: (code) => _applyCredential(
            uid,
            replacing,
            PhoneAuthProvider.credential(verificationId: id, smsCode: code),
          ),
        ),
      );
    }

    void failed(Object error, [StackTrace? stack]) {
      if (!automatic.isCompleted) automatic.complete(null);
      if (!challenge.isCompleted) challenge.completeError(error, stack);
    }

    unawaited(
      _auth
          .verifyPhoneNumber(
            phoneNumber: number,
            forceResendingToken: resendToken,
            verificationCompleted: (credential) {
              if (!automatic.isCompleted) {
                automatic.complete(
                  () => _applyCredential(uid, replacing, credential),
                );
              }
              if (!challenge.isCompleted) {
                challenge.complete(
                  CitizenPhoneChallenge(automatic: automatic.future),
                );
              }
            },
            verificationFailed: failed,
            codeSent: sent,
            codeAutoRetrievalTimeout: (id) {
              if (!automatic.isCompleted) automatic.complete(null);
              sent(id, null);
            },
          )
          .catchError(failed),
    );
    return challenge.future;
  }
}
