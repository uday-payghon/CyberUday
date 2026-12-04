// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get fileReviewTitle => 'APK & file review';

  @override
  String get fileReviewScope =>
      'Only files you choose in Android are reviewed. Nothing is installed, executed, or uploaded by Cyber Uday.';

  @override
  String get fileReviewLimits =>
      'Up to 25 MiB per file and 20 files or 100 MiB per review. Folder depth and archive contents are limited.';

  @override
  String get fileReviewConsent => 'Allow local review of the files I choose.';

  @override
  String get fileReviewChooseFile => 'Choose file';

  @override
  String get fileReviewChooseFolder => 'Choose folder';

  @override
  String get fileReviewOpening => 'Waiting for Android’s file picker';

  @override
  String get fileReviewProgress => 'Files reviewed';

  @override
  String get fileReviewEmpty => 'No files were inspected in this selection.';

  @override
  String get fileReviewProcessed => 'Items processed';

  @override
  String get fileReviewSkipped => 'Skipped or unreadable';

  @override
  String get fileReviewPartialScope =>
      'Some files or folders could not be included. These results cover only the items shown.';

  @override
  String get fileReviewFailure =>
      'Cyber Uday could not finish reviewing this selection.';

  @override
  String get fileReviewCancelled =>
      'Review cancelled. No partial results kept.';

  @override
  String get fileReviewInspected => 'Static inspection completed';

  @override
  String get fileReviewFingerprint => 'Fingerprint only';

  @override
  String get fileReviewPartial => 'Inspection incomplete';

  @override
  String get fileReviewLimited => 'Skipped: size or review limit';

  @override
  String get fileReviewUnavailable => 'Could not read this file';

  @override
  String get fileReviewFile => 'File';

  @override
  String get fileReviewArchive => 'ZIP archive';

  @override
  String get fileReviewApk => 'Android package (APK)';

  @override
  String get fileReviewBytes => 'Size in bytes';

  @override
  String get fileReviewSignature => 'APK signature';

  @override
  String get fileReviewVerified => 'Verified';

  @override
  String get fileReviewNotVerified => 'Verification failed';

  @override
  String get fileReviewVerifyUnavailable => 'Verification unavailable';

  @override
  String get fileReviewSignatureScope =>
      'Verification checks integrity for the Android version shown. It does not establish publisher trust or file safety.';

  @override
  String get fileReviewSignatureFailed =>
      'A valid signature could not be established. The signature may be missing, invalid, or unsupported for this Android version.';

  @override
  String get fileReviewPackage => 'Package name';

  @override
  String get fileReviewMinSdk => 'Minimum Android SDK';

  @override
  String get fileReviewTargetSdk => 'Target Android SDK';

  @override
  String get fileReviewRequested => 'Declared permissions, not runtime grants';

  @override
  String get fileReviewArchiveEntries => 'ZIP entries';

  @override
  String get fileReviewExpandedBytes => 'Declared expanded bytes';

  @override
  String get fileReviewPreview => 'Entry names (first 20)';

  @override
  String get fileReviewObservations => 'Review observations';

  @override
  String get fileReviewMismatch =>
      'The expected format did not match the file. Check that it is the file you intended to review.';

  @override
  String get fileReviewIncompleteArchive =>
      'The package could not be fully inspected within the limits. This is not a safety result.';

  @override
  String get fileReviewNested =>
      'Nested packages were listed, not opened. Their contents were not reviewed.';

  @override
  String get fileReviewExecutables =>
      'Some names have executable extensions. The files were not opened or run.';

  @override
  String get fileReviewRatio =>
      'The declared compression ratio exceeded a review limit. Nothing was expanded.';

  @override
  String get fileReviewDebuggable =>
      'The APK declares debugging enabled. This is common in test builds and is not proof of malware.';

  @override
  String get fileReviewPermissionLimit =>
      'Only a bounded preview of the permission list is shown.';

  @override
  String get fileReviewUnsupportedArchive =>
      'This archive format was not inspected. Only its fingerprint is available.';

  @override
  String get fileReviewNotVerdict =>
      'Static observations and a fingerprint are not a malware verdict or a guarantee of safety.';

  @override
  String get securityReviewTitle => 'Security Findings';

  @override
  String get securityReviewHero =>
      'See which app permissions may be worth checking.';

  @override
  String get securityReviewScope =>
      'Review priorities are based on visible Android evidence. They are not malware verdicts or guarantees of safety.';

  @override
  String get securityReviewAssessed => 'Apps assessed';

  @override
  String get securityReviewTime => 'Assessment time';

  @override
  String get securityReviewPriority => 'Priority review';

  @override
  String get securityReviewReview => 'Review recommended';

  @override
  String get securityReviewNone => 'No flagged indicators';

  @override
  String get securityReviewInsufficient => 'Insufficient information';

  @override
  String get securityReviewFilter => 'Review priority';

  @override
  String get securityReviewAll => 'All priorities';

  @override
  String get securityReviewStale =>
      'Showing earlier findings. The latest review did not finish with complete results.';

  @override
  String get securityReviewObserved => 'Observed evidence';

  @override
  String get securityReviewWhy => 'Why review this';

  @override
  String get securityReviewLegitimate => 'Possible legitimate use';

  @override
  String get securityReviewAction => 'What you can do';

  @override
  String get securityReviewLimitations => 'Information not available';

  @override
  String get securityReviewPartial =>
      'Some visible apps were not included in this review.';

  @override
  String get securityReviewUnknownSdk =>
      'The Android version was not reported.';

  @override
  String get securityReviewIncompletePermissions =>
      'The available permission list is incomplete.';

  @override
  String get securityReviewUnknownGrant =>
      'Android did not report some permission states.';

  @override
  String get securityReviewUnknownInstaller =>
      'Android did not report an installer of record.';

  @override
  String get securityReviewUnknownVersion =>
      'Android did not report an app version.';

  @override
  String get securityReviewNoComparison =>
      'No earlier complete review is available for comparison.';

  @override
  String get securityReviewNotMeasured =>
      'Actual use, app intent, vulnerabilities and reputation were not checked.';

  @override
  String get securityReviewRules => 'Rule version';

  @override
  String get securityReviewFindingCount => 'Evidence entries';

  @override
  String get securityReviewBroad => 'Several sensitive permissions granted';

  @override
  String get securityReviewBroadWhy =>
      'Android reported grants across several sensitive capabilities. Review them together.';

  @override
  String get securityReviewBroadUse =>
      'Apps with multiple features may need several permissions, such as photos, maps or calls.';

  @override
  String get securityReviewCommunications =>
      'Message or call-history access granted';

  @override
  String get securityReviewCommunicationsWhy =>
      'These grants may allow access to sensitive messages or call records.';

  @override
  String get securityReviewCommunicationsUse =>
      'A messaging or phone app may need access to provide its core features.';

  @override
  String get securityReviewBackground => 'Background location granted';

  @override
  String get securityReviewBackgroundWhy =>
      'This grant may let the app access location when it is not in use.';

  @override
  String get securityReviewBackgroundUse =>
      'Features like location reminders or trip tracking may rely on this grant.';

  @override
  String get securityReviewNew => 'Sensitive access newly reported as granted';

  @override
  String get securityReviewNewWhy =>
      'Android reported a grant in this review that was not granted or requested in the earlier complete review.';

  @override
  String get securityReviewNewUse =>
      'You may have allowed access while using a feature. This review cannot tell who changed it or why.';

  @override
  String get securityReviewInstaller => 'Installer reported by Android';

  @override
  String get securityReviewInstallerWhy =>
      'The installer is context only. It does not verify the app or the source of its APK.';

  @override
  String get securityReviewInstallerUse =>
      'An app store or device-management service may be recorded as the installer.';

  @override
  String get securityReviewVersion => 'App version changed between reviews';

  @override
  String get securityReviewVersionWhy =>
      'A version change is not evidence of a vulnerability or malicious behavior.';

  @override
  String get securityReviewVersionUse =>
      'Routine updates, reinstalls or rollbacks can change the reported version.';

  @override
  String get securityReviewGap => 'Permission evidence is incomplete';

  @override
  String get securityReviewGapWhy =>
      'Missing information does not mean a permission was granted or denied.';

  @override
  String get securityReviewGapUse =>
      'Android may limit the metadata it shares with other apps.';

  @override
  String get securityReviewReviewAction =>
      'Open Android Settings and review whether the app needs these permissions for features you use.';

  @override
  String get securityReviewInstallerAction =>
      'If you don’t recognize the app, check where you installed it before taking action.';

  @override
  String get securityReviewVersionAction =>
      'Check the app’s update notes if you want to understand what changed.';

  @override
  String get securityReviewGapAction =>
      'Check app permissions directly in Android Settings, then run a new review.';

  @override
  String get permissionCenterTitle => 'Permission Intelligence Center';

  @override
  String get permissionHero =>
      'Check which apps have access and what changed between reviews.';

  @override
  String get permissionByApp => 'By app';

  @override
  String get permissionByCategory => 'By permission';

  @override
  String get permissionChanges => 'Changes';

  @override
  String get permissionGrantedCount => 'Granted app categories';

  @override
  String get permissionAvailable => 'Available categories';

  @override
  String get permissionUnknownCount => 'Unknown permission states';

  @override
  String get permissionLast => 'Last review';

  @override
  String get permissionPartial =>
      'Partial results. The last complete review is kept for comparison.';

  @override
  String get permissionPreserved =>
      'Review not completed. Previous results are still available.';

  @override
  String get permissionAllCategories => 'All categories';

  @override
  String get permissionAllStatuses => 'All statuses';

  @override
  String get permissionAllTypes => 'All app types';

  @override
  String get permissionCategory => 'Permission category';

  @override
  String get permissionSort => 'Sort by';

  @override
  String get permissionName => 'App name';

  @override
  String get permissionSortGrants => 'Most granted categories';

  @override
  String get permissionSortNote =>
      'Each app counts once per category. More grants do not mean greater malware risk.';

  @override
  String get permissionRequested => 'Requested';

  @override
  String get permissionNotRequested => 'Not requested';

  @override
  String get permissionUnsupported => 'Not supported on this Android version';

  @override
  String get permissionTwoReviews => 'Complete two reviews to compare results.';

  @override
  String get permissionNoChanges =>
      'No observable changes between the last two complete reviews.';

  @override
  String get permissionChangesNote =>
      'Only complete reviews are compared. An app no longer visible here may still be installed.';

  @override
  String get permissionNewGrant => 'Newly reported as granted';

  @override
  String get permissionLostGrant => 'No longer reported as granted';

  @override
  String get permissionVisible => 'Newly visible app';

  @override
  String get permissionInvisible => 'App no longer visible';

  @override
  String get permissionVersionChanged => 'App version changed';

  @override
  String get permissionInfoAvailable => 'More information available';

  @override
  String get permissionSpecial => 'Special app access';

  @override
  String get permissionSpecialReview => 'Review in Android Settings';

  @override
  String get permissionSpecialNote =>
      'This review cannot verify whether special access is enabled. A manifest declaration is not proof.';

  @override
  String get permissionSpecialList =>
      'Accessibility services, notification access, display over other apps, device administration, install unknown apps, VPN access, and all-files access.';

  @override
  String get permissionSettingsReturn =>
      'Return here after changing settings, then start a new review.';

  @override
  String get permissionExplain => 'About this permission';

  @override
  String get permissionDetails => 'Review details';

  @override
  String get permissionCamera => 'Camera';

  @override
  String get permissionCameraInfo =>
      'Allows camera use for photos, video, or QR codes. Review access for apps you never use to capture anything.';

  @override
  String get permissionMicrophone => 'Microphone';

  @override
  String get permissionMicrophoneInfo =>
      'Allows audio capture for calls, recording, or voice control. Review access if you do not use those features.';

  @override
  String get permissionLocation => 'Foreground location';

  @override
  String get permissionLocationInfo =>
      'Approximate or precise location helps with maps and nearby services. Approximate location may be enough.';

  @override
  String get permissionBackground => 'Background location';

  @override
  String get permissionBackgroundInfo =>
      'Allows location access when the app is not in use, for example in location reminders. Check whether you need it.';

  @override
  String get permissionContacts => 'Contacts';

  @override
  String get permissionContactsInfo =>
      'Can read or edit contacts or find device accounts. Messaging apps may use it to find people; review unneeded access.';

  @override
  String get permissionCalendar => 'Calendar';

  @override
  String get permissionCalendarInfo =>
      'Lets apps read or add events for scheduling and reminders. Review access to private calendars.';

  @override
  String get permissionSms => 'SMS';

  @override
  String get permissionSmsInfo =>
      'Depending on the grant, apps may read, receive, or send messages. Review access for unrelated apps.';

  @override
  String get permissionPhone => 'Phone';

  @override
  String get permissionPhoneInfo =>
      'May reveal call status or let apps place or answer calls. Phone or carrier apps may legitimately need this.';

  @override
  String get permissionCallLogs => 'Call logs';

  @override
  String get permissionCallLogsInfo =>
      'Can read or edit call history, for example to show recent calls. Call records can be private.';

  @override
  String get permissionMedia => 'Media and storage';

  @override
  String get permissionMediaInfo =>
      'Helps apps edit or play photos, videos, and audio. Android can limit access to selected files; a grant does not prove full storage access.';

  @override
  String get permissionNearby => 'Nearby devices and Bluetooth';

  @override
  String get permissionNearbyInfo =>
      'Can find or connect to accessories such as headphones. Older Android versions report Bluetooth grants differently.';

  @override
  String get permissionNotifications => 'Notifications';

  @override
  String get permissionNotificationsInfo =>
      'Lets apps post alerts on supported Android versions. This does not let them read other apps’ notifications.';

  @override
  String get profEdit => 'Edit profile';

  @override
  String get profDisplay => 'Display name';

  @override
  String get profNameRule =>
      'Enter a name of 1–48 characters without control characters.';

  @override
  String get profPreview => 'Preview';

  @override
  String get profSave => 'Save changes';

  @override
  String get profSaved => 'Profile updated';

  @override
  String get profAvatar => 'Change photo';

  @override
  String get profChoose => 'Choose image';

  @override
  String get profRemove => 'Remove local photo';

  @override
  String get profAvatarAbout =>
      'PNG, JPEG or WebP, up to 2 MB and 2048 × 2048. Your photo is cropped to the center and stays on this device for this account.';

  @override
  String get profAvatarError =>
      'This image could not be used. Choose a valid PNG, JPEG or WebP within the limits.';

  @override
  String get profAvatarStorage =>
      'Your photo could not be saved on this device. The previous photo was not changed.';

  @override
  String get profAvatarSaved => 'Local photo updated';

  @override
  String get profVerified => 'Email verified';

  @override
  String get profUnverified => 'Email not verified';

  @override
  String get profVerifyUnknown => 'Email verification not available';

  @override
  String get profSecurity => 'Security & privacy';

  @override
  String get profProvider => 'Sign-in providers';

  @override
  String get profPasswordProvider => 'Email and password';

  @override
  String get profPassword => 'Change password';

  @override
  String get profCurrentPass => 'Current password';

  @override
  String get profNewPass => 'New password';

  @override
  String get profPassRule =>
      'Enter your current password and a different new password of 12–128 characters. Confirm it exactly.';

  @override
  String get profPassSaved => 'Password changed';

  @override
  String get profShowPass => 'Show passwords';

  @override
  String get profHidePass => 'Hide passwords';

  @override
  String get profGoogleSecurity =>
      'Manage your password, recovery and security in your Google Account. Cyber Uday cannot change your Google password.';

  @override
  String get profRecovery => 'Account recovery';

  @override
  String get profRecoveryHelp =>
      'Keep access to the email or account you use to sign in. For an email/password account, use Forgot password on the sign-in page to request a reset link.';

  @override
  String get profPrivacy => 'Local data and privacy';

  @override
  String get profPrivacyHelp =>
      'Custom photos and preferences are stored on this device. Reports kept during this session are not cloud backups and have not been submitted. Export important drafts before refreshing or leaving.';

  @override
  String get profPreferences => 'Settings';

  @override
  String get profAppearance => 'Appearance';

  @override
  String get profLight => 'Light';

  @override
  String get profDark => 'Dark';

  @override
  String get profSystem => 'System';

  @override
  String get profAccess => 'Accessibility';

  @override
  String get profMotion => 'Reduce motion';

  @override
  String get profContrast => 'High contrast';

  @override
  String get profPrefsNotSaved =>
      'This setting is active now but could not be saved for the next visit.';

  @override
  String get profAbout => 'About & updates';

  @override
  String get profWebsite => 'Official website';

  @override
  String get profVersion => 'Loaded version';

  @override
  String get profVersionMissing => 'Build metadata unavailable';

  @override
  String get profCheckUpdates => 'Check for updates';

  @override
  String get profUpToDate =>
      'This build matches the version served by this website.';

  @override
  String get profRemoteOlder =>
      'This website serves an older build. No newer update was found.';

  @override
  String get profNewBuild => 'A newer build is available on this website.';

  @override
  String get profCheckFailed =>
      'The hosted build could not be verified. No update status is known.';

  @override
  String get profNativeUpdate =>
      'Check the store or channel where you installed the app. This app does not verify store updates.';

  @override
  String get profReload => 'Refresh to update';

  @override
  String get profReloadWarning =>
      'Refreshing closes the current session. Unsaved incident details and session-only drafts may be permanently lost. Export anything you need before continuing.';

  @override
  String get profHelp => 'Help & support';

  @override
  String get profFaq => 'Frequently asked questions';

  @override
  String get profFaqReports => 'Are local reports submitted?';

  @override
  String get profFaqScans => 'What does the scanner check?';

  @override
  String get profFaqScanAnswer =>
      'It checks the links, messages and supported files you select. It does not scan your entire device or guarantee that an item is safe.';

  @override
  String get profLinkFailed => 'Could not open this link.';

  @override
  String get profUnavailable => 'Account information is not available.';

  @override
  String get premiumWorkspace => 'Citizen workspace';

  @override
  String get premiumProtect => 'Start a safety check';

  @override
  String get premiumScannerAction =>
      'Check links, messages and supported files.';

  @override
  String get premiumDraftAction => 'Create a guided local report draft.';

  @override
  String get premiumGuest => 'Citizen';

  @override
  String get premiumSearch => 'Search tools and safety tips';

  @override
  String get premiumSearchEmpty => 'No matching tools or tips.';

  @override
  String get premiumCollapse => 'Collapse sidebar';

  @override
  String get premiumExpand => 'Expand sidebar';

  @override
  String get premiumTools => 'Awareness & tools';

  @override
  String get premiumEngagement => 'Engagement';

  @override
  String get premiumAccount => 'Account & support';

  @override
  String get premiumSession => 'This session only';

  @override
  String get premiumLinks => 'Links checked';

  @override
  String get premiumMessages => 'Messages checked';

  @override
  String get premiumFiles => 'Files checked';

  @override
  String get premiumReports => 'Local drafts kept';

  @override
  String get premiumEmpty => 'Nothing recorded in this session yet.';

  @override
  String get premiumDeviceLimit =>
      'A browser cannot scan your whole device. Check a file you select, or review your device settings manually.';

  @override
  String get premiumDeviceSettings => 'Device security checklist';

  @override
  String get premiumPc => 'PC security';

  @override
  String get premiumMobile => 'Mobile security';

  @override
  String get premiumPcIntro =>
      'Update your browser and operating system, remove extensions you no longer trust, and review downloaded files before opening them.';

  @override
  String get premiumMobileIntro =>
      'Review app permissions in Settings and remove apps you do not recognize. Where Android Share to Scan is available, share only the item you want to inspect.';

  @override
  String get premiumCheckFile => 'Check a supported file or APK';

  @override
  String get premiumChecklist => 'Safety Checklist Progress';

  @override
  String get premiumChecklistHelp =>
      'Based on the habits you mark complete; not a device safety rating.';

  @override
  String get premiumImprove => 'Improve progress';

  @override
  String get premiumPasswords => 'Use a unique password for each account';

  @override
  String get premiumMfa => 'Turn on two-factor authentication';

  @override
  String get premiumUpdates => 'Install device and browser updates';

  @override
  String get premiumLock => 'Enable a screen lock';

  @override
  String get premiumRecovery => 'Review account recovery options';

  @override
  String get premiumPhishing => 'Pause and check suspicious messages';

  @override
  String get premiumFeatured => 'Featured safety tip';

  @override
  String get premiumInsights => 'Safety insights';

  @override
  String get premiumLearn => 'Learn more';

  @override
  String get premiumPrevious => 'Previous tip';

  @override
  String get premiumNext => 'Next tip';

  @override
  String get premiumLessons => 'Safety lessons';

  @override
  String get premiumLessonPhishing => 'Spot a phishing attempt';

  @override
  String get premiumStartLesson => 'Start lesson';

  @override
  String get premiumLessonSummary =>
      'Practice what to do when a message pressures you to click a link.';

  @override
  String get premiumLessonDone => 'Lesson completed';

  @override
  String get premiumReview => 'Review lesson';

  @override
  String get premiumGood => 'Correct. Lesson complete.';

  @override
  String get premiumIncorrect =>
      'Not quite. Read the tip and try another answer.';

  @override
  String get premiumPhishingPrompt =>
      'A message says your account will be closed in 10 minutes unless you tap a link. What do you do?';

  @override
  String get premiumPhishingWrong => 'Open the link to check';

  @override
  String get premiumPhishingRight =>
      'Open the service directly using its known app or address';

  @override
  String get premiumOtpPrompt =>
      'A caller claiming to be bank support asks for the code you just received. What do you do?';

  @override
  String get premiumOtpWrong => 'Read out the code';

  @override
  String get premiumOtpRight =>
      'End the call and contact the bank using its official number';

  @override
  String get premiumQrPrompt =>
      'A stranger sends a QR code so you can “receive” a refund. What do you do?';

  @override
  String get premiumQrWrong => 'Scan the QR code and enter a PIN';

  @override
  String get premiumQrRight =>
      'Do not scan it. Check the refund in the official app.';

  @override
  String get premiumPoints => 'Learning points';

  @override
  String get premiumBadge => 'Safety learner';

  @override
  String get premiumRewardsIntro =>
      'Earn points by completing safety lessons. Points have no cash value and reset when this session ends.';

  @override
  String get premiumBadgeLocked => 'Complete every lesson to unlock the badge.';

  @override
  String get premiumTipPasswords => 'A different password for every account';

  @override
  String get premiumTipPasswordsBody =>
      'Use a password manager to create and store unique passwords. Start with email and banking accounts. Turn on two-factor authentication and keep recovery codes somewhere private.';

  @override
  String get premiumTipUpi => 'Pause before approving UPI requests';

  @override
  String get premiumTipUpiBody =>
      'A UPI PIN authorizes a payment out of your account. You do not enter it to receive money. Verify the payee and amount in your payment app before approving a request.';

  @override
  String get premiumTipPhishing => 'Read past the urgency';

  @override
  String get premiumTipPhishingBody =>
      'Scam messages try to make you act before you check. Do not follow the link. Open the service from your bookmarks or its official app, and inspect any claim there.';

  @override
  String get premiumTipOtp => 'Keep one-time codes to yourself';

  @override
  String get premiumTipOtpBody =>
      'Never read out an OTP to a caller or share it in chat. If someone claims to be support, hang up and use the official contact number from the service itself.';

  @override
  String get premiumTipQr => 'Check where a QR code leads';

  @override
  String get premiumTipQrBody =>
      'Preview the address before opening a QR link. For payments, verify the merchant name and amount in your payment app. Do not scan a stranger’s code to receive money.';

  @override
  String get premiumTipRecovery => 'Prepare for account recovery';

  @override
  String get premiumTipRecoveryBody =>
      'Review recovery email addresses and phone numbers in your trusted app. Remove ones you no longer control. Store backup codes safely and keep your device screen locked.';

  @override
  String get premiumComplete => 'Analysis returned';

  @override
  String get premiumPartial => 'Partial analysis';

  @override
  String get premiumUnavailable => 'Analysis unavailable';

  @override
  String get premiumFailed => 'Analysis failed';

  @override
  String get premiumTimeout => 'Analysis timed out';

  @override
  String get premiumUnknown => 'Risk uncertain';

  @override
  String get premiumDraftEvent => 'Draft kept locally · not submitted';

  @override
  String get premiumEmergencyEvent => 'Emergency guidance opened';

  @override
  String get reportUnsaved =>
      'Unsaved edits. Keep this draft in the current session before leaving this page.';

  @override
  String get reportDeleted =>
      'Saved local draft deleted from this browser. Nothing was submitted.';

  @override
  String get reportPdfUnsupported =>
      'PDF export currently supports basic Latin text only. Your draft has not been sent or cleared; save it locally to keep it.';

  @override
  String get reportTitle => 'Create your local incident report';

  @override
  String get reportReplaceConfirm =>
      'Replace the edits on this page with the saved local draft? Unsaved edits will be lost.';

  @override
  String get reportOpen => 'Open saved draft';

  @override
  String get reportCreateFromScan => 'Create report from this scan';

  @override
  String get reportScanEvidence => 'Original scan findings and limitations';

  @override
  String get reportStorageNotice =>
      'Drafts stay only in this open app session. They are not encrypted or backed up. Refreshing or closing the page may permanently erase them. Nothing is sent to Cyber Uday staff, police, or any Cyber Cell.';

  @override
  String get reportStorageConsent =>
      'I understand this draft stays only in the open app session and is not encrypted or backed up.';

  @override
  String get reportStorageFailed =>
      'Local storage could not be read or updated. Nothing was confirmed saved. Keep this page open or export a PDF. Limit: 5 drafts and 3 MB in total.';

  @override
  String get reportValidation =>
      'Describe the incident first. Keep each text field within 10,000 characters.';

  @override
  String get reportSavedLocal =>
      'Kept for this open session only. Not submitted or backed up.';

  @override
  String get reportOpenedLocal =>
      'Local draft reopened. Review your changes before saving again.';

  @override
  String get reportAttachmentFailed =>
      'Could not attach this file. Use a matching PNG, PDF or plain-text TXT file, at most 512 KB each. Maximum 2 files; TXT limit 64 KB. Unsupported or mismatched files are not attached.';

  @override
  String get reportAttachmentHelp =>
      'Optional: PNG, PDF or TXT, up to 2 files, 512 KB each (TXT: 64 KB). Attachments are untrusted, not malware-cleared. PDFs are never opened or executed here. PDF exports list attachment metadata, not file contents.';

  @override
  String get reportLegacyOpen => 'Find older drafts';

  @override
  String get reportLegacyWarning =>
      'Older drafts are stored in this browser. Export important reports before clearing browser data. Recovered drafts are unencrypted; view and export only on a trusted device. The original data will not be changed.';

  @override
  String get reportLegacyItem => 'Older local draft';

  @override
  String get reportLegacyEmpty => 'No compatible older drafts were found.';

  @override
  String get reportLegacyFailed =>
      'Older draft data could not be safely read. The original browser data was left unchanged.';

  @override
  String get reportEvidenceDownload => 'Download evidence file';

  @override
  String get reportEvidenceExportFailed =>
      'The evidence download could not be started. Your draft and attachment have not changed.';

  @override
  String get reportPortableUnavailable =>
      'Encrypted backup and import are unavailable. Downloaded PDFs and evidence files are not encrypted and may contain sensitive information.';

  @override
  String get reportEvidenceExported =>
      'Evidence download started. The exported file may contain sensitive information and is unencrypted.';

  @override
  String get reportEvidenceExportWarning =>
      'Evidence downloads are unencrypted and may contain sensitive information. Evidence files are separate; they are not embedded in the report PDF.';

  @override
  String get reportDetailsStep => '1. Describe the incident';

  @override
  String get reportDetailsHelp =>
      'Explain what happened in your own words. Imported scan findings stay separate from your editable account.';

  @override
  String get reportEvidenceStep => '2. Add local evidence (optional)';

  @override
  String get reportSaveStep => '3. Keep your local report';

  @override
  String get reportAttach => 'Attach local evidence';

  @override
  String get reportRemove => 'Remove attachment';

  @override
  String get reportPreviewUnavailable =>
      'Image preview unavailable. File metadata is retained.';

  @override
  String get reportMetadata => 'Attachment details';

  @override
  String get reportSaveLocal => 'Keep draft for this session';

  @override
  String get reportSavedDrafts => 'Your local drafts';

  @override
  String get reportNoDrafts => 'No drafts in this open session.';

  @override
  String get reportDelete => 'Delete local draft';

  @override
  String get reportDeleteConfirm =>
      'Delete this saved local draft and its stored attachments? This cannot be undone.';

  @override
  String get reportLocalLabel => 'LOCAL DRAFT — NOT SUBMITTED';

  @override
  String get citizenComingSoon => 'Available soon';

  @override
  String get citizenLocalOnly => 'Local only';

  @override
  String get citizenWebUnavailable => 'Currently unavailable in web beta';

  @override
  String get citizenCheckSomething => 'Check something suspicious';

  @override
  String get citizenSystemScanNotice =>
      'A browser cannot scan your whole phone or computer. You can check an individual file, link or message in Threat Scanner. Nothing is installed or run.';

  @override
  String get citizenRewardsNotice =>
      'Learning rewards are being prepared. There is no points balance, reward claim or premium entitlement in this beta. You can still check suspicious items now.';

  @override
  String get citizenBankNotice =>
      'Bank connections and support requests are unavailable in this web beta. No bank permission has been saved. Never share banking passwords, PINs or OTPs. For urgent help, use the emergency contacts.';

  @override
  String get citizenSessionsNotice =>
      'Appointments are not available yet. No expert has been booked and no payment is required. If you need urgent help, open emergency contacts.';

  @override
  String get citizenContactNotice =>
      'In-app support requests are not connected in this beta. No message has been sent. For urgent help, open emergency contacts; you can also prepare a local report draft.';

  @override
  String get citizenOpenEmergency => 'Open emergency contacts';

  @override
  String get citizenCallUnavailable =>
      'Calling is not available in this browser. Use the displayed number on your phone. No call has been placed.';

  @override
  String get citizenNewsNotice =>
      'External news links are available below. Community news publishing is not available in this beta.';

  @override
  String get citizenLocalHelp =>
      'Guidance only. No alert or report is sent automatically.';

  @override
  String get betaCloudSaveUnavailable =>
      'Cloud saving is not available in this beta. You can keep a local draft or export a PDF.';

  @override
  String get betaSubmissionUnavailable =>
      'Online report submission is not available in this beta. Your report has not been sent to Cyber Uday or any Cyber Cell.';

  @override
  String get betaLocalDraftNotice =>
      'Session-only local draft. It is not a cloud backup and has not been sent to Cyber Uday staff, police, or any Cyber Cell. Refreshing or closing this page may permanently erase it. Export the PDF to keep a copy.';

  @override
  String get betaHistoryUnavailable =>
      'Cloud report history is not available in this beta. Local PDF exports are not cloud records.';

  @override
  String get betaExportPdf => 'Export local PDF';

  @override
  String get betaPdfFailed =>
      'The local PDF could not be exported. Your draft has not been sent or saved to the cloud.';

  @override
  String get referralDisabled => 'Trusted referral API is not connected.';

  @override
  String get referralUnauthorized =>
      'A verified organizational session is required. No referral success was confirmed.';

  @override
  String get referralForbidden => 'You do not have access to this referral.';

  @override
  String get referralConflict =>
      'The referral changed or this request conflicts. Refresh before continuing.';

  @override
  String get referralNetwork =>
      'Connection unavailable. No referral success was confirmed.';

  @override
  String get referralTimeout =>
      'The request timed out. Its outcome is unknown; retry only the same request and key.';

  @override
  String get referralInvalidResponse =>
      'The referral response could not be verified. No success was confirmed.';

  @override
  String get cpDemoLogin => 'Login as Demo Collaboration Reviewer';

  @override
  String get cpWorkspace => 'Cyber Cell Collaboration';

  @override
  String get cpIdentity => 'Collaboration Reviewer — Demo';

  @override
  String get cpDemoNotice =>
      'DEMO MODE · Synthetic data only. Simulation only — not transmitted. No government affiliation.';

  @override
  String get cpSessionNotice =>
      'Separate demo sign-in required for each portal. Data lasts until reload or Restore demo data.';

  @override
  String get cpRefer => 'Simulate referral to Cyber Cell';

  @override
  String get cpReferrals => 'Demo referral inbox';

  @override
  String get cpPending => 'Awaiting review';

  @override
  String get cpReviewing => 'Under demo review';

  @override
  String get cpInformationRequested =>
      'More information requested — simulation only';

  @override
  String get cpReviewed => 'Demo review completed';

  @override
  String get cpStartReview => 'Start demo review';

  @override
  String get cpRequestInfo => 'Simulate information request';

  @override
  String get cpCompleteReview => 'Complete demo review';

  @override
  String get cpEmpty =>
      'No demo referrals yet. Refer a synthetic incident from the Team Portal.';

  @override
  String get cpHistory => 'Shared referral activity';

  @override
  String get cpSubmittedBy => 'Team Analyst — Demo';

  @override
  String get cpReferralsCount => 'Total demo referrals';

  @override
  String get cpActionRejected =>
      'This demo action is unavailable or the transition is invalid.';

  @override
  String get cpBackInbox => 'Back to demo inbox';

  @override
  String get languageSelectionTitle => 'Choose your language';

  @override
  String get languageSelectionDescription =>
      'Select the language you are most comfortable using.';

  @override
  String get languageSelectionContinue => 'Continue';

  @override
  String get languageSelectionSaving => 'Saving...';

  @override
  String get languageSelectionMore => '+ More Indian languages';

  @override
  String get languageSelectionMoreTitle => 'Indian languages';

  @override
  String get languageSelectionSearchHint => 'Search languages';

  @override
  String get languageSelectionComingSoon => 'Coming soon';

  @override
  String get languageSelectionSelected => 'Selected';

  @override
  String get languageSelectionNotSelected => 'Not selected';

  @override
  String get languageSelectionNoResults => 'No languages found';

  @override
  String get onboardingBrandLine => 'Your Digital Bodyguard';

  @override
  String get onboardingPage1Title => 'Stay protected in the digital world.';

  @override
  String get onboardingPage1Description =>
      'Cyber Uday helps you spot suspicious digital activity and take the next safe step.';

  @override
  String get onboardingPage2Title => 'Detect threats before they grow.';

  @override
  String get onboardingPage2Description =>
      'Check suspicious links and messages, scan for threats, report cybercrime, and get emergency guidance.';

  @override
  String get onboardingPage3Title => 'Protect what matters.';

  @override
  String get onboardingPage3Description =>
      'Cyber Uday is designed to grow with your digital safety needs—for you, your family, your business, and your finances.';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingGetStarted => 'Get Started';

  @override
  String onboardingPageIndicator(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get onboardingPage1VisualLabel => 'Cyber Uday protection mark';

  @override
  String get onboardingPage2VisualLabel => 'Link and message safety checks';

  @override
  String get onboardingPage3VisualLabel =>
      'Protection for people, work, and finances';

  @override
  String get authBrandLine => 'Your Digital Bodyguard';

  @override
  String get authWelcomeBack => 'Welcome back';

  @override
  String get authSignInIntro =>
      'Stay protected from digital threats, fraud, and cybercrime.';

  @override
  String get authEmailLabel => 'Email address';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authContinueGoogle => 'Continue with Google';

  @override
  String get authSecurityNotice =>
      'Firebase automatically checks sign-in attempts for abuse and may request an additional security check.';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authNoAccount => 'Don\'t have an account?';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authEmailValidation => 'Enter a valid email address.';

  @override
  String get authPasswordValidation => 'Enter your password.';

  @override
  String get authResetEmailPrompt => 'Enter your email address first.';

  @override
  String authResetEmailSent(Object email) {
    return 'Password reset link sent to $email.';
  }

  @override
  String get authSignUpTitle => 'Create your account';

  @override
  String get authSignUpIntro =>
      'Create a Cyber Uday account to continue your digital safety journey.';

  @override
  String get authConfirmPassword => 'Confirm password';

  @override
  String get authCreateAccountAction => 'Create account';

  @override
  String get authBackToSignIn => 'Back to sign in';

  @override
  String get authPasswordLengthValidation =>
      'Use a password with at least 6 characters.';

  @override
  String get authPasswordMismatch => 'Passwords do not match.';

  @override
  String get authErrorIncorrectCredentials =>
      'Your email or password is incorrect.';

  @override
  String get authErrorInvalidCredential =>
      'Those sign-in details are invalid or expired.';

  @override
  String get authErrorAccountDifferent =>
      'This email is already linked to another sign-in method.';

  @override
  String get authErrorInvalidEmail => 'Enter a valid email address.';

  @override
  String get authErrorEmailInUse => 'That email is already registered.';

  @override
  String get authErrorWeakPassword =>
      'Use a password with at least 6 characters.';

  @override
  String get authErrorNetwork =>
      'Check your internet connection and try again.';

  @override
  String get authErrorUserDisabled =>
      'This account has been disabled. Contact support for help.';

  @override
  String get authErrorTooManyRequests =>
      'Too many attempts. Wait a moment and try again.';

  @override
  String get authErrorSecurityCheck =>
      'The security check could not be completed. Try again.';

  @override
  String get authErrorPopupBlocked =>
      'Allow pop-ups for Google sign-in and try again.';

  @override
  String get authErrorOperationDisabled =>
      'This sign-in method is not available right now.';

  @override
  String get authErrorGoogleCancelled => 'Google sign-in was cancelled.';

  @override
  String get authErrorGoogleFailed =>
      'We could not sign you in with Google right now.';

  @override
  String get authErrorGoogleRedirecting => 'Redirecting to Google sign-in...';

  @override
  String get authErrorWebConfiguration =>
      'Google sign-in is not available here right now. Please continue using your email and password.';

  @override
  String get authAttentionTitle => 'Could not complete sign-in';

  @override
  String get authGoogleUnavailableTitle => 'Google sign-in unavailable';

  @override
  String get authContinueEmail => 'Continue with email';

  @override
  String get authPopupBlockedTitle => 'Google window blocked';

  @override
  String get authGoogleCancelledTitle => 'Google sign-in closed';

  @override
  String get authGoogleClosedHelp =>
      'No sign-in was completed. Reopen Google sign-in when you are ready, or use email and password.';

  @override
  String get authProviderConflictTitle => 'Use your original sign-in method';

  @override
  String get authProviderConflictHelp =>
      'This account uses a different sign-in method. Use the method you originally registered with, such as email and password.';

  @override
  String get authNetworkTitle => 'Connection interrupted';

  @override
  String get authSecurityTitle => 'Account security';

  @override
  String get authResetDialogTitle => 'Password reset';

  @override
  String get authResetDialogMessage =>
      'If an account uses that email, a reset link will be sent. Check your inbox and spam folder.';

  @override
  String get betaCloudUnavailableTitle => 'Cloud saving unavailable';

  @override
  String get reportExportFailedTitle => 'PDF export unavailable';

  @override
  String get authErrorSignInFailed =>
      'We could not sign you in right now. Please try again.';

  @override
  String get authErrorSignUpFailed =>
      'We could not create your account right now. Please try again.';

  @override
  String get authErrorResetFailed =>
      'We could not send the reset email right now. Please try again.';

  @override
  String get authErrorGeneric =>
      'We could not complete that request right now. Please try again.';

  @override
  String get authUnavailableTitle => 'Sign-in is temporarily unavailable';

  @override
  String get authUnavailableHelp =>
      'Cyber Uday could not connect to its sign-in service. Check your connection and try again.';

  @override
  String get authRetry => 'Try again';

  @override
  String get authSignUpBeforeContinue => 'Before you continue';

  @override
  String get authSignUpNoteEmail => 'Use an email address you can access.';

  @override
  String get authSignUpNoteNext =>
      'After creating your account, you can continue to Cyber Uday.';

  @override
  String get authDevAccessDashboard => 'Access Dashboard';

  @override
  String get authDevPreview => 'Development preview';

  @override
  String get authDemoTitle => 'Development preview';

  @override
  String get authDemoDescription =>
      'This isolated preview uses sample data and is not a signed-in Firebase session.';

  @override
  String get authDemoProtectionLabel => 'Protection status';

  @override
  String get authDemoProtectionValue => 'Ready';

  @override
  String get authDemoThreatLabel => 'Threat checks';

  @override
  String get authDemoThreatValue => '3 sample results';

  @override
  String get authDemoAlertsLabel => 'Alerts';

  @override
  String get authDemoAlertsValue => 'No active alerts';

  @override
  String get authDemoExit => 'Exit preview';

  @override
  String get scannerTitle => 'Threat Scanner';

  @override
  String get scannerTagline => 'Scan. Detect. Stay Safe.';

  @override
  String get scannerIntro =>
      'Check suspicious links, files, apps, and screenshots.';

  @override
  String get scannerSharedIntro =>
      'Review the item you shared before you open it.';

  @override
  String get scannerWhatToCheck => 'What would you like to check?';

  @override
  String get scannerInputHelp => 'Choose a file or paste a link or message.';

  @override
  String get scannerNothingOpened => 'Nothing is installed or opened.';

  @override
  String get scannerFileIntake => 'FILE';

  @override
  String get scannerLinkTextIntake => 'LINK OR MESSAGE';

  @override
  String get scannerOr => 'OR';

  @override
  String get scannerInputLabel => 'Paste a link or message';

  @override
  String get scannerInputHint =>
      'https://example.com/... or a suspicious message';

  @override
  String get scannerCheckSafely => 'Check safely';

  @override
  String get scannerChooseFile => 'Choose file';

  @override
  String get scannerChooseFileHeading => 'Choose a file to check';

  @override
  String get scannerSupportedFileTypes => 'PDF • APK • ZIP • Image • Document';

  @override
  String get scannerChooseFileSemantic =>
      'Choose a suspicious file to check safely';

  @override
  String get scannerSelectedFile => 'Selected file';

  @override
  String get scannerFileType => 'File type';

  @override
  String get scannerFileSize => 'File size';

  @override
  String get scannerChangeFile => 'Change file';

  @override
  String get scannerInputUrl => 'Link';

  @override
  String get scannerInputText => 'Message';

  @override
  String get scannerInputImage => 'Image';

  @override
  String get scannerInputPdf => 'PDF';

  @override
  String get scannerInputApk => 'APK';

  @override
  String get scannerInputZip => 'ZIP';

  @override
  String get scannerInputDocuments => 'Documents';

  @override
  String get scannerExamplesTitle => 'Common things you can check';

  @override
  String get scannerExampleSuspiciousLink => 'Suspicious link';

  @override
  String get scannerExampleUnknownApk => 'Unknown APK';

  @override
  String get scannerExamplePdf => 'PDF document';

  @override
  String get scannerExampleScreenshot => 'Screenshot';

  @override
  String get scannerHowWorks => 'How this check works';

  @override
  String get scannerHowWorksDescription =>
      'Cyber Uday reviews the item without installing it or opening links for you.';

  @override
  String get scannerInputRequired =>
      'Paste a suspicious link or message first.';

  @override
  String get scannerFileChooserError =>
      'Cyber Uday could not open the file chooser. Try again.';

  @override
  String get scannerSignInToSave =>
      'Sign in to save this check or create a report.';

  @override
  String get scannerReportSaved => 'Your report was saved.';

  @override
  String get scannerResult => 'RESULT';

  @override
  String get scannerIncomplete => 'INCOMPLETE';

  @override
  String get scannerIncompleteDescription =>
      'There is not enough information for a reliable result. Keep treating this item with caution.';

  @override
  String get scannerWhatThisMeans => 'What this means';

  @override
  String get scannerWhatToDoNow => 'What to do now';

  @override
  String get scannerViewTechnicalDetails => 'View technical details';

  @override
  String get scannerTechnicalDetails => 'Technical details';

  @override
  String get scannerAnalysisMethod => 'Analysis method';

  @override
  String get scannerDuration => 'Time taken';

  @override
  String get scannerIndicators => 'Details found';

  @override
  String get scannerTryAgain => 'Try again';

  @override
  String get scannerSaveReport => 'Save report';

  @override
  String get scannerWhyThisResult => 'Why this result?';

  @override
  String get scannerClose => 'Close';

  @override
  String get scannerUnderstood => 'Understood';

  @override
  String get scannerRiskLow => 'Low risk';

  @override
  String get scannerRiskCaution => 'Use caution';

  @override
  String get scannerRiskHigh => 'High risk';

  @override
  String get scannerRiskCritical => 'Critical risk';

  @override
  String get scannerRiskUnknown => 'More checking needed';

  @override
  String get scannerLowSummary =>
      'No clear warning signs were found. This is not a guarantee that the item is safe.';

  @override
  String get scannerCautionSummary =>
      'Some warning signs were found. Be careful before opening, replying, or sharing information.';

  @override
  String get scannerHighSummary =>
      'Strong warning signs were found. Do not open the item or share personal, banking, or OTP details.';

  @override
  String get scannerCriticalSummary =>
      'This item appears highly dangerous. Do not open it, reply to it, or share any details.';

  @override
  String get scannerUnknownSummary =>
      'Cyber Uday could not complete a reliable check. Treat this item with caution.';

  @override
  String get scannerLowRiskAction =>
      'Verify the sender independently before you continue.';

  @override
  String get scannerCautionAction =>
      'Do not share passwords, OTPs, or banking details. Verify the sender first.';

  @override
  String get scannerHighRiskAction =>
      'Do not open the item. Verify the sender through a trusted contact method and report it if you need help.';

  @override
  String get scannerProgressTitle => 'CHECKING SAFELY';

  @override
  String get scannerStageSecuringInput => 'Preparing your item';

  @override
  String get scannerStageIdentifyingType => 'Checking the file or message type';

  @override
  String get scannerStageInspecting => 'Looking for warning signs';

  @override
  String get scannerStageChecking => 'Checking the available information';

  @override
  String get scannerStageCalculating => 'Preparing a risk result';

  @override
  String get scannerStagePreparing => 'Preparing your result';

  @override
  String get scannerProgressReassurance =>
      'An incomplete check is never shown as safe.';

  @override
  String get scannerTypeImage => 'Image';

  @override
  String get scannerTypePdf => 'PDF';

  @override
  String get scannerTypeDocument => 'Document';

  @override
  String get scannerTypeLink => 'Link';

  @override
  String get scannerTypeMessage => 'Message';

  @override
  String get scannerTypeApk => 'APK';

  @override
  String get scannerTypeArchive => 'Archive';

  @override
  String get scannerTypeAudio => 'Audio';

  @override
  String get scannerTypeVideo => 'Video';

  @override
  String get scannerTypeExecutable => 'Executable file';

  @override
  String get scannerTypeScript => 'Script file';

  @override
  String get scannerTypeUnsupported => 'Unsupported file';

  @override
  String get shareNotNow => 'Not now';

  @override
  String get shareHeading => 'Let\'s check this before you open it.';

  @override
  String get shareSelectedFromDevice => 'Selected from device';

  @override
  String get shareReceived => 'Received from Share';

  @override
  String get shareItemsReceived => 'items received';

  @override
  String get shareItemReceived => 'item received';

  @override
  String get shareType => 'Type';

  @override
  String get shareFileUnavailable =>
      'Cyber Uday could not access this shared file. Please try sharing it again.';

  @override
  String get shareCheckHelp =>
      'This check does not open shared links or files automatically.';

  @override
  String get scannerRequestId => 'Request ID';

  @override
  String get scannerSha256 => 'SHA-256';

  @override
  String get scannerNotAvailable => 'Not available';

  @override
  String get portalGateway => 'Portal Gateway';

  @override
  String get portalChoose => 'Choose your Cyber Uday portal';

  @override
  String get portalCitizen => 'Citizen Portal';

  @override
  String get portalCitizenDescription =>
      'Your safety tools, scans, and support.';

  @override
  String get portalTeam => 'Team Portal';

  @override
  String get portalTeamDescription =>
      'Explore a sample incident queue and team workspace.';

  @override
  String get portalCell => 'Cyber Cell Collaboration';

  @override
  String get portalCellDescription =>
      'Preview a proposed referral and case-review workspace.';

  @override
  String get portalOpenCitizen => 'Continue to Citizen Portal';

  @override
  String get portalOpenDemo => 'View demonstration';

  @override
  String get portalOpenProposal => 'View proposal';

  @override
  String get portalDemo => 'DEMO · SYNTHETIC DATA';

  @override
  String get portalProposed => 'PROPOSED · NOT CONNECTED';

  @override
  String get portalRestriction =>
      'Operational access is unavailable. Server-enforced authorization is required before staff or case actions can be enabled.';

  @override
  String get portalNoAffiliation =>
      'Cyber Uday is not affiliated with a government agency. This proposal does not provide police access or official reporting.';

  @override
  String get portalDemoNotice =>
      'All records below are synthetic. No real incidents, assignments, referrals, or status changes are available.';

  @override
  String get portalBack => 'Back to Portal Gateway';

  @override
  String get portalOverview => 'Overview';

  @override
  String get portalQueue => 'Incident queue';

  @override
  String get portalActivity => 'Team activity';

  @override
  String get portalReferrals => 'Referral queue';

  @override
  String get portalEvidence => 'Evidence references';

  @override
  String get portalReview => 'Case-review overview';

  @override
  String get portalRestricted => 'Restricted operational access';

  @override
  String get portalSampleCount => 'Sample records';

  @override
  String get portalConnections => 'Live connections';

  @override
  String get portalPending => 'Awaiting review';

  @override
  String get portalInReview => 'In review';

  @override
  String get portalUnassigned => 'Unassigned';

  @override
  String get portalReviewer => 'Demo reviewer A';

  @override
  String get portalPhishing => 'Suspicious message';

  @override
  String get portalAccount => 'Account access concern';

  @override
  String get portalAssignment => 'Assignment';

  @override
  String get portalStatus => 'Status';

  @override
  String get portalDetails => 'View sample details';

  @override
  String get portalAssign => 'Assignment unavailable';

  @override
  String get portalRefer => 'Referral unavailable';

  @override
  String get portalEvidenceNotice =>
      'Reference labels only. No files, personal data, or external evidence links are stored or opened.';

  @override
  String get portalActivityFirst =>
      'Sample incident added to the demonstration queue';

  @override
  String get portalActivitySecond => 'Sample review shown for Demo reviewer A';

  @override
  String get portalClose => 'Close';

  @override
  String get portalTeamLogin => 'Log in to Cyber Uday Team';

  @override
  String get portalCellLogin => 'Log in to Cyber Cell';

  @override
  String get portalBackCitizen => 'Back to Cyber Uday';

  @override
  String get portalSignedInRestricted =>
      'You are signed in, but team and collaboration access is unavailable until server-side role verification is connected. No protected data or actions are available.';

  @override
  String get teamWorkspace => 'Cyber Uday Team Workspace';

  @override
  String get teamIdentity => 'Team Analyst — Demo';

  @override
  String get teamDemoContinue => 'Login as Demo Team Analyst';

  @override
  String get teamDemoMode => 'DEMO MODE';

  @override
  String get teamDemoNotice =>
      'Local demonstration · synthetic data only · nothing is sent or saved remotely.';

  @override
  String get teamMyAssignments => 'My assignments';

  @override
  String get teamAnalytics => 'Analytics';

  @override
  String get teamMembers => 'Team members';

  @override
  String get teamSignOut => 'Sign out of demo';

  @override
  String get teamReset => 'Restore demo data';

  @override
  String get teamResetConfirm =>
      'Discard local changes and restore the original synthetic cases?';

  @override
  String get teamTotal => 'Demo incidents';

  @override
  String get teamTriage => 'Awaiting triage';

  @override
  String get teamReview => 'In review';

  @override
  String get teamHighPriority => 'High-priority cases';

  @override
  String get teamAssigned => 'Assigned cases';

  @override
  String get teamResolved => 'Resolved in demo';

  @override
  String get teamRecent => 'Recent activity';

  @override
  String get teamCategories => 'Incident categories';

  @override
  String get teamWorkload => 'Analyst workload';

  @override
  String get teamSearch => 'Search demo ID or title';

  @override
  String get teamAny => 'All';

  @override
  String get teamSeverity => 'Analysis severity';

  @override
  String get teamPriority => 'Operational priority';

  @override
  String get teamNewest => 'Newest first';

  @override
  String get teamOldest => 'Oldest first';

  @override
  String get teamPrioritySort => 'Priority first';

  @override
  String get teamEmpty => 'No demo cases match these filters.';

  @override
  String get teamBackQueue => 'Back to incident queue';

  @override
  String get teamAnalysis => 'Analysis outcome';

  @override
  String get teamCreated => 'Created';

  @override
  String get teamUpdated => 'Updated';

  @override
  String get teamUncertainty =>
      'An incomplete or unknown analysis is not a safe result. Case status does not change the analysis verdict.';

  @override
  String get teamSyntheticAnalysis =>
      'Synthetic analysis snapshot; no new scan or reputation lookup has run.';

  @override
  String get teamApply => 'Apply demo changes';

  @override
  String get teamMoreInfo => 'Require more information';

  @override
  String get teamEscalate => 'Simulate internal escalation';

  @override
  String get teamNotTransmitted =>
      'Simulation only — not transmitted. No Cyber Cell referral or official report is created.';

  @override
  String get teamNotes => 'Local demonstration notes';

  @override
  String get teamNoteHint =>
      'Synthetic notes only. Do not enter personal data or secrets.';

  @override
  String get teamAddNote => 'Add demo note';

  @override
  String get teamInvalidNote =>
      'Use 1–280 characters of synthetic text, without contact details, links, numbers or secrets.';

  @override
  String get teamInvalidTransition =>
      'That transition is unavailable. Start review with an assigned analyst before requesting information or resolving.';

  @override
  String get teamSaved => 'Demo updated locally.';

  @override
  String get teamUnchanged => 'No demo changes to apply.';

  @override
  String get teamUnavailable =>
      'Demo session unavailable. Return to Team Login.';

  @override
  String get teamNotifications => 'Demo notifications';

  @override
  String get teamNoActivity => 'No local activity to show.';

  @override
  String get teamRoleNotice =>
      'Role labels are demonstrations, not server-granted permissions. Real staff access remains unavailable.';

  @override
  String get teamAnalyst => 'Demo Analyst A';

  @override
  String get teamLead => 'Demo Lead B';

  @override
  String get teamAdmin => 'Demo Administrator C';

  @override
  String get teamRoleAnalyst => 'Team Analyst';

  @override
  String get teamRoleLead => 'Team Lead';

  @override
  String get teamRoleAdmin => 'Authorized Administrator (proposed)';

  @override
  String get teamAvailable => 'Available · demo';

  @override
  String get teamRoutine => 'Routine';

  @override
  String get teamPriorityHigh => 'High';

  @override
  String get teamUrgent => 'Urgent';

  @override
  String get teamNeedsInfo => 'More information needed';

  @override
  String get teamComplete => 'Complete';

  @override
  String get teamPartial => 'Partial';

  @override
  String get teamUnknown => 'Unknown';

  @override
  String get teamError => 'Error';

  @override
  String get teamTimeout => 'Timeout';

  @override
  String get teamNotConfigured => 'Not configured';

  @override
  String get teamLow => 'Low';

  @override
  String get teamMedium => 'Medium';

  @override
  String get teamCritical => 'Critical';

  @override
  String get teamFinancial => 'Financial';

  @override
  String get teamPersonal => 'Personal / social';

  @override
  String get teamTechnical => 'Technical';

  @override
  String get teamPrivacy => 'Privacy';

  @override
  String get teamOther => 'Other';

  @override
  String get teamManualSource => 'Synthetic manual report';

  @override
  String get teamCasePayment => 'Suspicious payment message';

  @override
  String get teamCaseAccount => 'Account access concern';

  @override
  String get teamCaseDocument => 'Unverified document attachment';

  @override
  String get teamCaseApplication => 'Unknown application package';

  @override
  String get teamCasePrivacy => 'Possible data exposure';

  @override
  String get teamCaseLink => 'Link awaiting additional checks';

  @override
  String get teamCaseImpersonation => 'Impersonation concern';

  @override
  String get teamEventCreated => 'Synthetic incident loaded';

  @override
  String get teamEventWorkflow => 'Demo assignment / workflow updated';

  @override
  String get teamEventNote => 'Local demo note added';

  @override
  String get teamEventEscalation => 'Internal escalation simulated';

  @override
  String get teamStatusDistribution => 'Case status distribution';

  @override
  String get teamSeverityDistribution => 'Analysis severity distribution';

  @override
  String get teamOpenCase => 'Open demo case';

  @override
  String get teamResetAction => 'Restore';

  @override
  String get teamDemoCaption =>
      'Developer demonstration — synthetic data only.';

  @override
  String get teamDemoRefresh =>
      'Refreshing clears the demo session. Use the demo login button to enter again.';

  @override
  String get teamStaffRestricted => 'Real staff access — unavailable';

  @override
  String get phoneContinue => 'Continue with mobile number';

  @override
  String get phoneNumber => 'Mobile number';

  @override
  String get phoneCountry => 'Country code';

  @override
  String get phonePrivacy =>
      'Firebase processes your phone number for authentication and abuse prevention.';

  @override
  String get phoneLocal =>
      'Local test only. The Firebase emulator generates the code; no SMS is sent.';

  @override
  String get phoneConsent => 'I agree to verify this number by SMS.';

  @override
  String get phoneSend => 'Send verification code';

  @override
  String get phoneInvalidNumber =>
      'Enter a valid mobile number for the selected country.';

  @override
  String get phoneEnterCode => 'Enter verification code';

  @override
  String get phoneCodeSent => 'Verification code requested for';

  @override
  String get phoneCodeLabel => 'Six-digit code';

  @override
  String get phoneCodeRequired => 'Enter all six digits.';

  @override
  String get phoneVerify => 'Verify and continue';

  @override
  String get phoneResend => 'Resend code';

  @override
  String phoneRetryIn(int seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String get phoneChange => 'Change mobile number';

  @override
  String get phoneAdd => 'Add and verify mobile number';

  @override
  String get phoneProvider => 'Mobile number';

  @override
  String get phoneVerifiedLabel => 'Verified mobile number';

  @override
  String get phoneWorking => 'Verification in progress';

  @override
  String get phoneErrorTitle => 'Mobile verification could not continue';

  @override
  String get phoneInvalidCode =>
      'That code is incorrect. Enter the latest code and try again.';

  @override
  String get phoneExpired =>
      'This code has expired. Request a new one and try again.';

  @override
  String get phoneRateLimit =>
      'Too many requests or the SMS limit was reached. Wait and try again later, or use another sign-in method.';

  @override
  String get phoneUnavailable =>
      'Mobile sign-in is not available here. Use another sign-in method.';

  @override
  String get phoneAppCheck =>
      'Firebase could not verify this app or browser. Retry in a supported browser or use another sign-in method.';

  @override
  String get phoneConflict =>
      'That number cannot be linked to this account. No accounts were merged. Try a different number.';

  @override
  String get phoneRecentLogin =>
      'Sign out and sign in again with your existing method before changing this account.';

  @override
  String get phoneAlreadyLinked =>
      'This number is already verified on your account.';

  @override
  String get phoneGenericError =>
      'We could not verify the number. Please try again or use another sign-in method.';

  @override
  String get deviceReviewTitle => 'Installed app review';

  @override
  String get deviceReviewScope =>
      'Review launcher apps Android makes visible. Hidden, work-profile, or non-launchable apps may be missing. This is not a malware scan.';

  @override
  String get deviceReviewPrivacy =>
      'Cyber Uday reads app names, icons, install details and permission status to help you review app access. Results stay on this device during the review. No inventory is uploaded; messages, photos, contacts and sensor contents are not read.';

  @override
  String get deviceReviewConsent => 'Allow this local review of visible apps.';

  @override
  String get deviceReviewStart => 'Start security review';

  @override
  String get deviceReviewFinding => 'Finding visible apps…';

  @override
  String deviceReviewProgress(int done, int total) {
    return 'Checked $done of $total visible apps';
  }

  @override
  String deviceReviewInspected(int count) {
    return 'Apps inspected: $count';
  }

  @override
  String deviceReviewSkipped(int count) {
    return 'Visible apps that could not be inspected: $count';
  }

  @override
  String get deviceReviewCapped =>
      'This review was limited to the first 500 visible apps.';

  @override
  String get deviceReviewFailed =>
      'Android could not complete this review. No results were kept.';

  @override
  String get deviceReviewAgain => 'Start a new review';

  @override
  String get deviceReviewSearch => 'Search by name or package';

  @override
  String get deviceReviewFilter => 'Permission status';

  @override
  String get deviceReviewFilterAll => 'All apps';

  @override
  String get deviceReviewGranted => 'Granted';

  @override
  String get deviceReviewNotGranted => 'Not granted';

  @override
  String get deviceReviewUnknown => 'Unknown';

  @override
  String get deviceReviewEmpty => 'No visible apps could be inspected.';

  @override
  String get deviceReviewNoMatch => 'No apps match this search and filter.';

  @override
  String get deviceReviewDetails => 'App details';

  @override
  String get deviceReviewVersion => 'Version';

  @override
  String get deviceReviewKind => 'App type';

  @override
  String get deviceReviewSystem => 'System app';

  @override
  String get deviceReviewUser => 'User-installed app';

  @override
  String get deviceReviewInstaller => 'Installer package';

  @override
  String get deviceReviewInstalled => 'First installed';

  @override
  String get deviceReviewUpdated => 'Last updated';

  @override
  String get deviceReviewManage => 'Manage permissions in Android Settings';

  @override
  String get deviceReviewSettingsFailed =>
      'App settings could not be opened. Find this app in Android Settings → Apps.';

  @override
  String get deviceReviewRequested => 'Requested permissions';

  @override
  String get deviceReviewGrantNote =>
      'Grant status is what Android reported during this review. A permission grant does not mean the app used it. Start a new review after making changes.';

  @override
  String get deviceReviewNoPermissions =>
      'Android reported no requested permissions.';

  @override
  String get deviceReviewUnavailable =>
      'Installed-app review is available only in the Android app. You can still open Threat Scanner to check supported files, links, or messages.';

  @override
  String get rewardTitle => 'Safety challenges';

  @override
  String get rewardSubtitle =>
      'Study a safety skill, try it in your own settings, and test what you learned.';

  @override
  String get rewardLoading => 'Loading coins…';

  @override
  String get rewardWalletUnavailable =>
      'Your local coin balance could not be loaded.';

  @override
  String rewardBalance(int count) {
    return '$count coins';
  }

  @override
  String rewardProgress(int done, int total) {
    return '$done of $total challenges complete';
  }

  @override
  String get rewardLocal =>
      'Coins are saved for this account on this device only.';

  @override
  String get rewardGuest =>
      'Practice mode: coins reset when this session ends.';

  @override
  String get rewardCashUnavailable =>
      'Learning coins have no cash value. Cash conversion and withdrawals are not available.';

  @override
  String get rewardSaveFailed =>
      'You passed, but your coins could not be saved on this device.';

  @override
  String get rewardRetry => 'Try again';

  @override
  String get rewardAgeTitle => 'Choose your age group';

  @override
  String get rewardAgePrivacy =>
      'This only changes the practice examples. No birth date is collected and your choice is not saved.';

  @override
  String get rewardAgeChild => 'Under 13';

  @override
  String get rewardAgeTeen => '13–17';

  @override
  String get rewardAgeAdult => '18 and over';

  @override
  String get rewardChallengeList => 'Challenge library';

  @override
  String get rewardPickAge => 'Choose an age group to see your challenges.';

  @override
  String get rewardQuickPractice => 'Quick practice · This session only';

  @override
  String get rewardCompleted => 'Completed';

  @override
  String get rewardReviewChallenge => 'Review challenge';

  @override
  String get rewardOpenChallenge => 'Open challenge';

  @override
  String get rewardStudy => 'Study the skill';

  @override
  String get rewardPractice => 'Try it yourself';

  @override
  String get rewardPracticed => 'I tried this step';

  @override
  String get rewardPracticeNotVerified =>
      'Optional and self-reported. Never share a password or code here.';

  @override
  String get rewardStartAssessment => 'Start assessment';

  @override
  String rewardQuestionProgress(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get rewardCorrect => 'Correct';

  @override
  String get rewardIncorrect =>
      'Not quite. Read the explanation and try a different answer.';

  @override
  String get rewardFinish => 'Finish challenge';

  @override
  String get rewardCheckAnswer => 'Check answer';

  @override
  String get rewardTwoFactor => 'Turn on two-factor authentication';

  @override
  String get rewardTwoFactorGuide =>
      'Two-factor authentication (2FA) adds a second check after your password. Use a passkey, security key, or authenticator app if supported. Never send a one-time code to anyone claiming to be support.';

  @override
  String get rewardTwoFactorPractice =>
      'Open the official app or site directly. Go to account security, look for two-step verification, and follow its setup. Store recovery codes privately. Cyber Uday cannot check your settings.';

  @override
  String get rewardTwoFactorChildPractice =>
      'Ask a trusted adult to show you two-step verification in an official app. Do not share or change account settings on your own.';

  @override
  String get rewardTwoFactorChildScenario =>
      'Someone in a game says they need your sign-in code to give you a prize. What do you do?';

  @override
  String get rewardTwoFactorTeenScenario =>
      'A message on a class chat claims to be tech support and asks for your sign-in code. What do you do?';

  @override
  String get rewardTwoFactorAdultScenario =>
      'A caller claiming to be from your bank asks for a verification code to stop a payment. What do you do?';

  @override
  String get rewardShareCode => 'Give them the code';

  @override
  String get rewardKeepCode => 'Keep the code private and verify separately';

  @override
  String get rewardReplyWithPassword => 'Send your password instead';

  @override
  String get rewardCodeExplanation =>
      'A code can approve a sign-in or another sensitive action. Do not share it. Get help from a trusted adult or use the service’s official app or support channel.';

  @override
  String get rewardRecoveryQuestion =>
      'Where should you keep account recovery codes?';

  @override
  String get rewardPublicCodes => 'In a public post';

  @override
  String get rewardInboxCodes => 'In a group chat';

  @override
  String get rewardPrivateCodes => 'In a private, secure place you can access';

  @override
  String get rewardRecoveryExplanation =>
      'Recovery codes may unlock your account. Protect them separately so you can still sign in if you lose your usual second factor.';

  @override
  String get rewardPhishing => 'Spot a phishing message';

  @override
  String get rewardPhishingGuide =>
      'A familiar logo or sender name is not proof. Scammers often create urgency and ask for private information. Verify requests using a trusted app or address you know, not a link from the message.';

  @override
  String get rewardPhishingPractice =>
      'Think of a service you use. Identify its official app or saved address so you can find it without relying on a message link.';

  @override
  String get rewardPhishingChildScenario =>
      'A game chat promises free items if you sign in through a link today. What should you do first?';

  @override
  String get rewardPhishingTeenScenario =>
      'A school message says your student account will expire today unless you sign in through its link. What should you do first?';

  @override
  String get rewardPhishingAdultScenario =>
      'A delivery text asks you to pay a small fee through its link or lose your package. What should you do first?';

  @override
  String get rewardDirectCheck => 'Open the official app or website yourself';

  @override
  String get rewardClickMessage => 'Open the message link to check';

  @override
  String get rewardForwardMessage => 'Forward the link to a group';

  @override
  String get rewardDirectExplanation =>
      'Checking independently avoids entering private information on a lookalike site. If you are unsure, ask someone you trust before acting.';

  @override
  String get rewardScamClue =>
      'Which detail is a warning sign, rather than proof on its own?';

  @override
  String get rewardClueLogo => 'A familiar logo';

  @override
  String get rewardClueUrgency =>
      'Pressure to act immediately and keep it secret';

  @override
  String get rewardClueGreeting => 'A polite greeting';

  @override
  String get rewardClueExplanation =>
      'Urgency and secrecy make it harder to stop and verify. Pause and contact the service separately before taking action.';

  @override
  String get rewardPasswords => 'Build stronger password habits';

  @override
  String get rewardPasswordsGuide =>
      'Use a long, unique password for each account. A trusted password manager can create and store them so a breach on one site does not expose the same password everywhere.';

  @override
  String get rewardPasswordsPractice =>
      'Pick one account with a reused password. Go to its official security settings and replace it with a unique password. Do not type it here.';

  @override
  String get rewardPasswordsChildPractice =>
      'Ask a trusted adult how you can keep your own accounts separate. Do not show your password to this app or change a shared account on your own.';

  @override
  String get rewardPasswordsChildScenario =>
      'You are setting up a new game account. Which password should you choose?';

  @override
  String get rewardPasswordsTeenScenario =>
      'Your school password may have leaked and you use it on other accounts. What should you choose when replacing those passwords?';

  @override
  String get rewardPasswordsAdultScenario =>
      'An old shopping site was breached and you reused its password. What should you choose for the affected accounts?';

  @override
  String get rewardReuse => 'Use the same password everywhere';

  @override
  String get rewardSmallVariation =>
      'Change one character in the reused password';

  @override
  String get rewardUnique => 'Use a long, unique password for each account';

  @override
  String get rewardReuseExplanation =>
      'Keeping passwords unique limits how many accounts a breach can affect. Small variations on an exposed password are easier to guess.';

  @override
  String get rewardManagerQuestion =>
      'What can a trusted password manager help you do?';

  @override
  String get rewardManagerGenerate =>
      'Create and store different strong passwords';

  @override
  String get rewardManagerShare => 'Share every password in a public list';

  @override
  String get rewardManagerSame => 'Turn all your passwords into one password';

  @override
  String get rewardManagerExplanation =>
      'A password manager makes it practical to use different passwords without memorizing them all. Protect the manager itself with a strong sign-in method.';
}
