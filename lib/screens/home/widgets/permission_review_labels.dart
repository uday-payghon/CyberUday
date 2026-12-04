import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../services/android_app_inventory.dart';
import '../../../services/permission_intelligence.dart';

typedef PermissionPresentation = ({
  String title,
  String description,
  IconData icon,
});

PermissionPresentation permissionPresentation(
  AppLocalizations l,
  PermissionCategory category,
) {
  final (title, description, icon) = switch (category) {
    PermissionCategory.camera => (
      l.permissionCamera,
      l.permissionCameraInfo,
      Icons.photo_camera_outlined,
    ),
    PermissionCategory.microphone => (
      l.permissionMicrophone,
      l.permissionMicrophoneInfo,
      Icons.mic_none,
    ),
    PermissionCategory.location => (
      l.permissionLocation,
      l.permissionLocationInfo,
      Icons.location_on_outlined,
    ),
    PermissionCategory.backgroundLocation => (
      l.permissionBackground,
      l.permissionBackgroundInfo,
      Icons.location_searching,
    ),
    PermissionCategory.contacts => (
      l.permissionContacts,
      l.permissionContactsInfo,
      Icons.contacts_outlined,
    ),
    PermissionCategory.calendar => (
      l.permissionCalendar,
      l.permissionCalendarInfo,
      Icons.calendar_today_outlined,
    ),
    PermissionCategory.sms => (
      l.permissionSms,
      l.permissionSmsInfo,
      Icons.sms_outlined,
    ),
    PermissionCategory.phone => (
      l.permissionPhone,
      l.permissionPhoneInfo,
      Icons.phone_outlined,
    ),
    PermissionCategory.callLogs => (
      l.permissionCallLogs,
      l.permissionCallLogsInfo,
      Icons.history,
    ),
    PermissionCategory.media => (
      l.permissionMedia,
      l.permissionMediaInfo,
      Icons.perm_media_outlined,
    ),
    PermissionCategory.nearby => (
      l.permissionNearby,
      l.permissionNearbyInfo,
      Icons.bluetooth,
    ),
    PermissionCategory.notifications => (
      l.permissionNotifications,
      l.permissionNotificationsInfo,
      Icons.notifications_outlined,
    ),
  };
  return (title: title, description: description, icon: icon);
}

String permissionStatusLabel(AppLocalizations l, PermissionStatus status) =>
    switch (status) {
      PermissionStatus.granted => l.deviceReviewGranted,
      PermissionStatus.notGranted => l.deviceReviewNotGranted,
      PermissionStatus.unknown => l.deviceReviewUnknown,
      PermissionStatus.notRequested => l.permissionNotRequested,
      PermissionStatus.unsupported => l.permissionUnsupported,
    };

String permissionGrantLabel(AppLocalizations l, AppPermissionGrant grant) =>
    switch (grant) {
      AppPermissionGrant.granted => l.deviceReviewGranted,
      AppPermissionGrant.notGranted => l.deviceReviewNotGranted,
      AppPermissionGrant.unknown => l.deviceReviewUnknown,
    };

String permissionChangeLabel(AppLocalizations l, PermissionChangeKind kind) =>
    switch (kind) {
      PermissionChangeKind.granted => l.permissionNewGrant,
      PermissionChangeKind.noLongerGranted => l.permissionLostGrant,
      PermissionChangeKind.visible => l.permissionVisible,
      PermissionChangeKind.noLongerVisible => l.permissionInvisible,
      PermissionChangeKind.version => l.permissionVersionChanged,
      PermissionChangeKind.informationAvailable => l.permissionInfoAvailable,
    };

String installedAppKindLabel(AppLocalizations l, InstalledAppKind kind) =>
    switch (kind) {
      InstalledAppKind.system => l.deviceReviewSystem,
      InstalledAppKind.user => l.deviceReviewUser,
      InstalledAppKind.unknown => l.deviceReviewUnknown,
    };
