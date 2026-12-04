import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum RewardChallenge {
  twoFactor('2fa', 30),
  phishing('phishing', 25),
  passwords('passwords', 20);

  const RewardChallenge(this.storageId, this.coins);
  final String storageId;
  final int coins;
}

/// Device-only learning receipts. These are not a cash balance or proof of
/// external actions. Signed-in users never share the same storage namespace.
class CitizenRewardWallet {
  CitizenRewardWallet(String? ownerUid)
    : _scope = ownerUid == null
          ? null
          : sha256.convert(utf8.encode(ownerUid)).toString();

  final String? _scope;
  final _practice = <RewardChallenge>{};

  bool get persistent => _scope != null;

  String _key(RewardChallenge challenge) =>
      'cyber_uday.rewards.v1.$_scope.${challenge.storageId}';

  Future<Set<RewardChallenge>> completed() async {
    if (!persistent) return Set.of(_practice);
    final preferences = await SharedPreferences.getInstance();
    await preferences.reload();
    return {
      for (final challenge in RewardChallenge.values)
        if (preferences.get(_key(challenge)) == true) challenge,
    };
  }

  Future<void> complete(RewardChallenge challenge) async {
    if (!persistent) {
      _practice.add(challenge);
      return;
    }
    // A separate immutable marker for each challenge prevents repeat awards.
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.setBool(_key(challenge), true)) {
      throw StateError('Local learning receipt was not saved.');
    }
  }
}
