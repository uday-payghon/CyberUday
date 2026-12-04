import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Characters, StringCharacters;

import 'local_profile_avatar.dart';

/// Shares a single authenticated identity and local avatar across the shell.
/// The UID is captured at creation and checked again around every mutation.
class CitizenAccount extends ChangeNotifier {
  CitizenAccount(this._currentUser, {LocalProfileAvatar? avatars})
    : _avatars = avatars ?? LocalProfileAvatar(),
      uid = _currentUser()?.uid;

  final User? Function() _currentUser;
  final LocalProfileAvatar _avatars;
  final String? uid;
  bool _disposed = false;
  Uint8List? _avatar;

  User? get user {
    final current = _currentUser();
    return !_disposed && current?.uid == uid ? current : null;
  }

  Uint8List? get avatar => user == null ? null : _avatar;
  bool get hasPassword =>
      user?.providerData.any((provider) => provider.providerId == 'password') ??
      false;

  void refreshSessionDetails() {
    if (user != null) notifyListeners();
  }

  static String normalizeName(String input) {
    final name = input.trim().replaceAll(RegExp(r'\s+'), ' ');
    final Characters characters = name.characters;
    if (characters.isEmpty ||
        characters.length > 48 ||
        name.length > 256 ||
        RegExp(
          r'[\x00-\x1F\x7F-\x9F\u202A-\u202E\u2066-\u2069]',
        ).hasMatch(input)) {
      throw const FormatException('display-name');
    }
    return name;
  }

  static bool strongNewPassword(String password) =>
      password.characters.length >= 12 &&
      password.length <= 128 &&
      password.trim().isNotEmpty;

  Future<void> loadAvatar() async {
    final owner = uid;
    if (owner == null) return;
    try {
      final avatar = await _avatars.read(owner);
      if (user == null) return;
      _avatar = avatar;
      notifyListeners();
    } catch (_) {
      // A blocked local store must not block account access.
    }
  }

  User _requireUser() =>
      user ?? (throw FirebaseAuthException(code: 'user-token-expired'));

  Future<void> rename(String input) async {
    final name = normalizeName(input);
    final account = _requireUser();
    await account.updateDisplayName(name);
    final current = _requireUser();
    // The SDK updates the local user; try a server refresh without claiming
    // failure if the successful mutation is followed by an offline refresh.
    try {
      await current.reload();
    } on FirebaseAuthException catch (error) {
      if (error.code != 'network-request-failed') rethrow;
    }
    _requireUser();
    notifyListeners();
  }

  Future<void> setAvatar(Uint8List? bytes) async {
    final account = _requireUser();
    await _avatars.save(account.uid, bytes);
    _requireUser();
    _avatar = bytes;
    notifyListeners();
  }

  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    final account = _requireUser();
    final email = account.email;
    if (!hasPassword || email == null) {
      throw FirebaseAuthException(code: 'operation-not-allowed');
    }
    if (!strongNewPassword(newPassword) || currentPassword == newPassword) {
      throw FirebaseAuthException(code: 'weak-password');
    }
    final credential = await account.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: email, password: currentPassword),
    );
    if (credential.user?.uid != account.uid) {
      throw FirebaseAuthException(code: 'user-mismatch');
    }
    await _requireUser().updatePassword(newPassword);
  }

  @override
  void dispose() {
    _disposed = true;
    _avatar = null;
    super.dispose();
  }
}
