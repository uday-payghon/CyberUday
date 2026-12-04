import '../../l10n/app_localizations.dart';
import '../../services/referrals/referral_repository.dart';

String localizedReferralFailure(AppLocalizations l, ReferralFailure failure) =>
    switch (failure) {
      ReferralFailure.notConfigured => l.referralDisabled,
      ReferralFailure.identityRequired ||
      ReferralFailure.unauthorized => l.referralUnauthorized,
      ReferralFailure.forbidden => l.referralForbidden,
      ReferralFailure.conflict => l.referralConflict,
      ReferralFailure.network => l.referralNetwork,
      ReferralFailure.timeout => l.referralTimeout,
      ReferralFailure.invalidResponse => l.referralInvalidResponse,
      ReferralFailure.invalidRequest ||
      ReferralFailure.unavailable => l.cpActionRejected,
    };
