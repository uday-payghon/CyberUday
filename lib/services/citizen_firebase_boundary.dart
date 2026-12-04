import 'package:flutter/foundation.dart';

/// UI gating is not database authorization. Live rules require separate review.
/// Legacy cloud persistence has no approved citizen beta schema/workflow yet.
abstract final class CitizenFirebaseBoundary {
  static const cloudDisabled =
      kReleaseMode || bool.fromEnvironment('CYBER_UDAY_CITIZEN_CLOUD_DISABLED');
  static void requireLegacyDataAccess() {
    if (cloudDisabled) throw const CitizenFirebaseUnavailable();
  }
}

class CitizenFirebaseUnavailable implements Exception {
  const CitizenFirebaseUnavailable();
  @override
  String toString() => 'Citizen cloud data is unavailable in this beta.';
}
