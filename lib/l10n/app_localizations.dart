import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_mr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('mr'),
  ];

  /// No description provided for @fileReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'APK & file review'**
  String get fileReviewTitle;

  /// No description provided for @fileReviewScope.
  ///
  /// In en, this message translates to:
  /// **'Only files you choose in Android are reviewed. Nothing is installed, executed, or uploaded by Cyber Uday.'**
  String get fileReviewScope;

  /// No description provided for @fileReviewLimits.
  ///
  /// In en, this message translates to:
  /// **'Up to 25 MiB per file and 20 files or 100 MiB per review. Folder depth and archive contents are limited.'**
  String get fileReviewLimits;

  /// No description provided for @fileReviewConsent.
  ///
  /// In en, this message translates to:
  /// **'Allow local review of the files I choose.'**
  String get fileReviewConsent;

  /// No description provided for @fileReviewChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get fileReviewChooseFile;

  /// No description provided for @fileReviewChooseFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose folder'**
  String get fileReviewChooseFolder;

  /// No description provided for @fileReviewOpening.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Android’s file picker'**
  String get fileReviewOpening;

  /// No description provided for @fileReviewProgress.
  ///
  /// In en, this message translates to:
  /// **'Files reviewed'**
  String get fileReviewProgress;

  /// No description provided for @fileReviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'No files were inspected in this selection.'**
  String get fileReviewEmpty;

  /// No description provided for @fileReviewProcessed.
  ///
  /// In en, this message translates to:
  /// **'Items processed'**
  String get fileReviewProcessed;

  /// No description provided for @fileReviewSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped or unreadable'**
  String get fileReviewSkipped;

  /// No description provided for @fileReviewPartialScope.
  ///
  /// In en, this message translates to:
  /// **'Some files or folders could not be included. These results cover only the items shown.'**
  String get fileReviewPartialScope;

  /// No description provided for @fileReviewFailure.
  ///
  /// In en, this message translates to:
  /// **'Cyber Uday could not finish reviewing this selection.'**
  String get fileReviewFailure;

  /// No description provided for @fileReviewCancelled.
  ///
  /// In en, this message translates to:
  /// **'Review cancelled. No partial results kept.'**
  String get fileReviewCancelled;

  /// No description provided for @fileReviewInspected.
  ///
  /// In en, this message translates to:
  /// **'Static inspection completed'**
  String get fileReviewInspected;

  /// No description provided for @fileReviewFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint only'**
  String get fileReviewFingerprint;

  /// No description provided for @fileReviewPartial.
  ///
  /// In en, this message translates to:
  /// **'Inspection incomplete'**
  String get fileReviewPartial;

  /// No description provided for @fileReviewLimited.
  ///
  /// In en, this message translates to:
  /// **'Skipped: size or review limit'**
  String get fileReviewLimited;

  /// No description provided for @fileReviewUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not read this file'**
  String get fileReviewUnavailable;

  /// No description provided for @fileReviewFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get fileReviewFile;

  /// No description provided for @fileReviewArchive.
  ///
  /// In en, this message translates to:
  /// **'ZIP archive'**
  String get fileReviewArchive;

  /// No description provided for @fileReviewApk.
  ///
  /// In en, this message translates to:
  /// **'Android package (APK)'**
  String get fileReviewApk;

  /// No description provided for @fileReviewBytes.
  ///
  /// In en, this message translates to:
  /// **'Size in bytes'**
  String get fileReviewBytes;

  /// No description provided for @fileReviewSignature.
  ///
  /// In en, this message translates to:
  /// **'APK signature'**
  String get fileReviewSignature;

  /// No description provided for @fileReviewVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get fileReviewVerified;

  /// No description provided for @fileReviewNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Verification failed'**
  String get fileReviewNotVerified;

  /// No description provided for @fileReviewVerifyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Verification unavailable'**
  String get fileReviewVerifyUnavailable;

  /// No description provided for @fileReviewSignatureScope.
  ///
  /// In en, this message translates to:
  /// **'Verification checks integrity for the Android version shown. It does not establish publisher trust or file safety.'**
  String get fileReviewSignatureScope;

  /// No description provided for @fileReviewSignatureFailed.
  ///
  /// In en, this message translates to:
  /// **'A valid signature could not be established. The signature may be missing, invalid, or unsupported for this Android version.'**
  String get fileReviewSignatureFailed;

  /// No description provided for @fileReviewPackage.
  ///
  /// In en, this message translates to:
  /// **'Package name'**
  String get fileReviewPackage;

  /// No description provided for @fileReviewMinSdk.
  ///
  /// In en, this message translates to:
  /// **'Minimum Android SDK'**
  String get fileReviewMinSdk;

  /// No description provided for @fileReviewTargetSdk.
  ///
  /// In en, this message translates to:
  /// **'Target Android SDK'**
  String get fileReviewTargetSdk;

  /// No description provided for @fileReviewRequested.
  ///
  /// In en, this message translates to:
  /// **'Declared permissions, not runtime grants'**
  String get fileReviewRequested;

  /// No description provided for @fileReviewArchiveEntries.
  ///
  /// In en, this message translates to:
  /// **'ZIP entries'**
  String get fileReviewArchiveEntries;

  /// No description provided for @fileReviewExpandedBytes.
  ///
  /// In en, this message translates to:
  /// **'Declared expanded bytes'**
  String get fileReviewExpandedBytes;

  /// No description provided for @fileReviewPreview.
  ///
  /// In en, this message translates to:
  /// **'Entry names (first 20)'**
  String get fileReviewPreview;

  /// No description provided for @fileReviewObservations.
  ///
  /// In en, this message translates to:
  /// **'Review observations'**
  String get fileReviewObservations;

  /// No description provided for @fileReviewMismatch.
  ///
  /// In en, this message translates to:
  /// **'The expected format did not match the file. Check that it is the file you intended to review.'**
  String get fileReviewMismatch;

  /// No description provided for @fileReviewIncompleteArchive.
  ///
  /// In en, this message translates to:
  /// **'The package could not be fully inspected within the limits. This is not a safety result.'**
  String get fileReviewIncompleteArchive;

  /// No description provided for @fileReviewNested.
  ///
  /// In en, this message translates to:
  /// **'Nested packages were listed, not opened. Their contents were not reviewed.'**
  String get fileReviewNested;

  /// No description provided for @fileReviewExecutables.
  ///
  /// In en, this message translates to:
  /// **'Some names have executable extensions. The files were not opened or run.'**
  String get fileReviewExecutables;

  /// No description provided for @fileReviewRatio.
  ///
  /// In en, this message translates to:
  /// **'The declared compression ratio exceeded a review limit. Nothing was expanded.'**
  String get fileReviewRatio;

  /// No description provided for @fileReviewDebuggable.
  ///
  /// In en, this message translates to:
  /// **'The APK declares debugging enabled. This is common in test builds and is not proof of malware.'**
  String get fileReviewDebuggable;

  /// No description provided for @fileReviewPermissionLimit.
  ///
  /// In en, this message translates to:
  /// **'Only a bounded preview of the permission list is shown.'**
  String get fileReviewPermissionLimit;

  /// No description provided for @fileReviewUnsupportedArchive.
  ///
  /// In en, this message translates to:
  /// **'This archive format was not inspected. Only its fingerprint is available.'**
  String get fileReviewUnsupportedArchive;

  /// No description provided for @fileReviewNotVerdict.
  ///
  /// In en, this message translates to:
  /// **'Static observations and a fingerprint are not a malware verdict or a guarantee of safety.'**
  String get fileReviewNotVerdict;

  /// No description provided for @securityReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Security Findings'**
  String get securityReviewTitle;

  /// No description provided for @securityReviewHero.
  ///
  /// In en, this message translates to:
  /// **'See which app permissions may be worth checking.'**
  String get securityReviewHero;

  /// No description provided for @securityReviewScope.
  ///
  /// In en, this message translates to:
  /// **'Review priorities are based on visible Android evidence. They are not malware verdicts or guarantees of safety.'**
  String get securityReviewScope;

  /// No description provided for @securityReviewAssessed.
  ///
  /// In en, this message translates to:
  /// **'Apps assessed'**
  String get securityReviewAssessed;

  /// No description provided for @securityReviewTime.
  ///
  /// In en, this message translates to:
  /// **'Assessment time'**
  String get securityReviewTime;

  /// No description provided for @securityReviewPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority review'**
  String get securityReviewPriority;

  /// No description provided for @securityReviewReview.
  ///
  /// In en, this message translates to:
  /// **'Review recommended'**
  String get securityReviewReview;

  /// No description provided for @securityReviewNone.
  ///
  /// In en, this message translates to:
  /// **'No flagged indicators'**
  String get securityReviewNone;

  /// No description provided for @securityReviewInsufficient.
  ///
  /// In en, this message translates to:
  /// **'Insufficient information'**
  String get securityReviewInsufficient;

  /// No description provided for @securityReviewFilter.
  ///
  /// In en, this message translates to:
  /// **'Review priority'**
  String get securityReviewFilter;

  /// No description provided for @securityReviewAll.
  ///
  /// In en, this message translates to:
  /// **'All priorities'**
  String get securityReviewAll;

  /// No description provided for @securityReviewStale.
  ///
  /// In en, this message translates to:
  /// **'Showing earlier findings. The latest review did not finish with complete results.'**
  String get securityReviewStale;

  /// No description provided for @securityReviewObserved.
  ///
  /// In en, this message translates to:
  /// **'Observed evidence'**
  String get securityReviewObserved;

  /// No description provided for @securityReviewWhy.
  ///
  /// In en, this message translates to:
  /// **'Why review this'**
  String get securityReviewWhy;

  /// No description provided for @securityReviewLegitimate.
  ///
  /// In en, this message translates to:
  /// **'Possible legitimate use'**
  String get securityReviewLegitimate;

  /// No description provided for @securityReviewAction.
  ///
  /// In en, this message translates to:
  /// **'What you can do'**
  String get securityReviewAction;

  /// No description provided for @securityReviewLimitations.
  ///
  /// In en, this message translates to:
  /// **'Information not available'**
  String get securityReviewLimitations;

  /// No description provided for @securityReviewPartial.
  ///
  /// In en, this message translates to:
  /// **'Some visible apps were not included in this review.'**
  String get securityReviewPartial;

  /// No description provided for @securityReviewUnknownSdk.
  ///
  /// In en, this message translates to:
  /// **'The Android version was not reported.'**
  String get securityReviewUnknownSdk;

  /// No description provided for @securityReviewIncompletePermissions.
  ///
  /// In en, this message translates to:
  /// **'The available permission list is incomplete.'**
  String get securityReviewIncompletePermissions;

  /// No description provided for @securityReviewUnknownGrant.
  ///
  /// In en, this message translates to:
  /// **'Android did not report some permission states.'**
  String get securityReviewUnknownGrant;

  /// No description provided for @securityReviewUnknownInstaller.
  ///
  /// In en, this message translates to:
  /// **'Android did not report an installer of record.'**
  String get securityReviewUnknownInstaller;

  /// No description provided for @securityReviewUnknownVersion.
  ///
  /// In en, this message translates to:
  /// **'Android did not report an app version.'**
  String get securityReviewUnknownVersion;

  /// No description provided for @securityReviewNoComparison.
  ///
  /// In en, this message translates to:
  /// **'No earlier complete review is available for comparison.'**
  String get securityReviewNoComparison;

  /// No description provided for @securityReviewNotMeasured.
  ///
  /// In en, this message translates to:
  /// **'Actual use, app intent, vulnerabilities and reputation were not checked.'**
  String get securityReviewNotMeasured;

  /// No description provided for @securityReviewRules.
  ///
  /// In en, this message translates to:
  /// **'Rule version'**
  String get securityReviewRules;

  /// No description provided for @securityReviewFindingCount.
  ///
  /// In en, this message translates to:
  /// **'Evidence entries'**
  String get securityReviewFindingCount;

  /// No description provided for @securityReviewBroad.
  ///
  /// In en, this message translates to:
  /// **'Several sensitive permissions granted'**
  String get securityReviewBroad;

  /// No description provided for @securityReviewBroadWhy.
  ///
  /// In en, this message translates to:
  /// **'Android reported grants across several sensitive capabilities. Review them together.'**
  String get securityReviewBroadWhy;

  /// No description provided for @securityReviewBroadUse.
  ///
  /// In en, this message translates to:
  /// **'Apps with multiple features may need several permissions, such as photos, maps or calls.'**
  String get securityReviewBroadUse;

  /// No description provided for @securityReviewCommunications.
  ///
  /// In en, this message translates to:
  /// **'Message or call-history access granted'**
  String get securityReviewCommunications;

  /// No description provided for @securityReviewCommunicationsWhy.
  ///
  /// In en, this message translates to:
  /// **'These grants may allow access to sensitive messages or call records.'**
  String get securityReviewCommunicationsWhy;

  /// No description provided for @securityReviewCommunicationsUse.
  ///
  /// In en, this message translates to:
  /// **'A messaging or phone app may need access to provide its core features.'**
  String get securityReviewCommunicationsUse;

  /// No description provided for @securityReviewBackground.
  ///
  /// In en, this message translates to:
  /// **'Background location granted'**
  String get securityReviewBackground;

  /// No description provided for @securityReviewBackgroundWhy.
  ///
  /// In en, this message translates to:
  /// **'This grant may let the app access location when it is not in use.'**
  String get securityReviewBackgroundWhy;

  /// No description provided for @securityReviewBackgroundUse.
  ///
  /// In en, this message translates to:
  /// **'Features like location reminders or trip tracking may rely on this grant.'**
  String get securityReviewBackgroundUse;

  /// No description provided for @securityReviewNew.
  ///
  /// In en, this message translates to:
  /// **'Sensitive access newly reported as granted'**
  String get securityReviewNew;

  /// No description provided for @securityReviewNewWhy.
  ///
  /// In en, this message translates to:
  /// **'Android reported a grant in this review that was not granted or requested in the earlier complete review.'**
  String get securityReviewNewWhy;

  /// No description provided for @securityReviewNewUse.
  ///
  /// In en, this message translates to:
  /// **'You may have allowed access while using a feature. This review cannot tell who changed it or why.'**
  String get securityReviewNewUse;

  /// No description provided for @securityReviewInstaller.
  ///
  /// In en, this message translates to:
  /// **'Installer reported by Android'**
  String get securityReviewInstaller;

  /// No description provided for @securityReviewInstallerWhy.
  ///
  /// In en, this message translates to:
  /// **'The installer is context only. It does not verify the app or the source of its APK.'**
  String get securityReviewInstallerWhy;

  /// No description provided for @securityReviewInstallerUse.
  ///
  /// In en, this message translates to:
  /// **'An app store or device-management service may be recorded as the installer.'**
  String get securityReviewInstallerUse;

  /// No description provided for @securityReviewVersion.
  ///
  /// In en, this message translates to:
  /// **'App version changed between reviews'**
  String get securityReviewVersion;

  /// No description provided for @securityReviewVersionWhy.
  ///
  /// In en, this message translates to:
  /// **'A version change is not evidence of a vulnerability or malicious behavior.'**
  String get securityReviewVersionWhy;

  /// No description provided for @securityReviewVersionUse.
  ///
  /// In en, this message translates to:
  /// **'Routine updates, reinstalls or rollbacks can change the reported version.'**
  String get securityReviewVersionUse;

  /// No description provided for @securityReviewGap.
  ///
  /// In en, this message translates to:
  /// **'Permission evidence is incomplete'**
  String get securityReviewGap;

  /// No description provided for @securityReviewGapWhy.
  ///
  /// In en, this message translates to:
  /// **'Missing information does not mean a permission was granted or denied.'**
  String get securityReviewGapWhy;

  /// No description provided for @securityReviewGapUse.
  ///
  /// In en, this message translates to:
  /// **'Android may limit the metadata it shares with other apps.'**
  String get securityReviewGapUse;

  /// No description provided for @securityReviewReviewAction.
  ///
  /// In en, this message translates to:
  /// **'Open Android Settings and review whether the app needs these permissions for features you use.'**
  String get securityReviewReviewAction;

  /// No description provided for @securityReviewInstallerAction.
  ///
  /// In en, this message translates to:
  /// **'If you don’t recognize the app, check where you installed it before taking action.'**
  String get securityReviewInstallerAction;

  /// No description provided for @securityReviewVersionAction.
  ///
  /// In en, this message translates to:
  /// **'Check the app’s update notes if you want to understand what changed.'**
  String get securityReviewVersionAction;

  /// No description provided for @securityReviewGapAction.
  ///
  /// In en, this message translates to:
  /// **'Check app permissions directly in Android Settings, then run a new review.'**
  String get securityReviewGapAction;

  /// No description provided for @permissionCenterTitle.
  ///
  /// In en, this message translates to:
  /// **'Permission Intelligence Center'**
  String get permissionCenterTitle;

  /// No description provided for @permissionHero.
  ///
  /// In en, this message translates to:
  /// **'Check which apps have access and what changed between reviews.'**
  String get permissionHero;

  /// No description provided for @permissionByApp.
  ///
  /// In en, this message translates to:
  /// **'By app'**
  String get permissionByApp;

  /// No description provided for @permissionByCategory.
  ///
  /// In en, this message translates to:
  /// **'By permission'**
  String get permissionByCategory;

  /// No description provided for @permissionChanges.
  ///
  /// In en, this message translates to:
  /// **'Changes'**
  String get permissionChanges;

  /// No description provided for @permissionGrantedCount.
  ///
  /// In en, this message translates to:
  /// **'Granted app categories'**
  String get permissionGrantedCount;

  /// No description provided for @permissionAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available categories'**
  String get permissionAvailable;

  /// No description provided for @permissionUnknownCount.
  ///
  /// In en, this message translates to:
  /// **'Unknown permission states'**
  String get permissionUnknownCount;

  /// No description provided for @permissionLast.
  ///
  /// In en, this message translates to:
  /// **'Last review'**
  String get permissionLast;

  /// No description provided for @permissionPartial.
  ///
  /// In en, this message translates to:
  /// **'Partial results. The last complete review is kept for comparison.'**
  String get permissionPartial;

  /// No description provided for @permissionPreserved.
  ///
  /// In en, this message translates to:
  /// **'Review not completed. Previous results are still available.'**
  String get permissionPreserved;

  /// No description provided for @permissionAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get permissionAllCategories;

  /// No description provided for @permissionAllStatuses.
  ///
  /// In en, this message translates to:
  /// **'All statuses'**
  String get permissionAllStatuses;

  /// No description provided for @permissionAllTypes.
  ///
  /// In en, this message translates to:
  /// **'All app types'**
  String get permissionAllTypes;

  /// No description provided for @permissionCategory.
  ///
  /// In en, this message translates to:
  /// **'Permission category'**
  String get permissionCategory;

  /// No description provided for @permissionSort.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get permissionSort;

  /// No description provided for @permissionName.
  ///
  /// In en, this message translates to:
  /// **'App name'**
  String get permissionName;

  /// No description provided for @permissionSortGrants.
  ///
  /// In en, this message translates to:
  /// **'Most granted categories'**
  String get permissionSortGrants;

  /// No description provided for @permissionSortNote.
  ///
  /// In en, this message translates to:
  /// **'Each app counts once per category. More grants do not mean greater malware risk.'**
  String get permissionSortNote;

  /// No description provided for @permissionRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get permissionRequested;

  /// No description provided for @permissionNotRequested.
  ///
  /// In en, this message translates to:
  /// **'Not requested'**
  String get permissionNotRequested;

  /// No description provided for @permissionUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Not supported on this Android version'**
  String get permissionUnsupported;

  /// No description provided for @permissionTwoReviews.
  ///
  /// In en, this message translates to:
  /// **'Complete two reviews to compare results.'**
  String get permissionTwoReviews;

  /// No description provided for @permissionNoChanges.
  ///
  /// In en, this message translates to:
  /// **'No observable changes between the last two complete reviews.'**
  String get permissionNoChanges;

  /// No description provided for @permissionChangesNote.
  ///
  /// In en, this message translates to:
  /// **'Only complete reviews are compared. An app no longer visible here may still be installed.'**
  String get permissionChangesNote;

  /// No description provided for @permissionNewGrant.
  ///
  /// In en, this message translates to:
  /// **'Newly reported as granted'**
  String get permissionNewGrant;

  /// No description provided for @permissionLostGrant.
  ///
  /// In en, this message translates to:
  /// **'No longer reported as granted'**
  String get permissionLostGrant;

  /// No description provided for @permissionVisible.
  ///
  /// In en, this message translates to:
  /// **'Newly visible app'**
  String get permissionVisible;

  /// No description provided for @permissionInvisible.
  ///
  /// In en, this message translates to:
  /// **'App no longer visible'**
  String get permissionInvisible;

  /// No description provided for @permissionVersionChanged.
  ///
  /// In en, this message translates to:
  /// **'App version changed'**
  String get permissionVersionChanged;

  /// No description provided for @permissionInfoAvailable.
  ///
  /// In en, this message translates to:
  /// **'More information available'**
  String get permissionInfoAvailable;

  /// No description provided for @permissionSpecial.
  ///
  /// In en, this message translates to:
  /// **'Special app access'**
  String get permissionSpecial;

  /// No description provided for @permissionSpecialReview.
  ///
  /// In en, this message translates to:
  /// **'Review in Android Settings'**
  String get permissionSpecialReview;

  /// No description provided for @permissionSpecialNote.
  ///
  /// In en, this message translates to:
  /// **'This review cannot verify whether special access is enabled. A manifest declaration is not proof.'**
  String get permissionSpecialNote;

  /// No description provided for @permissionSpecialList.
  ///
  /// In en, this message translates to:
  /// **'Accessibility services, notification access, display over other apps, device administration, install unknown apps, VPN access, and all-files access.'**
  String get permissionSpecialList;

  /// No description provided for @permissionSettingsReturn.
  ///
  /// In en, this message translates to:
  /// **'Return here after changing settings, then start a new review.'**
  String get permissionSettingsReturn;

  /// No description provided for @permissionExplain.
  ///
  /// In en, this message translates to:
  /// **'About this permission'**
  String get permissionExplain;

  /// No description provided for @permissionDetails.
  ///
  /// In en, this message translates to:
  /// **'Review details'**
  String get permissionDetails;

  /// No description provided for @permissionCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get permissionCamera;

  /// No description provided for @permissionCameraInfo.
  ///
  /// In en, this message translates to:
  /// **'Allows camera use for photos, video, or QR codes. Review access for apps you never use to capture anything.'**
  String get permissionCameraInfo;

  /// No description provided for @permissionMicrophone.
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get permissionMicrophone;

  /// No description provided for @permissionMicrophoneInfo.
  ///
  /// In en, this message translates to:
  /// **'Allows audio capture for calls, recording, or voice control. Review access if you do not use those features.'**
  String get permissionMicrophoneInfo;

  /// No description provided for @permissionLocation.
  ///
  /// In en, this message translates to:
  /// **'Foreground location'**
  String get permissionLocation;

  /// No description provided for @permissionLocationInfo.
  ///
  /// In en, this message translates to:
  /// **'Approximate or precise location helps with maps and nearby services. Approximate location may be enough.'**
  String get permissionLocationInfo;

  /// No description provided for @permissionBackground.
  ///
  /// In en, this message translates to:
  /// **'Background location'**
  String get permissionBackground;

  /// No description provided for @permissionBackgroundInfo.
  ///
  /// In en, this message translates to:
  /// **'Allows location access when the app is not in use, for example in location reminders. Check whether you need it.'**
  String get permissionBackgroundInfo;

  /// No description provided for @permissionContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get permissionContacts;

  /// No description provided for @permissionContactsInfo.
  ///
  /// In en, this message translates to:
  /// **'Can read or edit contacts or find device accounts. Messaging apps may use it to find people; review unneeded access.'**
  String get permissionContactsInfo;

  /// No description provided for @permissionCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get permissionCalendar;

  /// No description provided for @permissionCalendarInfo.
  ///
  /// In en, this message translates to:
  /// **'Lets apps read or add events for scheduling and reminders. Review access to private calendars.'**
  String get permissionCalendarInfo;

  /// No description provided for @permissionSms.
  ///
  /// In en, this message translates to:
  /// **'SMS'**
  String get permissionSms;

  /// No description provided for @permissionSmsInfo.
  ///
  /// In en, this message translates to:
  /// **'Depending on the grant, apps may read, receive, or send messages. Review access for unrelated apps.'**
  String get permissionSmsInfo;

  /// No description provided for @permissionPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get permissionPhone;

  /// No description provided for @permissionPhoneInfo.
  ///
  /// In en, this message translates to:
  /// **'May reveal call status or let apps place or answer calls. Phone or carrier apps may legitimately need this.'**
  String get permissionPhoneInfo;

  /// No description provided for @permissionCallLogs.
  ///
  /// In en, this message translates to:
  /// **'Call logs'**
  String get permissionCallLogs;

  /// No description provided for @permissionCallLogsInfo.
  ///
  /// In en, this message translates to:
  /// **'Can read or edit call history, for example to show recent calls. Call records can be private.'**
  String get permissionCallLogsInfo;

  /// No description provided for @permissionMedia.
  ///
  /// In en, this message translates to:
  /// **'Media and storage'**
  String get permissionMedia;

  /// No description provided for @permissionMediaInfo.
  ///
  /// In en, this message translates to:
  /// **'Helps apps edit or play photos, videos, and audio. Android can limit access to selected files; a grant does not prove full storage access.'**
  String get permissionMediaInfo;

  /// No description provided for @permissionNearby.
  ///
  /// In en, this message translates to:
  /// **'Nearby devices and Bluetooth'**
  String get permissionNearby;

  /// No description provided for @permissionNearbyInfo.
  ///
  /// In en, this message translates to:
  /// **'Can find or connect to accessories such as headphones. Older Android versions report Bluetooth grants differently.'**
  String get permissionNearbyInfo;

  /// No description provided for @permissionNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get permissionNotifications;

  /// No description provided for @permissionNotificationsInfo.
  ///
  /// In en, this message translates to:
  /// **'Lets apps post alerts on supported Android versions. This does not let them read other apps’ notifications.'**
  String get permissionNotificationsInfo;

  /// No description provided for @profEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profEdit;

  /// No description provided for @profDisplay.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get profDisplay;

  /// No description provided for @profNameRule.
  ///
  /// In en, this message translates to:
  /// **'Enter a name of 1–48 characters without control characters.'**
  String get profNameRule;

  /// No description provided for @profPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get profPreview;

  /// No description provided for @profSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get profSave;

  /// No description provided for @profSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get profSaved;

  /// No description provided for @profAvatar.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get profAvatar;

  /// No description provided for @profChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose image'**
  String get profChoose;

  /// No description provided for @profRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove local photo'**
  String get profRemove;

  /// No description provided for @profAvatarAbout.
  ///
  /// In en, this message translates to:
  /// **'PNG, JPEG or WebP, up to 2 MB and 2048 × 2048. Your photo is cropped to the center and stays on this device for this account.'**
  String get profAvatarAbout;

  /// No description provided for @profAvatarError.
  ///
  /// In en, this message translates to:
  /// **'This image could not be used. Choose a valid PNG, JPEG or WebP within the limits.'**
  String get profAvatarError;

  /// No description provided for @profAvatarStorage.
  ///
  /// In en, this message translates to:
  /// **'Your photo could not be saved on this device. The previous photo was not changed.'**
  String get profAvatarStorage;

  /// No description provided for @profAvatarSaved.
  ///
  /// In en, this message translates to:
  /// **'Local photo updated'**
  String get profAvatarSaved;

  /// No description provided for @profVerified.
  ///
  /// In en, this message translates to:
  /// **'Email verified'**
  String get profVerified;

  /// No description provided for @profUnverified.
  ///
  /// In en, this message translates to:
  /// **'Email not verified'**
  String get profUnverified;

  /// No description provided for @profVerifyUnknown.
  ///
  /// In en, this message translates to:
  /// **'Email verification not available'**
  String get profVerifyUnknown;

  /// No description provided for @profSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security & privacy'**
  String get profSecurity;

  /// No description provided for @profProvider.
  ///
  /// In en, this message translates to:
  /// **'Sign-in providers'**
  String get profProvider;

  /// No description provided for @profPasswordProvider.
  ///
  /// In en, this message translates to:
  /// **'Email and password'**
  String get profPasswordProvider;

  /// No description provided for @profPassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get profPassword;

  /// No description provided for @profCurrentPass.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get profCurrentPass;

  /// No description provided for @profNewPass.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get profNewPass;

  /// No description provided for @profPassRule.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password and a different new password of 12–128 characters. Confirm it exactly.'**
  String get profPassRule;

  /// No description provided for @profPassSaved.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get profPassSaved;

  /// No description provided for @profShowPass.
  ///
  /// In en, this message translates to:
  /// **'Show passwords'**
  String get profShowPass;

  /// No description provided for @profHidePass.
  ///
  /// In en, this message translates to:
  /// **'Hide passwords'**
  String get profHidePass;

  /// No description provided for @profGoogleSecurity.
  ///
  /// In en, this message translates to:
  /// **'Manage your password, recovery and security in your Google Account. Cyber Uday cannot change your Google password.'**
  String get profGoogleSecurity;

  /// No description provided for @profRecovery.
  ///
  /// In en, this message translates to:
  /// **'Account recovery'**
  String get profRecovery;

  /// No description provided for @profRecoveryHelp.
  ///
  /// In en, this message translates to:
  /// **'Keep access to the email or account you use to sign in. For an email/password account, use Forgot password on the sign-in page to request a reset link.'**
  String get profRecoveryHelp;

  /// No description provided for @profPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Local data and privacy'**
  String get profPrivacy;

  /// No description provided for @profPrivacyHelp.
  ///
  /// In en, this message translates to:
  /// **'Custom photos and preferences are stored on this device. Reports kept during this session are not cloud backups and have not been submitted. Export important drafts before refreshing or leaving.'**
  String get profPrivacyHelp;

  /// No description provided for @profPreferences.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profPreferences;

  /// No description provided for @profAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get profAppearance;

  /// No description provided for @profLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get profLight;

  /// No description provided for @profDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get profDark;

  /// No description provided for @profSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get profSystem;

  /// No description provided for @profAccess.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get profAccess;

  /// No description provided for @profMotion.
  ///
  /// In en, this message translates to:
  /// **'Reduce motion'**
  String get profMotion;

  /// No description provided for @profContrast.
  ///
  /// In en, this message translates to:
  /// **'High contrast'**
  String get profContrast;

  /// No description provided for @profPrefsNotSaved.
  ///
  /// In en, this message translates to:
  /// **'This setting is active now but could not be saved for the next visit.'**
  String get profPrefsNotSaved;

  /// No description provided for @profAbout.
  ///
  /// In en, this message translates to:
  /// **'About & updates'**
  String get profAbout;

  /// No description provided for @profWebsite.
  ///
  /// In en, this message translates to:
  /// **'Official website'**
  String get profWebsite;

  /// No description provided for @profVersion.
  ///
  /// In en, this message translates to:
  /// **'Loaded version'**
  String get profVersion;

  /// No description provided for @profVersionMissing.
  ///
  /// In en, this message translates to:
  /// **'Build metadata unavailable'**
  String get profVersionMissing;

  /// No description provided for @profCheckUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get profCheckUpdates;

  /// No description provided for @profUpToDate.
  ///
  /// In en, this message translates to:
  /// **'This build matches the version served by this website.'**
  String get profUpToDate;

  /// No description provided for @profRemoteOlder.
  ///
  /// In en, this message translates to:
  /// **'This website serves an older build. No newer update was found.'**
  String get profRemoteOlder;

  /// No description provided for @profNewBuild.
  ///
  /// In en, this message translates to:
  /// **'A newer build is available on this website.'**
  String get profNewBuild;

  /// No description provided for @profCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'The hosted build could not be verified. No update status is known.'**
  String get profCheckFailed;

  /// No description provided for @profNativeUpdate.
  ///
  /// In en, this message translates to:
  /// **'Check the store or channel where you installed the app. This app does not verify store updates.'**
  String get profNativeUpdate;

  /// No description provided for @profReload.
  ///
  /// In en, this message translates to:
  /// **'Refresh to update'**
  String get profReload;

  /// No description provided for @profReloadWarning.
  ///
  /// In en, this message translates to:
  /// **'Refreshing closes the current session. Unsaved incident details and session-only drafts may be permanently lost. Export anything you need before continuing.'**
  String get profReloadWarning;

  /// No description provided for @profHelp.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get profHelp;

  /// No description provided for @profFaq.
  ///
  /// In en, this message translates to:
  /// **'Frequently asked questions'**
  String get profFaq;

  /// No description provided for @profFaqReports.
  ///
  /// In en, this message translates to:
  /// **'Are local reports submitted?'**
  String get profFaqReports;

  /// No description provided for @profFaqScans.
  ///
  /// In en, this message translates to:
  /// **'What does the scanner check?'**
  String get profFaqScans;

  /// No description provided for @profFaqScanAnswer.
  ///
  /// In en, this message translates to:
  /// **'It checks the links, messages and supported files you select. It does not scan your entire device or guarantee that an item is safe.'**
  String get profFaqScanAnswer;

  /// No description provided for @profLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open this link.'**
  String get profLinkFailed;

  /// No description provided for @profUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Account information is not available.'**
  String get profUnavailable;

  /// No description provided for @premiumWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Citizen workspace'**
  String get premiumWorkspace;

  /// No description provided for @premiumProtect.
  ///
  /// In en, this message translates to:
  /// **'Start a safety check'**
  String get premiumProtect;

  /// No description provided for @premiumScannerAction.
  ///
  /// In en, this message translates to:
  /// **'Check links, messages and supported files.'**
  String get premiumScannerAction;

  /// No description provided for @premiumDraftAction.
  ///
  /// In en, this message translates to:
  /// **'Create a guided local report draft.'**
  String get premiumDraftAction;

  /// No description provided for @premiumGuest.
  ///
  /// In en, this message translates to:
  /// **'Citizen'**
  String get premiumGuest;

  /// No description provided for @premiumSearch.
  ///
  /// In en, this message translates to:
  /// **'Search tools and safety tips'**
  String get premiumSearch;

  /// No description provided for @premiumSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching tools or tips.'**
  String get premiumSearchEmpty;

  /// No description provided for @premiumCollapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse sidebar'**
  String get premiumCollapse;

  /// No description provided for @premiumExpand.
  ///
  /// In en, this message translates to:
  /// **'Expand sidebar'**
  String get premiumExpand;

  /// No description provided for @premiumTools.
  ///
  /// In en, this message translates to:
  /// **'Awareness & tools'**
  String get premiumTools;

  /// No description provided for @premiumEngagement.
  ///
  /// In en, this message translates to:
  /// **'Engagement'**
  String get premiumEngagement;

  /// No description provided for @premiumAccount.
  ///
  /// In en, this message translates to:
  /// **'Account & support'**
  String get premiumAccount;

  /// No description provided for @premiumSession.
  ///
  /// In en, this message translates to:
  /// **'This session only'**
  String get premiumSession;

  /// No description provided for @premiumLinks.
  ///
  /// In en, this message translates to:
  /// **'Links checked'**
  String get premiumLinks;

  /// No description provided for @premiumMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages checked'**
  String get premiumMessages;

  /// No description provided for @premiumFiles.
  ///
  /// In en, this message translates to:
  /// **'Files checked'**
  String get premiumFiles;

  /// No description provided for @premiumReports.
  ///
  /// In en, this message translates to:
  /// **'Local drafts kept'**
  String get premiumReports;

  /// No description provided for @premiumEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded in this session yet.'**
  String get premiumEmpty;

  /// No description provided for @premiumDeviceLimit.
  ///
  /// In en, this message translates to:
  /// **'A browser cannot scan your whole device. Check a file you select, or review your device settings manually.'**
  String get premiumDeviceLimit;

  /// No description provided for @premiumDeviceSettings.
  ///
  /// In en, this message translates to:
  /// **'Device security checklist'**
  String get premiumDeviceSettings;

  /// No description provided for @premiumPc.
  ///
  /// In en, this message translates to:
  /// **'PC security'**
  String get premiumPc;

  /// No description provided for @premiumMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile security'**
  String get premiumMobile;

  /// No description provided for @premiumPcIntro.
  ///
  /// In en, this message translates to:
  /// **'Update your browser and operating system, remove extensions you no longer trust, and review downloaded files before opening them.'**
  String get premiumPcIntro;

  /// No description provided for @premiumMobileIntro.
  ///
  /// In en, this message translates to:
  /// **'Review app permissions in Settings and remove apps you do not recognize. Where Android Share to Scan is available, share only the item you want to inspect.'**
  String get premiumMobileIntro;

  /// No description provided for @premiumCheckFile.
  ///
  /// In en, this message translates to:
  /// **'Check a supported file or APK'**
  String get premiumCheckFile;

  /// No description provided for @premiumChecklist.
  ///
  /// In en, this message translates to:
  /// **'Safety Checklist Progress'**
  String get premiumChecklist;

  /// No description provided for @premiumChecklistHelp.
  ///
  /// In en, this message translates to:
  /// **'Based on the habits you mark complete; not a device safety rating.'**
  String get premiumChecklistHelp;

  /// No description provided for @premiumImprove.
  ///
  /// In en, this message translates to:
  /// **'Improve progress'**
  String get premiumImprove;

  /// No description provided for @premiumPasswords.
  ///
  /// In en, this message translates to:
  /// **'Use a unique password for each account'**
  String get premiumPasswords;

  /// No description provided for @premiumMfa.
  ///
  /// In en, this message translates to:
  /// **'Turn on two-factor authentication'**
  String get premiumMfa;

  /// No description provided for @premiumUpdates.
  ///
  /// In en, this message translates to:
  /// **'Install device and browser updates'**
  String get premiumUpdates;

  /// No description provided for @premiumLock.
  ///
  /// In en, this message translates to:
  /// **'Enable a screen lock'**
  String get premiumLock;

  /// No description provided for @premiumRecovery.
  ///
  /// In en, this message translates to:
  /// **'Review account recovery options'**
  String get premiumRecovery;

  /// No description provided for @premiumPhishing.
  ///
  /// In en, this message translates to:
  /// **'Pause and check suspicious messages'**
  String get premiumPhishing;

  /// No description provided for @premiumFeatured.
  ///
  /// In en, this message translates to:
  /// **'Featured safety tip'**
  String get premiumFeatured;

  /// No description provided for @premiumInsights.
  ///
  /// In en, this message translates to:
  /// **'Safety insights'**
  String get premiumInsights;

  /// No description provided for @premiumLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn more'**
  String get premiumLearn;

  /// No description provided for @premiumPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous tip'**
  String get premiumPrevious;

  /// No description provided for @premiumNext.
  ///
  /// In en, this message translates to:
  /// **'Next tip'**
  String get premiumNext;

  /// No description provided for @premiumLessons.
  ///
  /// In en, this message translates to:
  /// **'Safety lessons'**
  String get premiumLessons;

  /// No description provided for @premiumLessonPhishing.
  ///
  /// In en, this message translates to:
  /// **'Spot a phishing attempt'**
  String get premiumLessonPhishing;

  /// No description provided for @premiumStartLesson.
  ///
  /// In en, this message translates to:
  /// **'Start lesson'**
  String get premiumStartLesson;

  /// No description provided for @premiumLessonSummary.
  ///
  /// In en, this message translates to:
  /// **'Practice what to do when a message pressures you to click a link.'**
  String get premiumLessonSummary;

  /// No description provided for @premiumLessonDone.
  ///
  /// In en, this message translates to:
  /// **'Lesson completed'**
  String get premiumLessonDone;

  /// No description provided for @premiumReview.
  ///
  /// In en, this message translates to:
  /// **'Review lesson'**
  String get premiumReview;

  /// No description provided for @premiumGood.
  ///
  /// In en, this message translates to:
  /// **'Correct. Lesson complete.'**
  String get premiumGood;

  /// No description provided for @premiumIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Not quite. Read the tip and try another answer.'**
  String get premiumIncorrect;

  /// No description provided for @premiumPhishingPrompt.
  ///
  /// In en, this message translates to:
  /// **'A message says your account will be closed in 10 minutes unless you tap a link. What do you do?'**
  String get premiumPhishingPrompt;

  /// No description provided for @premiumPhishingWrong.
  ///
  /// In en, this message translates to:
  /// **'Open the link to check'**
  String get premiumPhishingWrong;

  /// No description provided for @premiumPhishingRight.
  ///
  /// In en, this message translates to:
  /// **'Open the service directly using its known app or address'**
  String get premiumPhishingRight;

  /// No description provided for @premiumOtpPrompt.
  ///
  /// In en, this message translates to:
  /// **'A caller claiming to be bank support asks for the code you just received. What do you do?'**
  String get premiumOtpPrompt;

  /// No description provided for @premiumOtpWrong.
  ///
  /// In en, this message translates to:
  /// **'Read out the code'**
  String get premiumOtpWrong;

  /// No description provided for @premiumOtpRight.
  ///
  /// In en, this message translates to:
  /// **'End the call and contact the bank using its official number'**
  String get premiumOtpRight;

  /// No description provided for @premiumQrPrompt.
  ///
  /// In en, this message translates to:
  /// **'A stranger sends a QR code so you can “receive” a refund. What do you do?'**
  String get premiumQrPrompt;

  /// No description provided for @premiumQrWrong.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR code and enter a PIN'**
  String get premiumQrWrong;

  /// No description provided for @premiumQrRight.
  ///
  /// In en, this message translates to:
  /// **'Do not scan it. Check the refund in the official app.'**
  String get premiumQrRight;

  /// No description provided for @premiumPoints.
  ///
  /// In en, this message translates to:
  /// **'Learning points'**
  String get premiumPoints;

  /// No description provided for @premiumBadge.
  ///
  /// In en, this message translates to:
  /// **'Safety learner'**
  String get premiumBadge;

  /// No description provided for @premiumRewardsIntro.
  ///
  /// In en, this message translates to:
  /// **'Earn points by completing safety lessons. Points have no cash value and reset when this session ends.'**
  String get premiumRewardsIntro;

  /// No description provided for @premiumBadgeLocked.
  ///
  /// In en, this message translates to:
  /// **'Complete every lesson to unlock the badge.'**
  String get premiumBadgeLocked;

  /// No description provided for @premiumTipPasswords.
  ///
  /// In en, this message translates to:
  /// **'A different password for every account'**
  String get premiumTipPasswords;

  /// No description provided for @premiumTipPasswordsBody.
  ///
  /// In en, this message translates to:
  /// **'Use a password manager to create and store unique passwords. Start with email and banking accounts. Turn on two-factor authentication and keep recovery codes somewhere private.'**
  String get premiumTipPasswordsBody;

  /// No description provided for @premiumTipUpi.
  ///
  /// In en, this message translates to:
  /// **'Pause before approving UPI requests'**
  String get premiumTipUpi;

  /// No description provided for @premiumTipUpiBody.
  ///
  /// In en, this message translates to:
  /// **'A UPI PIN authorizes a payment out of your account. You do not enter it to receive money. Verify the payee and amount in your payment app before approving a request.'**
  String get premiumTipUpiBody;

  /// No description provided for @premiumTipPhishing.
  ///
  /// In en, this message translates to:
  /// **'Read past the urgency'**
  String get premiumTipPhishing;

  /// No description provided for @premiumTipPhishingBody.
  ///
  /// In en, this message translates to:
  /// **'Scam messages try to make you act before you check. Do not follow the link. Open the service from your bookmarks or its official app, and inspect any claim there.'**
  String get premiumTipPhishingBody;

  /// No description provided for @premiumTipOtp.
  ///
  /// In en, this message translates to:
  /// **'Keep one-time codes to yourself'**
  String get premiumTipOtp;

  /// No description provided for @premiumTipOtpBody.
  ///
  /// In en, this message translates to:
  /// **'Never read out an OTP to a caller or share it in chat. If someone claims to be support, hang up and use the official contact number from the service itself.'**
  String get premiumTipOtpBody;

  /// No description provided for @premiumTipQr.
  ///
  /// In en, this message translates to:
  /// **'Check where a QR code leads'**
  String get premiumTipQr;

  /// No description provided for @premiumTipQrBody.
  ///
  /// In en, this message translates to:
  /// **'Preview the address before opening a QR link. For payments, verify the merchant name and amount in your payment app. Do not scan a stranger’s code to receive money.'**
  String get premiumTipQrBody;

  /// No description provided for @premiumTipRecovery.
  ///
  /// In en, this message translates to:
  /// **'Prepare for account recovery'**
  String get premiumTipRecovery;

  /// No description provided for @premiumTipRecoveryBody.
  ///
  /// In en, this message translates to:
  /// **'Review recovery email addresses and phone numbers in your trusted app. Remove ones you no longer control. Store backup codes safely and keep your device screen locked.'**
  String get premiumTipRecoveryBody;

  /// No description provided for @premiumComplete.
  ///
  /// In en, this message translates to:
  /// **'Analysis returned'**
  String get premiumComplete;

  /// No description provided for @premiumPartial.
  ///
  /// In en, this message translates to:
  /// **'Partial analysis'**
  String get premiumPartial;

  /// No description provided for @premiumUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Analysis unavailable'**
  String get premiumUnavailable;

  /// No description provided for @premiumFailed.
  ///
  /// In en, this message translates to:
  /// **'Analysis failed'**
  String get premiumFailed;

  /// No description provided for @premiumTimeout.
  ///
  /// In en, this message translates to:
  /// **'Analysis timed out'**
  String get premiumTimeout;

  /// No description provided for @premiumUnknown.
  ///
  /// In en, this message translates to:
  /// **'Risk uncertain'**
  String get premiumUnknown;

  /// No description provided for @premiumDraftEvent.
  ///
  /// In en, this message translates to:
  /// **'Draft kept locally · not submitted'**
  String get premiumDraftEvent;

  /// No description provided for @premiumEmergencyEvent.
  ///
  /// In en, this message translates to:
  /// **'Emergency guidance opened'**
  String get premiumEmergencyEvent;

  /// No description provided for @reportUnsaved.
  ///
  /// In en, this message translates to:
  /// **'Unsaved edits. Keep this draft in the current session before leaving this page.'**
  String get reportUnsaved;

  /// No description provided for @reportDeleted.
  ///
  /// In en, this message translates to:
  /// **'Saved local draft deleted from this browser. Nothing was submitted.'**
  String get reportDeleted;

  /// No description provided for @reportPdfUnsupported.
  ///
  /// In en, this message translates to:
  /// **'PDF export currently supports basic Latin text only. Your draft has not been sent or cleared; save it locally to keep it.'**
  String get reportPdfUnsupported;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your local incident report'**
  String get reportTitle;

  /// No description provided for @reportReplaceConfirm.
  ///
  /// In en, this message translates to:
  /// **'Replace the edits on this page with the saved local draft? Unsaved edits will be lost.'**
  String get reportReplaceConfirm;

  /// No description provided for @reportOpen.
  ///
  /// In en, this message translates to:
  /// **'Open saved draft'**
  String get reportOpen;

  /// No description provided for @reportCreateFromScan.
  ///
  /// In en, this message translates to:
  /// **'Create report from this scan'**
  String get reportCreateFromScan;

  /// No description provided for @reportScanEvidence.
  ///
  /// In en, this message translates to:
  /// **'Original scan findings and limitations'**
  String get reportScanEvidence;

  /// No description provided for @reportStorageNotice.
  ///
  /// In en, this message translates to:
  /// **'Drafts stay only in this open app session. They are not encrypted or backed up. Refreshing or closing the page may permanently erase them. Nothing is sent to Cyber Uday staff, police, or any Cyber Cell.'**
  String get reportStorageNotice;

  /// No description provided for @reportStorageConsent.
  ///
  /// In en, this message translates to:
  /// **'I understand this draft stays only in the open app session and is not encrypted or backed up.'**
  String get reportStorageConsent;

  /// No description provided for @reportStorageFailed.
  ///
  /// In en, this message translates to:
  /// **'Local storage could not be read or updated. Nothing was confirmed saved. Keep this page open or export a PDF. Limit: 5 drafts and 3 MB in total.'**
  String get reportStorageFailed;

  /// No description provided for @reportValidation.
  ///
  /// In en, this message translates to:
  /// **'Describe the incident first. Keep each text field within 10,000 characters.'**
  String get reportValidation;

  /// No description provided for @reportSavedLocal.
  ///
  /// In en, this message translates to:
  /// **'Kept for this open session only. Not submitted or backed up.'**
  String get reportSavedLocal;

  /// No description provided for @reportOpenedLocal.
  ///
  /// In en, this message translates to:
  /// **'Local draft reopened. Review your changes before saving again.'**
  String get reportOpenedLocal;

  /// No description provided for @reportAttachmentFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not attach this file. Use a matching PNG, PDF or plain-text TXT file, at most 512 KB each. Maximum 2 files; TXT limit 64 KB. Unsupported or mismatched files are not attached.'**
  String get reportAttachmentFailed;

  /// No description provided for @reportAttachmentHelp.
  ///
  /// In en, this message translates to:
  /// **'Optional: PNG, PDF or TXT, up to 2 files, 512 KB each (TXT: 64 KB). Attachments are untrusted, not malware-cleared. PDFs are never opened or executed here. PDF exports list attachment metadata, not file contents.'**
  String get reportAttachmentHelp;

  /// No description provided for @reportLegacyOpen.
  ///
  /// In en, this message translates to:
  /// **'Find older drafts'**
  String get reportLegacyOpen;

  /// No description provided for @reportLegacyWarning.
  ///
  /// In en, this message translates to:
  /// **'Older drafts are stored in this browser. Export important reports before clearing browser data. Recovered drafts are unencrypted; view and export only on a trusted device. The original data will not be changed.'**
  String get reportLegacyWarning;

  /// No description provided for @reportLegacyItem.
  ///
  /// In en, this message translates to:
  /// **'Older local draft'**
  String get reportLegacyItem;

  /// No description provided for @reportLegacyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No compatible older drafts were found.'**
  String get reportLegacyEmpty;

  /// No description provided for @reportLegacyFailed.
  ///
  /// In en, this message translates to:
  /// **'Older draft data could not be safely read. The original browser data was left unchanged.'**
  String get reportLegacyFailed;

  /// No description provided for @reportEvidenceDownload.
  ///
  /// In en, this message translates to:
  /// **'Download evidence file'**
  String get reportEvidenceDownload;

  /// No description provided for @reportEvidenceExportFailed.
  ///
  /// In en, this message translates to:
  /// **'The evidence download could not be started. Your draft and attachment have not changed.'**
  String get reportEvidenceExportFailed;

  /// No description provided for @reportPortableUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Encrypted backup and import are unavailable. Downloaded PDFs and evidence files are not encrypted and may contain sensitive information.'**
  String get reportPortableUnavailable;

  /// No description provided for @reportEvidenceExported.
  ///
  /// In en, this message translates to:
  /// **'Evidence download started. The exported file may contain sensitive information and is unencrypted.'**
  String get reportEvidenceExported;

  /// No description provided for @reportEvidenceExportWarning.
  ///
  /// In en, this message translates to:
  /// **'Evidence downloads are unencrypted and may contain sensitive information. Evidence files are separate; they are not embedded in the report PDF.'**
  String get reportEvidenceExportWarning;

  /// No description provided for @reportDetailsStep.
  ///
  /// In en, this message translates to:
  /// **'1. Describe the incident'**
  String get reportDetailsStep;

  /// No description provided for @reportDetailsHelp.
  ///
  /// In en, this message translates to:
  /// **'Explain what happened in your own words. Imported scan findings stay separate from your editable account.'**
  String get reportDetailsHelp;

  /// No description provided for @reportEvidenceStep.
  ///
  /// In en, this message translates to:
  /// **'2. Add local evidence (optional)'**
  String get reportEvidenceStep;

  /// No description provided for @reportSaveStep.
  ///
  /// In en, this message translates to:
  /// **'3. Keep your local report'**
  String get reportSaveStep;

  /// No description provided for @reportAttach.
  ///
  /// In en, this message translates to:
  /// **'Attach local evidence'**
  String get reportAttach;

  /// No description provided for @reportRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove attachment'**
  String get reportRemove;

  /// No description provided for @reportPreviewUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Image preview unavailable. File metadata is retained.'**
  String get reportPreviewUnavailable;

  /// No description provided for @reportMetadata.
  ///
  /// In en, this message translates to:
  /// **'Attachment details'**
  String get reportMetadata;

  /// No description provided for @reportSaveLocal.
  ///
  /// In en, this message translates to:
  /// **'Keep draft for this session'**
  String get reportSaveLocal;

  /// No description provided for @reportSavedDrafts.
  ///
  /// In en, this message translates to:
  /// **'Your local drafts'**
  String get reportSavedDrafts;

  /// No description provided for @reportNoDrafts.
  ///
  /// In en, this message translates to:
  /// **'No drafts in this open session.'**
  String get reportNoDrafts;

  /// No description provided for @reportDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete local draft'**
  String get reportDelete;

  /// No description provided for @reportDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this saved local draft and its stored attachments? This cannot be undone.'**
  String get reportDeleteConfirm;

  /// No description provided for @reportLocalLabel.
  ///
  /// In en, this message translates to:
  /// **'LOCAL DRAFT — NOT SUBMITTED'**
  String get reportLocalLabel;

  /// No description provided for @citizenComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Available soon'**
  String get citizenComingSoon;

  /// No description provided for @citizenLocalOnly.
  ///
  /// In en, this message translates to:
  /// **'Local only'**
  String get citizenLocalOnly;

  /// No description provided for @citizenWebUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Currently unavailable in web beta'**
  String get citizenWebUnavailable;

  /// No description provided for @citizenCheckSomething.
  ///
  /// In en, this message translates to:
  /// **'Check something suspicious'**
  String get citizenCheckSomething;

  /// No description provided for @citizenSystemScanNotice.
  ///
  /// In en, this message translates to:
  /// **'A browser cannot scan your whole phone or computer. You can check an individual file, link or message in Threat Scanner. Nothing is installed or run.'**
  String get citizenSystemScanNotice;

  /// No description provided for @citizenRewardsNotice.
  ///
  /// In en, this message translates to:
  /// **'Learning rewards are being prepared. There is no points balance, reward claim or premium entitlement in this beta. You can still check suspicious items now.'**
  String get citizenRewardsNotice;

  /// No description provided for @citizenBankNotice.
  ///
  /// In en, this message translates to:
  /// **'Bank connections and support requests are unavailable in this web beta. No bank permission has been saved. Never share banking passwords, PINs or OTPs. For urgent help, use the emergency contacts.'**
  String get citizenBankNotice;

  /// No description provided for @citizenSessionsNotice.
  ///
  /// In en, this message translates to:
  /// **'Appointments are not available yet. No expert has been booked and no payment is required. If you need urgent help, open emergency contacts.'**
  String get citizenSessionsNotice;

  /// No description provided for @citizenContactNotice.
  ///
  /// In en, this message translates to:
  /// **'In-app support requests are not connected in this beta. No message has been sent. For urgent help, open emergency contacts; you can also prepare a local report draft.'**
  String get citizenContactNotice;

  /// No description provided for @citizenOpenEmergency.
  ///
  /// In en, this message translates to:
  /// **'Open emergency contacts'**
  String get citizenOpenEmergency;

  /// No description provided for @citizenCallUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Calling is not available in this browser. Use the displayed number on your phone. No call has been placed.'**
  String get citizenCallUnavailable;

  /// No description provided for @citizenNewsNotice.
  ///
  /// In en, this message translates to:
  /// **'External news links are available below. Community news publishing is not available in this beta.'**
  String get citizenNewsNotice;

  /// No description provided for @citizenLocalHelp.
  ///
  /// In en, this message translates to:
  /// **'Guidance only. No alert or report is sent automatically.'**
  String get citizenLocalHelp;

  /// No description provided for @betaCloudSaveUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Cloud saving is not available in this beta. You can keep a local draft or export a PDF.'**
  String get betaCloudSaveUnavailable;

  /// No description provided for @betaSubmissionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Online report submission is not available in this beta. Your report has not been sent to Cyber Uday or any Cyber Cell.'**
  String get betaSubmissionUnavailable;

  /// No description provided for @betaLocalDraftNotice.
  ///
  /// In en, this message translates to:
  /// **'Session-only local draft. It is not a cloud backup and has not been sent to Cyber Uday staff, police, or any Cyber Cell. Refreshing or closing this page may permanently erase it. Export the PDF to keep a copy.'**
  String get betaLocalDraftNotice;

  /// No description provided for @betaHistoryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Cloud report history is not available in this beta. Local PDF exports are not cloud records.'**
  String get betaHistoryUnavailable;

  /// No description provided for @betaExportPdf.
  ///
  /// In en, this message translates to:
  /// **'Export local PDF'**
  String get betaExportPdf;

  /// No description provided for @betaPdfFailed.
  ///
  /// In en, this message translates to:
  /// **'The local PDF could not be exported. Your draft has not been sent or saved to the cloud.'**
  String get betaPdfFailed;

  /// No description provided for @referralDisabled.
  ///
  /// In en, this message translates to:
  /// **'Trusted referral API is not connected.'**
  String get referralDisabled;

  /// No description provided for @referralUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'A verified organizational session is required. No referral success was confirmed.'**
  String get referralUnauthorized;

  /// No description provided for @referralForbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have access to this referral.'**
  String get referralForbidden;

  /// No description provided for @referralConflict.
  ///
  /// In en, this message translates to:
  /// **'The referral changed or this request conflicts. Refresh before continuing.'**
  String get referralConflict;

  /// No description provided for @referralNetwork.
  ///
  /// In en, this message translates to:
  /// **'Connection unavailable. No referral success was confirmed.'**
  String get referralNetwork;

  /// No description provided for @referralTimeout.
  ///
  /// In en, this message translates to:
  /// **'The request timed out. Its outcome is unknown; retry only the same request and key.'**
  String get referralTimeout;

  /// No description provided for @referralInvalidResponse.
  ///
  /// In en, this message translates to:
  /// **'The referral response could not be verified. No success was confirmed.'**
  String get referralInvalidResponse;

  /// No description provided for @cpDemoLogin.
  ///
  /// In en, this message translates to:
  /// **'Login as Demo Collaboration Reviewer'**
  String get cpDemoLogin;

  /// No description provided for @cpWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Cyber Cell Collaboration'**
  String get cpWorkspace;

  /// No description provided for @cpIdentity.
  ///
  /// In en, this message translates to:
  /// **'Collaboration Reviewer — Demo'**
  String get cpIdentity;

  /// No description provided for @cpDemoNotice.
  ///
  /// In en, this message translates to:
  /// **'DEMO MODE · Synthetic data only. Simulation only — not transmitted. No government affiliation.'**
  String get cpDemoNotice;

  /// No description provided for @cpSessionNotice.
  ///
  /// In en, this message translates to:
  /// **'Separate demo sign-in required for each portal. Data lasts until reload or Restore demo data.'**
  String get cpSessionNotice;

  /// No description provided for @cpRefer.
  ///
  /// In en, this message translates to:
  /// **'Simulate referral to Cyber Cell'**
  String get cpRefer;

  /// No description provided for @cpReferrals.
  ///
  /// In en, this message translates to:
  /// **'Demo referral inbox'**
  String get cpReferrals;

  /// No description provided for @cpPending.
  ///
  /// In en, this message translates to:
  /// **'Awaiting review'**
  String get cpPending;

  /// No description provided for @cpReviewing.
  ///
  /// In en, this message translates to:
  /// **'Under demo review'**
  String get cpReviewing;

  /// No description provided for @cpInformationRequested.
  ///
  /// In en, this message translates to:
  /// **'More information requested — simulation only'**
  String get cpInformationRequested;

  /// No description provided for @cpReviewed.
  ///
  /// In en, this message translates to:
  /// **'Demo review completed'**
  String get cpReviewed;

  /// No description provided for @cpStartReview.
  ///
  /// In en, this message translates to:
  /// **'Start demo review'**
  String get cpStartReview;

  /// No description provided for @cpRequestInfo.
  ///
  /// In en, this message translates to:
  /// **'Simulate information request'**
  String get cpRequestInfo;

  /// No description provided for @cpCompleteReview.
  ///
  /// In en, this message translates to:
  /// **'Complete demo review'**
  String get cpCompleteReview;

  /// No description provided for @cpEmpty.
  ///
  /// In en, this message translates to:
  /// **'No demo referrals yet. Refer a synthetic incident from the Team Portal.'**
  String get cpEmpty;

  /// No description provided for @cpHistory.
  ///
  /// In en, this message translates to:
  /// **'Shared referral activity'**
  String get cpHistory;

  /// No description provided for @cpSubmittedBy.
  ///
  /// In en, this message translates to:
  /// **'Team Analyst — Demo'**
  String get cpSubmittedBy;

  /// No description provided for @cpReferralsCount.
  ///
  /// In en, this message translates to:
  /// **'Total demo referrals'**
  String get cpReferralsCount;

  /// No description provided for @cpActionRejected.
  ///
  /// In en, this message translates to:
  /// **'This demo action is unavailable or the transition is invalid.'**
  String get cpActionRejected;

  /// No description provided for @cpBackInbox.
  ///
  /// In en, this message translates to:
  /// **'Back to demo inbox'**
  String get cpBackInbox;

  /// No description provided for @languageSelectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get languageSelectionTitle;

  /// No description provided for @languageSelectionDescription.
  ///
  /// In en, this message translates to:
  /// **'Select the language you are most comfortable using.'**
  String get languageSelectionDescription;

  /// No description provided for @languageSelectionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get languageSelectionContinue;

  /// No description provided for @languageSelectionSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get languageSelectionSaving;

  /// No description provided for @languageSelectionMore.
  ///
  /// In en, this message translates to:
  /// **'+ More Indian languages'**
  String get languageSelectionMore;

  /// No description provided for @languageSelectionMoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Indian languages'**
  String get languageSelectionMoreTitle;

  /// No description provided for @languageSelectionSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search languages'**
  String get languageSelectionSearchHint;

  /// No description provided for @languageSelectionComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get languageSelectionComingSoon;

  /// No description provided for @languageSelectionSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get languageSelectionSelected;

  /// No description provided for @languageSelectionNotSelected.
  ///
  /// In en, this message translates to:
  /// **'Not selected'**
  String get languageSelectionNotSelected;

  /// No description provided for @languageSelectionNoResults.
  ///
  /// In en, this message translates to:
  /// **'No languages found'**
  String get languageSelectionNoResults;

  /// No description provided for @onboardingBrandLine.
  ///
  /// In en, this message translates to:
  /// **'Your Digital Bodyguard'**
  String get onboardingBrandLine;

  /// No description provided for @onboardingPage1Title.
  ///
  /// In en, this message translates to:
  /// **'Stay protected in the digital world.'**
  String get onboardingPage1Title;

  /// No description provided for @onboardingPage1Description.
  ///
  /// In en, this message translates to:
  /// **'Cyber Uday helps you spot suspicious digital activity and take the next safe step.'**
  String get onboardingPage1Description;

  /// No description provided for @onboardingPage2Title.
  ///
  /// In en, this message translates to:
  /// **'Detect threats before they grow.'**
  String get onboardingPage2Title;

  /// No description provided for @onboardingPage2Description.
  ///
  /// In en, this message translates to:
  /// **'Check suspicious links and messages, scan for threats, report cybercrime, and get emergency guidance.'**
  String get onboardingPage2Description;

  /// No description provided for @onboardingPage3Title.
  ///
  /// In en, this message translates to:
  /// **'Protect what matters.'**
  String get onboardingPage3Title;

  /// No description provided for @onboardingPage3Description.
  ///
  /// In en, this message translates to:
  /// **'Cyber Uday is designed to grow with your digital safety needs—for you, your family, your business, and your finances.'**
  String get onboardingPage3Description;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get onboardingGetStarted;

  /// No description provided for @onboardingPageIndicator.
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {total}'**
  String onboardingPageIndicator(int current, int total);

  /// No description provided for @onboardingPage1VisualLabel.
  ///
  /// In en, this message translates to:
  /// **'Cyber Uday protection mark'**
  String get onboardingPage1VisualLabel;

  /// No description provided for @onboardingPage2VisualLabel.
  ///
  /// In en, this message translates to:
  /// **'Link and message safety checks'**
  String get onboardingPage2VisualLabel;

  /// No description provided for @onboardingPage3VisualLabel.
  ///
  /// In en, this message translates to:
  /// **'Protection for people, work, and finances'**
  String get onboardingPage3VisualLabel;

  /// No description provided for @authBrandLine.
  ///
  /// In en, this message translates to:
  /// **'Your Digital Bodyguard'**
  String get authBrandLine;

  /// No description provided for @authWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authWelcomeBack;

  /// No description provided for @authSignInIntro.
  ///
  /// In en, this message translates to:
  /// **'Stay protected from digital threats, fraud, and cybercrime.'**
  String get authSignInIntro;

  /// No description provided for @authEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get authEmailLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignIn;

  /// No description provided for @authContinueGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authContinueGoogle;

  /// No description provided for @authSecurityNotice.
  ///
  /// In en, this message translates to:
  /// **'Firebase automatically checks sign-in attempts for abuse and may request an additional security check.'**
  String get authSecurityNotice;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPassword;

  /// No description provided for @authNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get authNoAccount;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccount;

  /// No description provided for @authEmailValidation.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get authEmailValidation;

  /// No description provided for @authPasswordValidation.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get authPasswordValidation;

  /// No description provided for @authResetEmailPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address first.'**
  String get authResetEmailPrompt;

  /// No description provided for @authResetEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset link sent to {email}.'**
  String authResetEmailSent(Object email);

  /// No description provided for @authSignUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get authSignUpTitle;

  /// No description provided for @authSignUpIntro.
  ///
  /// In en, this message translates to:
  /// **'Create a Cyber Uday account to continue your digital safety journey.'**
  String get authSignUpIntro;

  /// No description provided for @authConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authConfirmPassword;

  /// No description provided for @authCreateAccountAction.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccountAction;

  /// No description provided for @authBackToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get authBackToSignIn;

  /// No description provided for @authPasswordLengthValidation.
  ///
  /// In en, this message translates to:
  /// **'Use a password with at least 6 characters.'**
  String get authPasswordLengthValidation;

  /// No description provided for @authPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get authPasswordMismatch;

  /// No description provided for @authErrorIncorrectCredentials.
  ///
  /// In en, this message translates to:
  /// **'Your email or password is incorrect.'**
  String get authErrorIncorrectCredentials;

  /// No description provided for @authErrorInvalidCredential.
  ///
  /// In en, this message translates to:
  /// **'Those sign-in details are invalid or expired.'**
  String get authErrorInvalidCredential;

  /// No description provided for @authErrorAccountDifferent.
  ///
  /// In en, this message translates to:
  /// **'This email is already linked to another sign-in method.'**
  String get authErrorAccountDifferent;

  /// No description provided for @authErrorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get authErrorInvalidEmail;

  /// No description provided for @authErrorEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'That email is already registered.'**
  String get authErrorEmailInUse;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Use a password with at least 6 characters.'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get authErrorNetwork;

  /// No description provided for @authErrorUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled. Contact support for help.'**
  String get authErrorUserDisabled;

  /// No description provided for @authErrorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a moment and try again.'**
  String get authErrorTooManyRequests;

  /// No description provided for @authErrorSecurityCheck.
  ///
  /// In en, this message translates to:
  /// **'The security check could not be completed. Try again.'**
  String get authErrorSecurityCheck;

  /// No description provided for @authErrorPopupBlocked.
  ///
  /// In en, this message translates to:
  /// **'Allow pop-ups for Google sign-in and try again.'**
  String get authErrorPopupBlocked;

  /// No description provided for @authErrorOperationDisabled.
  ///
  /// In en, this message translates to:
  /// **'This sign-in method is not available right now.'**
  String get authErrorOperationDisabled;

  /// No description provided for @authErrorGoogleCancelled.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in was cancelled.'**
  String get authErrorGoogleCancelled;

  /// No description provided for @authErrorGoogleFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not sign you in with Google right now.'**
  String get authErrorGoogleFailed;

  /// No description provided for @authErrorGoogleRedirecting.
  ///
  /// In en, this message translates to:
  /// **'Redirecting to Google sign-in...'**
  String get authErrorGoogleRedirecting;

  /// No description provided for @authErrorWebConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in is not available here right now. Please continue using your email and password.'**
  String get authErrorWebConfiguration;

  /// No description provided for @authAttentionTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not complete sign-in'**
  String get authAttentionTitle;

  /// No description provided for @authGoogleUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in unavailable'**
  String get authGoogleUnavailableTitle;

  /// No description provided for @authContinueEmail.
  ///
  /// In en, this message translates to:
  /// **'Continue with email'**
  String get authContinueEmail;

  /// No description provided for @authPopupBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Google window blocked'**
  String get authPopupBlockedTitle;

  /// No description provided for @authGoogleCancelledTitle.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in closed'**
  String get authGoogleCancelledTitle;

  /// No description provided for @authGoogleClosedHelp.
  ///
  /// In en, this message translates to:
  /// **'No sign-in was completed. Reopen Google sign-in when you are ready, or use email and password.'**
  String get authGoogleClosedHelp;

  /// No description provided for @authProviderConflictTitle.
  ///
  /// In en, this message translates to:
  /// **'Use your original sign-in method'**
  String get authProviderConflictTitle;

  /// No description provided for @authProviderConflictHelp.
  ///
  /// In en, this message translates to:
  /// **'This account uses a different sign-in method. Use the method you originally registered with, such as email and password.'**
  String get authProviderConflictHelp;

  /// No description provided for @authNetworkTitle.
  ///
  /// In en, this message translates to:
  /// **'Connection interrupted'**
  String get authNetworkTitle;

  /// No description provided for @authSecurityTitle.
  ///
  /// In en, this message translates to:
  /// **'Account security'**
  String get authSecurityTitle;

  /// No description provided for @authResetDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Password reset'**
  String get authResetDialogTitle;

  /// No description provided for @authResetDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'If an account uses that email, a reset link will be sent. Check your inbox and spam folder.'**
  String get authResetDialogMessage;

  /// No description provided for @betaCloudUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud saving unavailable'**
  String get betaCloudUnavailableTitle;

  /// No description provided for @reportExportFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'PDF export unavailable'**
  String get reportExportFailedTitle;

  /// No description provided for @authErrorSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not sign you in right now. Please try again.'**
  String get authErrorSignInFailed;

  /// No description provided for @authErrorSignUpFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not create your account right now. Please try again.'**
  String get authErrorSignUpFailed;

  /// No description provided for @authErrorResetFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not send the reset email right now. Please try again.'**
  String get authErrorResetFailed;

  /// No description provided for @authErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'We could not complete that request right now. Please try again.'**
  String get authErrorGeneric;

  /// No description provided for @authUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign-in is temporarily unavailable'**
  String get authUnavailableTitle;

  /// No description provided for @authUnavailableHelp.
  ///
  /// In en, this message translates to:
  /// **'Cyber Uday could not connect to its sign-in service. Check your connection and try again.'**
  String get authUnavailableHelp;

  /// No description provided for @authRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get authRetry;

  /// No description provided for @authSignUpBeforeContinue.
  ///
  /// In en, this message translates to:
  /// **'Before you continue'**
  String get authSignUpBeforeContinue;

  /// No description provided for @authSignUpNoteEmail.
  ///
  /// In en, this message translates to:
  /// **'Use an email address you can access.'**
  String get authSignUpNoteEmail;

  /// No description provided for @authSignUpNoteNext.
  ///
  /// In en, this message translates to:
  /// **'After creating your account, you can continue to Cyber Uday.'**
  String get authSignUpNoteNext;

  /// No description provided for @authDevAccessDashboard.
  ///
  /// In en, this message translates to:
  /// **'Access Dashboard'**
  String get authDevAccessDashboard;

  /// No description provided for @authDevPreview.
  ///
  /// In en, this message translates to:
  /// **'Development preview'**
  String get authDevPreview;

  /// No description provided for @authDemoTitle.
  ///
  /// In en, this message translates to:
  /// **'Development preview'**
  String get authDemoTitle;

  /// No description provided for @authDemoDescription.
  ///
  /// In en, this message translates to:
  /// **'This isolated preview uses sample data and is not a signed-in Firebase session.'**
  String get authDemoDescription;

  /// No description provided for @authDemoProtectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Protection status'**
  String get authDemoProtectionLabel;

  /// No description provided for @authDemoProtectionValue.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get authDemoProtectionValue;

  /// No description provided for @authDemoThreatLabel.
  ///
  /// In en, this message translates to:
  /// **'Threat checks'**
  String get authDemoThreatLabel;

  /// No description provided for @authDemoThreatValue.
  ///
  /// In en, this message translates to:
  /// **'3 sample results'**
  String get authDemoThreatValue;

  /// No description provided for @authDemoAlertsLabel.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get authDemoAlertsLabel;

  /// No description provided for @authDemoAlertsValue.
  ///
  /// In en, this message translates to:
  /// **'No active alerts'**
  String get authDemoAlertsValue;

  /// No description provided for @authDemoExit.
  ///
  /// In en, this message translates to:
  /// **'Exit preview'**
  String get authDemoExit;

  /// No description provided for @scannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Threat Scanner'**
  String get scannerTitle;

  /// No description provided for @scannerTagline.
  ///
  /// In en, this message translates to:
  /// **'Scan. Detect. Stay Safe.'**
  String get scannerTagline;

  /// No description provided for @scannerIntro.
  ///
  /// In en, this message translates to:
  /// **'Check suspicious links, files, apps, and screenshots.'**
  String get scannerIntro;

  /// No description provided for @scannerSharedIntro.
  ///
  /// In en, this message translates to:
  /// **'Review the item you shared before you open it.'**
  String get scannerSharedIntro;

  /// No description provided for @scannerWhatToCheck.
  ///
  /// In en, this message translates to:
  /// **'What would you like to check?'**
  String get scannerWhatToCheck;

  /// No description provided for @scannerInputHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose a file or paste a link or message.'**
  String get scannerInputHelp;

  /// No description provided for @scannerNothingOpened.
  ///
  /// In en, this message translates to:
  /// **'Nothing is installed or opened.'**
  String get scannerNothingOpened;

  /// No description provided for @scannerFileIntake.
  ///
  /// In en, this message translates to:
  /// **'FILE'**
  String get scannerFileIntake;

  /// No description provided for @scannerLinkTextIntake.
  ///
  /// In en, this message translates to:
  /// **'LINK OR MESSAGE'**
  String get scannerLinkTextIntake;

  /// No description provided for @scannerOr.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get scannerOr;

  /// No description provided for @scannerInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Paste a link or message'**
  String get scannerInputLabel;

  /// No description provided for @scannerInputHint.
  ///
  /// In en, this message translates to:
  /// **'https://example.com/... or a suspicious message'**
  String get scannerInputHint;

  /// No description provided for @scannerCheckSafely.
  ///
  /// In en, this message translates to:
  /// **'Check safely'**
  String get scannerCheckSafely;

  /// No description provided for @scannerChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get scannerChooseFile;

  /// No description provided for @scannerChooseFileHeading.
  ///
  /// In en, this message translates to:
  /// **'Choose a file to check'**
  String get scannerChooseFileHeading;

  /// No description provided for @scannerSupportedFileTypes.
  ///
  /// In en, this message translates to:
  /// **'PDF • APK • ZIP • Image • Document'**
  String get scannerSupportedFileTypes;

  /// No description provided for @scannerChooseFileSemantic.
  ///
  /// In en, this message translates to:
  /// **'Choose a suspicious file to check safely'**
  String get scannerChooseFileSemantic;

  /// No description provided for @scannerSelectedFile.
  ///
  /// In en, this message translates to:
  /// **'Selected file'**
  String get scannerSelectedFile;

  /// No description provided for @scannerFileType.
  ///
  /// In en, this message translates to:
  /// **'File type'**
  String get scannerFileType;

  /// No description provided for @scannerFileSize.
  ///
  /// In en, this message translates to:
  /// **'File size'**
  String get scannerFileSize;

  /// No description provided for @scannerChangeFile.
  ///
  /// In en, this message translates to:
  /// **'Change file'**
  String get scannerChangeFile;

  /// No description provided for @scannerInputUrl.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get scannerInputUrl;

  /// No description provided for @scannerInputText.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get scannerInputText;

  /// No description provided for @scannerInputImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get scannerInputImage;

  /// No description provided for @scannerInputPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get scannerInputPdf;

  /// No description provided for @scannerInputApk.
  ///
  /// In en, this message translates to:
  /// **'APK'**
  String get scannerInputApk;

  /// No description provided for @scannerInputZip.
  ///
  /// In en, this message translates to:
  /// **'ZIP'**
  String get scannerInputZip;

  /// No description provided for @scannerInputDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get scannerInputDocuments;

  /// No description provided for @scannerExamplesTitle.
  ///
  /// In en, this message translates to:
  /// **'Common things you can check'**
  String get scannerExamplesTitle;

  /// No description provided for @scannerExampleSuspiciousLink.
  ///
  /// In en, this message translates to:
  /// **'Suspicious link'**
  String get scannerExampleSuspiciousLink;

  /// No description provided for @scannerExampleUnknownApk.
  ///
  /// In en, this message translates to:
  /// **'Unknown APK'**
  String get scannerExampleUnknownApk;

  /// No description provided for @scannerExamplePdf.
  ///
  /// In en, this message translates to:
  /// **'PDF document'**
  String get scannerExamplePdf;

  /// No description provided for @scannerExampleScreenshot.
  ///
  /// In en, this message translates to:
  /// **'Screenshot'**
  String get scannerExampleScreenshot;

  /// No description provided for @scannerHowWorks.
  ///
  /// In en, this message translates to:
  /// **'How this check works'**
  String get scannerHowWorks;

  /// No description provided for @scannerHowWorksDescription.
  ///
  /// In en, this message translates to:
  /// **'Cyber Uday reviews the item without installing it or opening links for you.'**
  String get scannerHowWorksDescription;

  /// No description provided for @scannerInputRequired.
  ///
  /// In en, this message translates to:
  /// **'Paste a suspicious link or message first.'**
  String get scannerInputRequired;

  /// No description provided for @scannerFileChooserError.
  ///
  /// In en, this message translates to:
  /// **'Cyber Uday could not open the file chooser. Try again.'**
  String get scannerFileChooserError;

  /// No description provided for @scannerSignInToSave.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save this check or create a report.'**
  String get scannerSignInToSave;

  /// No description provided for @scannerReportSaved.
  ///
  /// In en, this message translates to:
  /// **'Your report was saved.'**
  String get scannerReportSaved;

  /// No description provided for @scannerResult.
  ///
  /// In en, this message translates to:
  /// **'RESULT'**
  String get scannerResult;

  /// No description provided for @scannerIncomplete.
  ///
  /// In en, this message translates to:
  /// **'INCOMPLETE'**
  String get scannerIncomplete;

  /// No description provided for @scannerIncompleteDescription.
  ///
  /// In en, this message translates to:
  /// **'There is not enough information for a reliable result. Keep treating this item with caution.'**
  String get scannerIncompleteDescription;

  /// No description provided for @scannerWhatThisMeans.
  ///
  /// In en, this message translates to:
  /// **'What this means'**
  String get scannerWhatThisMeans;

  /// No description provided for @scannerWhatToDoNow.
  ///
  /// In en, this message translates to:
  /// **'What to do now'**
  String get scannerWhatToDoNow;

  /// No description provided for @scannerViewTechnicalDetails.
  ///
  /// In en, this message translates to:
  /// **'View technical details'**
  String get scannerViewTechnicalDetails;

  /// No description provided for @scannerTechnicalDetails.
  ///
  /// In en, this message translates to:
  /// **'Technical details'**
  String get scannerTechnicalDetails;

  /// No description provided for @scannerAnalysisMethod.
  ///
  /// In en, this message translates to:
  /// **'Analysis method'**
  String get scannerAnalysisMethod;

  /// No description provided for @scannerDuration.
  ///
  /// In en, this message translates to:
  /// **'Time taken'**
  String get scannerDuration;

  /// No description provided for @scannerIndicators.
  ///
  /// In en, this message translates to:
  /// **'Details found'**
  String get scannerIndicators;

  /// No description provided for @scannerTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get scannerTryAgain;

  /// No description provided for @scannerSaveReport.
  ///
  /// In en, this message translates to:
  /// **'Save report'**
  String get scannerSaveReport;

  /// No description provided for @scannerWhyThisResult.
  ///
  /// In en, this message translates to:
  /// **'Why this result?'**
  String get scannerWhyThisResult;

  /// No description provided for @scannerClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get scannerClose;

  /// No description provided for @scannerUnderstood.
  ///
  /// In en, this message translates to:
  /// **'Understood'**
  String get scannerUnderstood;

  /// No description provided for @scannerRiskLow.
  ///
  /// In en, this message translates to:
  /// **'Low risk'**
  String get scannerRiskLow;

  /// No description provided for @scannerRiskCaution.
  ///
  /// In en, this message translates to:
  /// **'Use caution'**
  String get scannerRiskCaution;

  /// No description provided for @scannerRiskHigh.
  ///
  /// In en, this message translates to:
  /// **'High risk'**
  String get scannerRiskHigh;

  /// No description provided for @scannerRiskCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical risk'**
  String get scannerRiskCritical;

  /// No description provided for @scannerRiskUnknown.
  ///
  /// In en, this message translates to:
  /// **'More checking needed'**
  String get scannerRiskUnknown;

  /// No description provided for @scannerLowSummary.
  ///
  /// In en, this message translates to:
  /// **'No clear warning signs were found. This is not a guarantee that the item is safe.'**
  String get scannerLowSummary;

  /// No description provided for @scannerCautionSummary.
  ///
  /// In en, this message translates to:
  /// **'Some warning signs were found. Be careful before opening, replying, or sharing information.'**
  String get scannerCautionSummary;

  /// No description provided for @scannerHighSummary.
  ///
  /// In en, this message translates to:
  /// **'Strong warning signs were found. Do not open the item or share personal, banking, or OTP details.'**
  String get scannerHighSummary;

  /// No description provided for @scannerCriticalSummary.
  ///
  /// In en, this message translates to:
  /// **'This item appears highly dangerous. Do not open it, reply to it, or share any details.'**
  String get scannerCriticalSummary;

  /// No description provided for @scannerUnknownSummary.
  ///
  /// In en, this message translates to:
  /// **'Cyber Uday could not complete a reliable check. Treat this item with caution.'**
  String get scannerUnknownSummary;

  /// No description provided for @scannerLowRiskAction.
  ///
  /// In en, this message translates to:
  /// **'Verify the sender independently before you continue.'**
  String get scannerLowRiskAction;

  /// No description provided for @scannerCautionAction.
  ///
  /// In en, this message translates to:
  /// **'Do not share passwords, OTPs, or banking details. Verify the sender first.'**
  String get scannerCautionAction;

  /// No description provided for @scannerHighRiskAction.
  ///
  /// In en, this message translates to:
  /// **'Do not open the item. Verify the sender through a trusted contact method and report it if you need help.'**
  String get scannerHighRiskAction;

  /// No description provided for @scannerProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'CHECKING SAFELY'**
  String get scannerProgressTitle;

  /// No description provided for @scannerStageSecuringInput.
  ///
  /// In en, this message translates to:
  /// **'Preparing your item'**
  String get scannerStageSecuringInput;

  /// No description provided for @scannerStageIdentifyingType.
  ///
  /// In en, this message translates to:
  /// **'Checking the file or message type'**
  String get scannerStageIdentifyingType;

  /// No description provided for @scannerStageInspecting.
  ///
  /// In en, this message translates to:
  /// **'Looking for warning signs'**
  String get scannerStageInspecting;

  /// No description provided for @scannerStageChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking the available information'**
  String get scannerStageChecking;

  /// No description provided for @scannerStageCalculating.
  ///
  /// In en, this message translates to:
  /// **'Preparing a risk result'**
  String get scannerStageCalculating;

  /// No description provided for @scannerStagePreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing your result'**
  String get scannerStagePreparing;

  /// No description provided for @scannerProgressReassurance.
  ///
  /// In en, this message translates to:
  /// **'An incomplete check is never shown as safe.'**
  String get scannerProgressReassurance;

  /// No description provided for @scannerTypeImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get scannerTypeImage;

  /// No description provided for @scannerTypePdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get scannerTypePdf;

  /// No description provided for @scannerTypeDocument.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get scannerTypeDocument;

  /// No description provided for @scannerTypeLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get scannerTypeLink;

  /// No description provided for @scannerTypeMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get scannerTypeMessage;

  /// No description provided for @scannerTypeApk.
  ///
  /// In en, this message translates to:
  /// **'APK'**
  String get scannerTypeApk;

  /// No description provided for @scannerTypeArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get scannerTypeArchive;

  /// No description provided for @scannerTypeAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get scannerTypeAudio;

  /// No description provided for @scannerTypeVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get scannerTypeVideo;

  /// No description provided for @scannerTypeExecutable.
  ///
  /// In en, this message translates to:
  /// **'Executable file'**
  String get scannerTypeExecutable;

  /// No description provided for @scannerTypeScript.
  ///
  /// In en, this message translates to:
  /// **'Script file'**
  String get scannerTypeScript;

  /// No description provided for @scannerTypeUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Unsupported file'**
  String get scannerTypeUnsupported;

  /// No description provided for @shareNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get shareNotNow;

  /// No description provided for @shareHeading.
  ///
  /// In en, this message translates to:
  /// **'Let\'s check this before you open it.'**
  String get shareHeading;

  /// No description provided for @shareSelectedFromDevice.
  ///
  /// In en, this message translates to:
  /// **'Selected from device'**
  String get shareSelectedFromDevice;

  /// No description provided for @shareReceived.
  ///
  /// In en, this message translates to:
  /// **'Received from Share'**
  String get shareReceived;

  /// No description provided for @shareItemsReceived.
  ///
  /// In en, this message translates to:
  /// **'items received'**
  String get shareItemsReceived;

  /// No description provided for @shareItemReceived.
  ///
  /// In en, this message translates to:
  /// **'item received'**
  String get shareItemReceived;

  /// No description provided for @shareType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get shareType;

  /// No description provided for @shareFileUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Cyber Uday could not access this shared file. Please try sharing it again.'**
  String get shareFileUnavailable;

  /// No description provided for @shareCheckHelp.
  ///
  /// In en, this message translates to:
  /// **'This check does not open shared links or files automatically.'**
  String get shareCheckHelp;

  /// No description provided for @scannerRequestId.
  ///
  /// In en, this message translates to:
  /// **'Request ID'**
  String get scannerRequestId;

  /// No description provided for @scannerSha256.
  ///
  /// In en, this message translates to:
  /// **'SHA-256'**
  String get scannerSha256;

  /// No description provided for @scannerNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get scannerNotAvailable;

  /// No description provided for @portalGateway.
  ///
  /// In en, this message translates to:
  /// **'Portal Gateway'**
  String get portalGateway;

  /// No description provided for @portalChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose your Cyber Uday portal'**
  String get portalChoose;

  /// No description provided for @portalCitizen.
  ///
  /// In en, this message translates to:
  /// **'Citizen Portal'**
  String get portalCitizen;

  /// No description provided for @portalCitizenDescription.
  ///
  /// In en, this message translates to:
  /// **'Your safety tools, scans, and support.'**
  String get portalCitizenDescription;

  /// No description provided for @portalTeam.
  ///
  /// In en, this message translates to:
  /// **'Team Portal'**
  String get portalTeam;

  /// No description provided for @portalTeamDescription.
  ///
  /// In en, this message translates to:
  /// **'Explore a sample incident queue and team workspace.'**
  String get portalTeamDescription;

  /// No description provided for @portalCell.
  ///
  /// In en, this message translates to:
  /// **'Cyber Cell Collaboration'**
  String get portalCell;

  /// No description provided for @portalCellDescription.
  ///
  /// In en, this message translates to:
  /// **'Preview a proposed referral and case-review workspace.'**
  String get portalCellDescription;

  /// No description provided for @portalOpenCitizen.
  ///
  /// In en, this message translates to:
  /// **'Continue to Citizen Portal'**
  String get portalOpenCitizen;

  /// No description provided for @portalOpenDemo.
  ///
  /// In en, this message translates to:
  /// **'View demonstration'**
  String get portalOpenDemo;

  /// No description provided for @portalOpenProposal.
  ///
  /// In en, this message translates to:
  /// **'View proposal'**
  String get portalOpenProposal;

  /// No description provided for @portalDemo.
  ///
  /// In en, this message translates to:
  /// **'DEMO · SYNTHETIC DATA'**
  String get portalDemo;

  /// No description provided for @portalProposed.
  ///
  /// In en, this message translates to:
  /// **'PROPOSED · NOT CONNECTED'**
  String get portalProposed;

  /// No description provided for @portalRestriction.
  ///
  /// In en, this message translates to:
  /// **'Operational access is unavailable. Server-enforced authorization is required before staff or case actions can be enabled.'**
  String get portalRestriction;

  /// No description provided for @portalNoAffiliation.
  ///
  /// In en, this message translates to:
  /// **'Cyber Uday is not affiliated with a government agency. This proposal does not provide police access or official reporting.'**
  String get portalNoAffiliation;

  /// No description provided for @portalDemoNotice.
  ///
  /// In en, this message translates to:
  /// **'All records below are synthetic. No real incidents, assignments, referrals, or status changes are available.'**
  String get portalDemoNotice;

  /// No description provided for @portalBack.
  ///
  /// In en, this message translates to:
  /// **'Back to Portal Gateway'**
  String get portalBack;

  /// No description provided for @portalOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get portalOverview;

  /// No description provided for @portalQueue.
  ///
  /// In en, this message translates to:
  /// **'Incident queue'**
  String get portalQueue;

  /// No description provided for @portalActivity.
  ///
  /// In en, this message translates to:
  /// **'Team activity'**
  String get portalActivity;

  /// No description provided for @portalReferrals.
  ///
  /// In en, this message translates to:
  /// **'Referral queue'**
  String get portalReferrals;

  /// No description provided for @portalEvidence.
  ///
  /// In en, this message translates to:
  /// **'Evidence references'**
  String get portalEvidence;

  /// No description provided for @portalReview.
  ///
  /// In en, this message translates to:
  /// **'Case-review overview'**
  String get portalReview;

  /// No description provided for @portalRestricted.
  ///
  /// In en, this message translates to:
  /// **'Restricted operational access'**
  String get portalRestricted;

  /// No description provided for @portalSampleCount.
  ///
  /// In en, this message translates to:
  /// **'Sample records'**
  String get portalSampleCount;

  /// No description provided for @portalConnections.
  ///
  /// In en, this message translates to:
  /// **'Live connections'**
  String get portalConnections;

  /// No description provided for @portalPending.
  ///
  /// In en, this message translates to:
  /// **'Awaiting review'**
  String get portalPending;

  /// No description provided for @portalInReview.
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get portalInReview;

  /// No description provided for @portalUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get portalUnassigned;

  /// No description provided for @portalReviewer.
  ///
  /// In en, this message translates to:
  /// **'Demo reviewer A'**
  String get portalReviewer;

  /// No description provided for @portalPhishing.
  ///
  /// In en, this message translates to:
  /// **'Suspicious message'**
  String get portalPhishing;

  /// No description provided for @portalAccount.
  ///
  /// In en, this message translates to:
  /// **'Account access concern'**
  String get portalAccount;

  /// No description provided for @portalAssignment.
  ///
  /// In en, this message translates to:
  /// **'Assignment'**
  String get portalAssignment;

  /// No description provided for @portalStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get portalStatus;

  /// No description provided for @portalDetails.
  ///
  /// In en, this message translates to:
  /// **'View sample details'**
  String get portalDetails;

  /// No description provided for @portalAssign.
  ///
  /// In en, this message translates to:
  /// **'Assignment unavailable'**
  String get portalAssign;

  /// No description provided for @portalRefer.
  ///
  /// In en, this message translates to:
  /// **'Referral unavailable'**
  String get portalRefer;

  /// No description provided for @portalEvidenceNotice.
  ///
  /// In en, this message translates to:
  /// **'Reference labels only. No files, personal data, or external evidence links are stored or opened.'**
  String get portalEvidenceNotice;

  /// No description provided for @portalActivityFirst.
  ///
  /// In en, this message translates to:
  /// **'Sample incident added to the demonstration queue'**
  String get portalActivityFirst;

  /// No description provided for @portalActivitySecond.
  ///
  /// In en, this message translates to:
  /// **'Sample review shown for Demo reviewer A'**
  String get portalActivitySecond;

  /// No description provided for @portalClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get portalClose;

  /// No description provided for @portalTeamLogin.
  ///
  /// In en, this message translates to:
  /// **'Log in to Cyber Uday Team'**
  String get portalTeamLogin;

  /// No description provided for @portalCellLogin.
  ///
  /// In en, this message translates to:
  /// **'Log in to Cyber Cell'**
  String get portalCellLogin;

  /// No description provided for @portalBackCitizen.
  ///
  /// In en, this message translates to:
  /// **'Back to Cyber Uday'**
  String get portalBackCitizen;

  /// No description provided for @portalSignedInRestricted.
  ///
  /// In en, this message translates to:
  /// **'You are signed in, but team and collaboration access is unavailable until server-side role verification is connected. No protected data or actions are available.'**
  String get portalSignedInRestricted;

  /// No description provided for @teamWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Cyber Uday Team Workspace'**
  String get teamWorkspace;

  /// No description provided for @teamIdentity.
  ///
  /// In en, this message translates to:
  /// **'Team Analyst — Demo'**
  String get teamIdentity;

  /// No description provided for @teamDemoContinue.
  ///
  /// In en, this message translates to:
  /// **'Login as Demo Team Analyst'**
  String get teamDemoContinue;

  /// No description provided for @teamDemoMode.
  ///
  /// In en, this message translates to:
  /// **'DEMO MODE'**
  String get teamDemoMode;

  /// No description provided for @teamDemoNotice.
  ///
  /// In en, this message translates to:
  /// **'Local demonstration · synthetic data only · nothing is sent or saved remotely.'**
  String get teamDemoNotice;

  /// No description provided for @teamMyAssignments.
  ///
  /// In en, this message translates to:
  /// **'My assignments'**
  String get teamMyAssignments;

  /// No description provided for @teamAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get teamAnalytics;

  /// No description provided for @teamMembers.
  ///
  /// In en, this message translates to:
  /// **'Team members'**
  String get teamMembers;

  /// No description provided for @teamSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out of demo'**
  String get teamSignOut;

  /// No description provided for @teamReset.
  ///
  /// In en, this message translates to:
  /// **'Restore demo data'**
  String get teamReset;

  /// No description provided for @teamResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Discard local changes and restore the original synthetic cases?'**
  String get teamResetConfirm;

  /// No description provided for @teamTotal.
  ///
  /// In en, this message translates to:
  /// **'Demo incidents'**
  String get teamTotal;

  /// No description provided for @teamTriage.
  ///
  /// In en, this message translates to:
  /// **'Awaiting triage'**
  String get teamTriage;

  /// No description provided for @teamReview.
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get teamReview;

  /// No description provided for @teamHighPriority.
  ///
  /// In en, this message translates to:
  /// **'High-priority cases'**
  String get teamHighPriority;

  /// No description provided for @teamAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned cases'**
  String get teamAssigned;

  /// No description provided for @teamResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved in demo'**
  String get teamResolved;

  /// No description provided for @teamRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get teamRecent;

  /// No description provided for @teamCategories.
  ///
  /// In en, this message translates to:
  /// **'Incident categories'**
  String get teamCategories;

  /// No description provided for @teamWorkload.
  ///
  /// In en, this message translates to:
  /// **'Analyst workload'**
  String get teamWorkload;

  /// No description provided for @teamSearch.
  ///
  /// In en, this message translates to:
  /// **'Search demo ID or title'**
  String get teamSearch;

  /// No description provided for @teamAny.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get teamAny;

  /// No description provided for @teamSeverity.
  ///
  /// In en, this message translates to:
  /// **'Analysis severity'**
  String get teamSeverity;

  /// No description provided for @teamPriority.
  ///
  /// In en, this message translates to:
  /// **'Operational priority'**
  String get teamPriority;

  /// No description provided for @teamNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get teamNewest;

  /// No description provided for @teamOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get teamOldest;

  /// No description provided for @teamPrioritySort.
  ///
  /// In en, this message translates to:
  /// **'Priority first'**
  String get teamPrioritySort;

  /// No description provided for @teamEmpty.
  ///
  /// In en, this message translates to:
  /// **'No demo cases match these filters.'**
  String get teamEmpty;

  /// No description provided for @teamBackQueue.
  ///
  /// In en, this message translates to:
  /// **'Back to incident queue'**
  String get teamBackQueue;

  /// No description provided for @teamAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Analysis outcome'**
  String get teamAnalysis;

  /// No description provided for @teamCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get teamCreated;

  /// No description provided for @teamUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get teamUpdated;

  /// No description provided for @teamUncertainty.
  ///
  /// In en, this message translates to:
  /// **'An incomplete or unknown analysis is not a safe result. Case status does not change the analysis verdict.'**
  String get teamUncertainty;

  /// No description provided for @teamSyntheticAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Synthetic analysis snapshot; no new scan or reputation lookup has run.'**
  String get teamSyntheticAnalysis;

  /// No description provided for @teamApply.
  ///
  /// In en, this message translates to:
  /// **'Apply demo changes'**
  String get teamApply;

  /// No description provided for @teamMoreInfo.
  ///
  /// In en, this message translates to:
  /// **'Require more information'**
  String get teamMoreInfo;

  /// No description provided for @teamEscalate.
  ///
  /// In en, this message translates to:
  /// **'Simulate internal escalation'**
  String get teamEscalate;

  /// No description provided for @teamNotTransmitted.
  ///
  /// In en, this message translates to:
  /// **'Simulation only — not transmitted. No Cyber Cell referral or official report is created.'**
  String get teamNotTransmitted;

  /// No description provided for @teamNotes.
  ///
  /// In en, this message translates to:
  /// **'Local demonstration notes'**
  String get teamNotes;

  /// No description provided for @teamNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Synthetic notes only. Do not enter personal data or secrets.'**
  String get teamNoteHint;

  /// No description provided for @teamAddNote.
  ///
  /// In en, this message translates to:
  /// **'Add demo note'**
  String get teamAddNote;

  /// No description provided for @teamInvalidNote.
  ///
  /// In en, this message translates to:
  /// **'Use 1–280 characters of synthetic text, without contact details, links, numbers or secrets.'**
  String get teamInvalidNote;

  /// No description provided for @teamInvalidTransition.
  ///
  /// In en, this message translates to:
  /// **'That transition is unavailable. Start review with an assigned analyst before requesting information or resolving.'**
  String get teamInvalidTransition;

  /// No description provided for @teamSaved.
  ///
  /// In en, this message translates to:
  /// **'Demo updated locally.'**
  String get teamSaved;

  /// No description provided for @teamUnchanged.
  ///
  /// In en, this message translates to:
  /// **'No demo changes to apply.'**
  String get teamUnchanged;

  /// No description provided for @teamUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Demo session unavailable. Return to Team Login.'**
  String get teamUnavailable;

  /// No description provided for @teamNotifications.
  ///
  /// In en, this message translates to:
  /// **'Demo notifications'**
  String get teamNotifications;

  /// No description provided for @teamNoActivity.
  ///
  /// In en, this message translates to:
  /// **'No local activity to show.'**
  String get teamNoActivity;

  /// No description provided for @teamRoleNotice.
  ///
  /// In en, this message translates to:
  /// **'Role labels are demonstrations, not server-granted permissions. Real staff access remains unavailable.'**
  String get teamRoleNotice;

  /// No description provided for @teamAnalyst.
  ///
  /// In en, this message translates to:
  /// **'Demo Analyst A'**
  String get teamAnalyst;

  /// No description provided for @teamLead.
  ///
  /// In en, this message translates to:
  /// **'Demo Lead B'**
  String get teamLead;

  /// No description provided for @teamAdmin.
  ///
  /// In en, this message translates to:
  /// **'Demo Administrator C'**
  String get teamAdmin;

  /// No description provided for @teamRoleAnalyst.
  ///
  /// In en, this message translates to:
  /// **'Team Analyst'**
  String get teamRoleAnalyst;

  /// No description provided for @teamRoleLead.
  ///
  /// In en, this message translates to:
  /// **'Team Lead'**
  String get teamRoleLead;

  /// No description provided for @teamRoleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Authorized Administrator (proposed)'**
  String get teamRoleAdmin;

  /// No description provided for @teamAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available · demo'**
  String get teamAvailable;

  /// No description provided for @teamRoutine.
  ///
  /// In en, this message translates to:
  /// **'Routine'**
  String get teamRoutine;

  /// No description provided for @teamPriorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get teamPriorityHigh;

  /// No description provided for @teamUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get teamUrgent;

  /// No description provided for @teamNeedsInfo.
  ///
  /// In en, this message translates to:
  /// **'More information needed'**
  String get teamNeedsInfo;

  /// No description provided for @teamComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get teamComplete;

  /// No description provided for @teamPartial.
  ///
  /// In en, this message translates to:
  /// **'Partial'**
  String get teamPartial;

  /// No description provided for @teamUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get teamUnknown;

  /// No description provided for @teamError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get teamError;

  /// No description provided for @teamTimeout.
  ///
  /// In en, this message translates to:
  /// **'Timeout'**
  String get teamTimeout;

  /// No description provided for @teamNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Not configured'**
  String get teamNotConfigured;

  /// No description provided for @teamLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get teamLow;

  /// No description provided for @teamMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get teamMedium;

  /// No description provided for @teamCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get teamCritical;

  /// No description provided for @teamFinancial.
  ///
  /// In en, this message translates to:
  /// **'Financial'**
  String get teamFinancial;

  /// No description provided for @teamPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal / social'**
  String get teamPersonal;

  /// No description provided for @teamTechnical.
  ///
  /// In en, this message translates to:
  /// **'Technical'**
  String get teamTechnical;

  /// No description provided for @teamPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get teamPrivacy;

  /// No description provided for @teamOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get teamOther;

  /// No description provided for @teamManualSource.
  ///
  /// In en, this message translates to:
  /// **'Synthetic manual report'**
  String get teamManualSource;

  /// No description provided for @teamCasePayment.
  ///
  /// In en, this message translates to:
  /// **'Suspicious payment message'**
  String get teamCasePayment;

  /// No description provided for @teamCaseAccount.
  ///
  /// In en, this message translates to:
  /// **'Account access concern'**
  String get teamCaseAccount;

  /// No description provided for @teamCaseDocument.
  ///
  /// In en, this message translates to:
  /// **'Unverified document attachment'**
  String get teamCaseDocument;

  /// No description provided for @teamCaseApplication.
  ///
  /// In en, this message translates to:
  /// **'Unknown application package'**
  String get teamCaseApplication;

  /// No description provided for @teamCasePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Possible data exposure'**
  String get teamCasePrivacy;

  /// No description provided for @teamCaseLink.
  ///
  /// In en, this message translates to:
  /// **'Link awaiting additional checks'**
  String get teamCaseLink;

  /// No description provided for @teamCaseImpersonation.
  ///
  /// In en, this message translates to:
  /// **'Impersonation concern'**
  String get teamCaseImpersonation;

  /// No description provided for @teamEventCreated.
  ///
  /// In en, this message translates to:
  /// **'Synthetic incident loaded'**
  String get teamEventCreated;

  /// No description provided for @teamEventWorkflow.
  ///
  /// In en, this message translates to:
  /// **'Demo assignment / workflow updated'**
  String get teamEventWorkflow;

  /// No description provided for @teamEventNote.
  ///
  /// In en, this message translates to:
  /// **'Local demo note added'**
  String get teamEventNote;

  /// No description provided for @teamEventEscalation.
  ///
  /// In en, this message translates to:
  /// **'Internal escalation simulated'**
  String get teamEventEscalation;

  /// No description provided for @teamStatusDistribution.
  ///
  /// In en, this message translates to:
  /// **'Case status distribution'**
  String get teamStatusDistribution;

  /// No description provided for @teamSeverityDistribution.
  ///
  /// In en, this message translates to:
  /// **'Analysis severity distribution'**
  String get teamSeverityDistribution;

  /// No description provided for @teamOpenCase.
  ///
  /// In en, this message translates to:
  /// **'Open demo case'**
  String get teamOpenCase;

  /// No description provided for @teamResetAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get teamResetAction;

  /// No description provided for @teamDemoCaption.
  ///
  /// In en, this message translates to:
  /// **'Developer demonstration — synthetic data only.'**
  String get teamDemoCaption;

  /// No description provided for @teamDemoRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refreshing clears the demo session. Use the demo login button to enter again.'**
  String get teamDemoRefresh;

  /// No description provided for @teamStaffRestricted.
  ///
  /// In en, this message translates to:
  /// **'Real staff access — unavailable'**
  String get teamStaffRestricted;

  /// No description provided for @phoneContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue with mobile number'**
  String get phoneContinue;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get phoneNumber;

  /// No description provided for @phoneCountry.
  ///
  /// In en, this message translates to:
  /// **'Country code'**
  String get phoneCountry;

  /// No description provided for @phonePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Firebase processes your phone number for authentication and abuse prevention.'**
  String get phonePrivacy;

  /// No description provided for @phoneLocal.
  ///
  /// In en, this message translates to:
  /// **'Local test only. The Firebase emulator generates the code; no SMS is sent.'**
  String get phoneLocal;

  /// No description provided for @phoneConsent.
  ///
  /// In en, this message translates to:
  /// **'I agree to verify this number by SMS.'**
  String get phoneConsent;

  /// No description provided for @phoneSend.
  ///
  /// In en, this message translates to:
  /// **'Send verification code'**
  String get phoneSend;

  /// No description provided for @phoneInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid mobile number for the selected country.'**
  String get phoneInvalidNumber;

  /// No description provided for @phoneEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter verification code'**
  String get phoneEnterCode;

  /// No description provided for @phoneCodeSent.
  ///
  /// In en, this message translates to:
  /// **'Verification code requested for'**
  String get phoneCodeSent;

  /// No description provided for @phoneCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Six-digit code'**
  String get phoneCodeLabel;

  /// No description provided for @phoneCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter all six digits.'**
  String get phoneCodeRequired;

  /// No description provided for @phoneVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify and continue'**
  String get phoneVerify;

  /// No description provided for @phoneResend.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get phoneResend;

  /// No description provided for @phoneRetryIn.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds}s'**
  String phoneRetryIn(int seconds);

  /// No description provided for @phoneChange.
  ///
  /// In en, this message translates to:
  /// **'Change mobile number'**
  String get phoneChange;

  /// No description provided for @phoneAdd.
  ///
  /// In en, this message translates to:
  /// **'Add and verify mobile number'**
  String get phoneAdd;

  /// No description provided for @phoneProvider.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get phoneProvider;

  /// No description provided for @phoneVerifiedLabel.
  ///
  /// In en, this message translates to:
  /// **'Verified mobile number'**
  String get phoneVerifiedLabel;

  /// No description provided for @phoneWorking.
  ///
  /// In en, this message translates to:
  /// **'Verification in progress'**
  String get phoneWorking;

  /// No description provided for @phoneErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Mobile verification could not continue'**
  String get phoneErrorTitle;

  /// No description provided for @phoneInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'That code is incorrect. Enter the latest code and try again.'**
  String get phoneInvalidCode;

  /// No description provided for @phoneExpired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired. Request a new one and try again.'**
  String get phoneExpired;

  /// No description provided for @phoneRateLimit.
  ///
  /// In en, this message translates to:
  /// **'Too many requests or the SMS limit was reached. Wait and try again later, or use another sign-in method.'**
  String get phoneRateLimit;

  /// No description provided for @phoneUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Mobile sign-in is not available here. Use another sign-in method.'**
  String get phoneUnavailable;

  /// No description provided for @phoneAppCheck.
  ///
  /// In en, this message translates to:
  /// **'Firebase could not verify this app or browser. Retry in a supported browser or use another sign-in method.'**
  String get phoneAppCheck;

  /// No description provided for @phoneConflict.
  ///
  /// In en, this message translates to:
  /// **'That number cannot be linked to this account. No accounts were merged. Try a different number.'**
  String get phoneConflict;

  /// No description provided for @phoneRecentLogin.
  ///
  /// In en, this message translates to:
  /// **'Sign out and sign in again with your existing method before changing this account.'**
  String get phoneRecentLogin;

  /// No description provided for @phoneAlreadyLinked.
  ///
  /// In en, this message translates to:
  /// **'This number is already verified on your account.'**
  String get phoneAlreadyLinked;

  /// No description provided for @phoneGenericError.
  ///
  /// In en, this message translates to:
  /// **'We could not verify the number. Please try again or use another sign-in method.'**
  String get phoneGenericError;

  /// No description provided for @deviceReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Installed app review'**
  String get deviceReviewTitle;

  /// No description provided for @deviceReviewScope.
  ///
  /// In en, this message translates to:
  /// **'Review launcher apps Android makes visible. Hidden, work-profile, or non-launchable apps may be missing. This is not a malware scan.'**
  String get deviceReviewScope;

  /// No description provided for @deviceReviewPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Cyber Uday reads app names, icons, install details and permission status to help you review app access. Results stay on this device during the review. No inventory is uploaded; messages, photos, contacts and sensor contents are not read.'**
  String get deviceReviewPrivacy;

  /// No description provided for @deviceReviewConsent.
  ///
  /// In en, this message translates to:
  /// **'Allow this local review of visible apps.'**
  String get deviceReviewConsent;

  /// No description provided for @deviceReviewStart.
  ///
  /// In en, this message translates to:
  /// **'Start security review'**
  String get deviceReviewStart;

  /// No description provided for @deviceReviewFinding.
  ///
  /// In en, this message translates to:
  /// **'Finding visible apps…'**
  String get deviceReviewFinding;

  /// No description provided for @deviceReviewProgress.
  ///
  /// In en, this message translates to:
  /// **'Checked {done} of {total} visible apps'**
  String deviceReviewProgress(int done, int total);

  /// No description provided for @deviceReviewInspected.
  ///
  /// In en, this message translates to:
  /// **'Apps inspected: {count}'**
  String deviceReviewInspected(int count);

  /// No description provided for @deviceReviewSkipped.
  ///
  /// In en, this message translates to:
  /// **'Visible apps that could not be inspected: {count}'**
  String deviceReviewSkipped(int count);

  /// No description provided for @deviceReviewCapped.
  ///
  /// In en, this message translates to:
  /// **'This review was limited to the first 500 visible apps.'**
  String get deviceReviewCapped;

  /// No description provided for @deviceReviewFailed.
  ///
  /// In en, this message translates to:
  /// **'Android could not complete this review. No results were kept.'**
  String get deviceReviewFailed;

  /// No description provided for @deviceReviewAgain.
  ///
  /// In en, this message translates to:
  /// **'Start a new review'**
  String get deviceReviewAgain;

  /// No description provided for @deviceReviewSearch.
  ///
  /// In en, this message translates to:
  /// **'Search by name or package'**
  String get deviceReviewSearch;

  /// No description provided for @deviceReviewFilter.
  ///
  /// In en, this message translates to:
  /// **'Permission status'**
  String get deviceReviewFilter;

  /// No description provided for @deviceReviewFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All apps'**
  String get deviceReviewFilterAll;

  /// No description provided for @deviceReviewGranted.
  ///
  /// In en, this message translates to:
  /// **'Granted'**
  String get deviceReviewGranted;

  /// No description provided for @deviceReviewNotGranted.
  ///
  /// In en, this message translates to:
  /// **'Not granted'**
  String get deviceReviewNotGranted;

  /// No description provided for @deviceReviewUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get deviceReviewUnknown;

  /// No description provided for @deviceReviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'No visible apps could be inspected.'**
  String get deviceReviewEmpty;

  /// No description provided for @deviceReviewNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No apps match this search and filter.'**
  String get deviceReviewNoMatch;

  /// No description provided for @deviceReviewDetails.
  ///
  /// In en, this message translates to:
  /// **'App details'**
  String get deviceReviewDetails;

  /// No description provided for @deviceReviewVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get deviceReviewVersion;

  /// No description provided for @deviceReviewKind.
  ///
  /// In en, this message translates to:
  /// **'App type'**
  String get deviceReviewKind;

  /// No description provided for @deviceReviewSystem.
  ///
  /// In en, this message translates to:
  /// **'System app'**
  String get deviceReviewSystem;

  /// No description provided for @deviceReviewUser.
  ///
  /// In en, this message translates to:
  /// **'User-installed app'**
  String get deviceReviewUser;

  /// No description provided for @deviceReviewInstaller.
  ///
  /// In en, this message translates to:
  /// **'Installer package'**
  String get deviceReviewInstaller;

  /// No description provided for @deviceReviewInstalled.
  ///
  /// In en, this message translates to:
  /// **'First installed'**
  String get deviceReviewInstalled;

  /// No description provided for @deviceReviewUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated'**
  String get deviceReviewUpdated;

  /// No description provided for @deviceReviewManage.
  ///
  /// In en, this message translates to:
  /// **'Manage permissions in Android Settings'**
  String get deviceReviewManage;

  /// No description provided for @deviceReviewSettingsFailed.
  ///
  /// In en, this message translates to:
  /// **'App settings could not be opened. Find this app in Android Settings → Apps.'**
  String get deviceReviewSettingsFailed;

  /// No description provided for @deviceReviewRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested permissions'**
  String get deviceReviewRequested;

  /// No description provided for @deviceReviewGrantNote.
  ///
  /// In en, this message translates to:
  /// **'Grant status is what Android reported during this review. A permission grant does not mean the app used it. Start a new review after making changes.'**
  String get deviceReviewGrantNote;

  /// No description provided for @deviceReviewNoPermissions.
  ///
  /// In en, this message translates to:
  /// **'Android reported no requested permissions.'**
  String get deviceReviewNoPermissions;

  /// No description provided for @deviceReviewUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Installed-app review is available only in the Android app. You can still open Threat Scanner to check supported files, links, or messages.'**
  String get deviceReviewUnavailable;

  /// No description provided for @rewardTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety challenges'**
  String get rewardTitle;

  /// No description provided for @rewardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Study a safety skill, try it in your own settings, and test what you learned.'**
  String get rewardSubtitle;

  /// No description provided for @rewardLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading coins…'**
  String get rewardLoading;

  /// No description provided for @rewardWalletUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your local coin balance could not be loaded.'**
  String get rewardWalletUnavailable;

  /// No description provided for @rewardBalance.
  ///
  /// In en, this message translates to:
  /// **'{count} coins'**
  String rewardBalance(int count);

  /// No description provided for @rewardProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} challenges complete'**
  String rewardProgress(int done, int total);

  /// No description provided for @rewardLocal.
  ///
  /// In en, this message translates to:
  /// **'Coins are saved for this account on this device only.'**
  String get rewardLocal;

  /// No description provided for @rewardGuest.
  ///
  /// In en, this message translates to:
  /// **'Practice mode: coins reset when this session ends.'**
  String get rewardGuest;

  /// No description provided for @rewardCashUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Learning coins have no cash value. Cash conversion and withdrawals are not available.'**
  String get rewardCashUnavailable;

  /// No description provided for @rewardSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'You passed, but your coins could not be saved on this device.'**
  String get rewardSaveFailed;

  /// No description provided for @rewardRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get rewardRetry;

  /// No description provided for @rewardAgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your age group'**
  String get rewardAgeTitle;

  /// No description provided for @rewardAgePrivacy.
  ///
  /// In en, this message translates to:
  /// **'This only changes the practice examples. No birth date is collected and your choice is not saved.'**
  String get rewardAgePrivacy;

  /// No description provided for @rewardAgeChild.
  ///
  /// In en, this message translates to:
  /// **'Under 13'**
  String get rewardAgeChild;

  /// No description provided for @rewardAgeTeen.
  ///
  /// In en, this message translates to:
  /// **'13–17'**
  String get rewardAgeTeen;

  /// No description provided for @rewardAgeAdult.
  ///
  /// In en, this message translates to:
  /// **'18 and over'**
  String get rewardAgeAdult;

  /// No description provided for @rewardChallengeList.
  ///
  /// In en, this message translates to:
  /// **'Challenge library'**
  String get rewardChallengeList;

  /// No description provided for @rewardPickAge.
  ///
  /// In en, this message translates to:
  /// **'Choose an age group to see your challenges.'**
  String get rewardPickAge;

  /// No description provided for @rewardQuickPractice.
  ///
  /// In en, this message translates to:
  /// **'Quick practice · This session only'**
  String get rewardQuickPractice;

  /// No description provided for @rewardCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get rewardCompleted;

  /// No description provided for @rewardReviewChallenge.
  ///
  /// In en, this message translates to:
  /// **'Review challenge'**
  String get rewardReviewChallenge;

  /// No description provided for @rewardOpenChallenge.
  ///
  /// In en, this message translates to:
  /// **'Open challenge'**
  String get rewardOpenChallenge;

  /// No description provided for @rewardStudy.
  ///
  /// In en, this message translates to:
  /// **'Study the skill'**
  String get rewardStudy;

  /// No description provided for @rewardPractice.
  ///
  /// In en, this message translates to:
  /// **'Try it yourself'**
  String get rewardPractice;

  /// No description provided for @rewardPracticed.
  ///
  /// In en, this message translates to:
  /// **'I tried this step'**
  String get rewardPracticed;

  /// No description provided for @rewardPracticeNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Optional and self-reported. Never share a password or code here.'**
  String get rewardPracticeNotVerified;

  /// No description provided for @rewardStartAssessment.
  ///
  /// In en, this message translates to:
  /// **'Start assessment'**
  String get rewardStartAssessment;

  /// No description provided for @rewardQuestionProgress.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String rewardQuestionProgress(int current, int total);

  /// No description provided for @rewardCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get rewardCorrect;

  /// No description provided for @rewardIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Not quite. Read the explanation and try a different answer.'**
  String get rewardIncorrect;

  /// No description provided for @rewardFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish challenge'**
  String get rewardFinish;

  /// No description provided for @rewardCheckAnswer.
  ///
  /// In en, this message translates to:
  /// **'Check answer'**
  String get rewardCheckAnswer;

  /// No description provided for @rewardTwoFactor.
  ///
  /// In en, this message translates to:
  /// **'Turn on two-factor authentication'**
  String get rewardTwoFactor;

  /// No description provided for @rewardTwoFactorGuide.
  ///
  /// In en, this message translates to:
  /// **'Two-factor authentication (2FA) adds a second check after your password. Use a passkey, security key, or authenticator app if supported. Never send a one-time code to anyone claiming to be support.'**
  String get rewardTwoFactorGuide;

  /// No description provided for @rewardTwoFactorPractice.
  ///
  /// In en, this message translates to:
  /// **'Open the official app or site directly. Go to account security, look for two-step verification, and follow its setup. Store recovery codes privately. Cyber Uday cannot check your settings.'**
  String get rewardTwoFactorPractice;

  /// No description provided for @rewardTwoFactorChildPractice.
  ///
  /// In en, this message translates to:
  /// **'Ask a trusted adult to show you two-step verification in an official app. Do not share or change account settings on your own.'**
  String get rewardTwoFactorChildPractice;

  /// No description provided for @rewardTwoFactorChildScenario.
  ///
  /// In en, this message translates to:
  /// **'Someone in a game says they need your sign-in code to give you a prize. What do you do?'**
  String get rewardTwoFactorChildScenario;

  /// No description provided for @rewardTwoFactorTeenScenario.
  ///
  /// In en, this message translates to:
  /// **'A message on a class chat claims to be tech support and asks for your sign-in code. What do you do?'**
  String get rewardTwoFactorTeenScenario;

  /// No description provided for @rewardTwoFactorAdultScenario.
  ///
  /// In en, this message translates to:
  /// **'A caller claiming to be from your bank asks for a verification code to stop a payment. What do you do?'**
  String get rewardTwoFactorAdultScenario;

  /// No description provided for @rewardShareCode.
  ///
  /// In en, this message translates to:
  /// **'Give them the code'**
  String get rewardShareCode;

  /// No description provided for @rewardKeepCode.
  ///
  /// In en, this message translates to:
  /// **'Keep the code private and verify separately'**
  String get rewardKeepCode;

  /// No description provided for @rewardReplyWithPassword.
  ///
  /// In en, this message translates to:
  /// **'Send your password instead'**
  String get rewardReplyWithPassword;

  /// No description provided for @rewardCodeExplanation.
  ///
  /// In en, this message translates to:
  /// **'A code can approve a sign-in or another sensitive action. Do not share it. Get help from a trusted adult or use the service’s official app or support channel.'**
  String get rewardCodeExplanation;

  /// No description provided for @rewardRecoveryQuestion.
  ///
  /// In en, this message translates to:
  /// **'Where should you keep account recovery codes?'**
  String get rewardRecoveryQuestion;

  /// No description provided for @rewardPublicCodes.
  ///
  /// In en, this message translates to:
  /// **'In a public post'**
  String get rewardPublicCodes;

  /// No description provided for @rewardInboxCodes.
  ///
  /// In en, this message translates to:
  /// **'In a group chat'**
  String get rewardInboxCodes;

  /// No description provided for @rewardPrivateCodes.
  ///
  /// In en, this message translates to:
  /// **'In a private, secure place you can access'**
  String get rewardPrivateCodes;

  /// No description provided for @rewardRecoveryExplanation.
  ///
  /// In en, this message translates to:
  /// **'Recovery codes may unlock your account. Protect them separately so you can still sign in if you lose your usual second factor.'**
  String get rewardRecoveryExplanation;

  /// No description provided for @rewardPhishing.
  ///
  /// In en, this message translates to:
  /// **'Spot a phishing message'**
  String get rewardPhishing;

  /// No description provided for @rewardPhishingGuide.
  ///
  /// In en, this message translates to:
  /// **'A familiar logo or sender name is not proof. Scammers often create urgency and ask for private information. Verify requests using a trusted app or address you know, not a link from the message.'**
  String get rewardPhishingGuide;

  /// No description provided for @rewardPhishingPractice.
  ///
  /// In en, this message translates to:
  /// **'Think of a service you use. Identify its official app or saved address so you can find it without relying on a message link.'**
  String get rewardPhishingPractice;

  /// No description provided for @rewardPhishingChildScenario.
  ///
  /// In en, this message translates to:
  /// **'A game chat promises free items if you sign in through a link today. What should you do first?'**
  String get rewardPhishingChildScenario;

  /// No description provided for @rewardPhishingTeenScenario.
  ///
  /// In en, this message translates to:
  /// **'A school message says your student account will expire today unless you sign in through its link. What should you do first?'**
  String get rewardPhishingTeenScenario;

  /// No description provided for @rewardPhishingAdultScenario.
  ///
  /// In en, this message translates to:
  /// **'A delivery text asks you to pay a small fee through its link or lose your package. What should you do first?'**
  String get rewardPhishingAdultScenario;

  /// No description provided for @rewardDirectCheck.
  ///
  /// In en, this message translates to:
  /// **'Open the official app or website yourself'**
  String get rewardDirectCheck;

  /// No description provided for @rewardClickMessage.
  ///
  /// In en, this message translates to:
  /// **'Open the message link to check'**
  String get rewardClickMessage;

  /// No description provided for @rewardForwardMessage.
  ///
  /// In en, this message translates to:
  /// **'Forward the link to a group'**
  String get rewardForwardMessage;

  /// No description provided for @rewardDirectExplanation.
  ///
  /// In en, this message translates to:
  /// **'Checking independently avoids entering private information on a lookalike site. If you are unsure, ask someone you trust before acting.'**
  String get rewardDirectExplanation;

  /// No description provided for @rewardScamClue.
  ///
  /// In en, this message translates to:
  /// **'Which detail is a warning sign, rather than proof on its own?'**
  String get rewardScamClue;

  /// No description provided for @rewardClueLogo.
  ///
  /// In en, this message translates to:
  /// **'A familiar logo'**
  String get rewardClueLogo;

  /// No description provided for @rewardClueUrgency.
  ///
  /// In en, this message translates to:
  /// **'Pressure to act immediately and keep it secret'**
  String get rewardClueUrgency;

  /// No description provided for @rewardClueGreeting.
  ///
  /// In en, this message translates to:
  /// **'A polite greeting'**
  String get rewardClueGreeting;

  /// No description provided for @rewardClueExplanation.
  ///
  /// In en, this message translates to:
  /// **'Urgency and secrecy make it harder to stop and verify. Pause and contact the service separately before taking action.'**
  String get rewardClueExplanation;

  /// No description provided for @rewardPasswords.
  ///
  /// In en, this message translates to:
  /// **'Build stronger password habits'**
  String get rewardPasswords;

  /// No description provided for @rewardPasswordsGuide.
  ///
  /// In en, this message translates to:
  /// **'Use a long, unique password for each account. A trusted password manager can create and store them so a breach on one site does not expose the same password everywhere.'**
  String get rewardPasswordsGuide;

  /// No description provided for @rewardPasswordsPractice.
  ///
  /// In en, this message translates to:
  /// **'Pick one account with a reused password. Go to its official security settings and replace it with a unique password. Do not type it here.'**
  String get rewardPasswordsPractice;

  /// No description provided for @rewardPasswordsChildPractice.
  ///
  /// In en, this message translates to:
  /// **'Ask a trusted adult how you can keep your own accounts separate. Do not show your password to this app or change a shared account on your own.'**
  String get rewardPasswordsChildPractice;

  /// No description provided for @rewardPasswordsChildScenario.
  ///
  /// In en, this message translates to:
  /// **'You are setting up a new game account. Which password should you choose?'**
  String get rewardPasswordsChildScenario;

  /// No description provided for @rewardPasswordsTeenScenario.
  ///
  /// In en, this message translates to:
  /// **'Your school password may have leaked and you use it on other accounts. What should you choose when replacing those passwords?'**
  String get rewardPasswordsTeenScenario;

  /// No description provided for @rewardPasswordsAdultScenario.
  ///
  /// In en, this message translates to:
  /// **'An old shopping site was breached and you reused its password. What should you choose for the affected accounts?'**
  String get rewardPasswordsAdultScenario;

  /// No description provided for @rewardReuse.
  ///
  /// In en, this message translates to:
  /// **'Use the same password everywhere'**
  String get rewardReuse;

  /// No description provided for @rewardSmallVariation.
  ///
  /// In en, this message translates to:
  /// **'Change one character in the reused password'**
  String get rewardSmallVariation;

  /// No description provided for @rewardUnique.
  ///
  /// In en, this message translates to:
  /// **'Use a long, unique password for each account'**
  String get rewardUnique;

  /// No description provided for @rewardReuseExplanation.
  ///
  /// In en, this message translates to:
  /// **'Keeping passwords unique limits how many accounts a breach can affect. Small variations on an exposed password are easier to guess.'**
  String get rewardReuseExplanation;

  /// No description provided for @rewardManagerQuestion.
  ///
  /// In en, this message translates to:
  /// **'What can a trusted password manager help you do?'**
  String get rewardManagerQuestion;

  /// No description provided for @rewardManagerGenerate.
  ///
  /// In en, this message translates to:
  /// **'Create and store different strong passwords'**
  String get rewardManagerGenerate;

  /// No description provided for @rewardManagerShare.
  ///
  /// In en, this message translates to:
  /// **'Share every password in a public list'**
  String get rewardManagerShare;

  /// No description provided for @rewardManagerSame.
  ///
  /// In en, this message translates to:
  /// **'Turn all your passwords into one password'**
  String get rewardManagerSame;

  /// No description provided for @rewardManagerExplanation.
  ///
  /// In en, this message translates to:
  /// **'A password manager makes it practical to use different passwords without memorizing them all. Protect the manager itself with a strong sign-in method.'**
  String get rewardManagerExplanation;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi', 'mr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'mr':
      return AppLocalizationsMr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
