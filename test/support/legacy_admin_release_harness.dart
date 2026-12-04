// Release-only local browser probe. Never initializes production Firebase.
import 'dart:async';

import 'package:cyberuday/main.dart';
import 'package:cyberuday/services/firebase_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kReleaseMode) throw StateError('Run this probe as a release build.');
  final service = FirebaseService.instance;
  for (final read in <Stream<Object?>>[
    service.getReportsCount(),
    service.getMonthlyReportStats(),
    service.getThreatsCount(),
    service.getEmergencyActionsCount(),
    service.getAllReports(),
    service.getAllThreats(),
    service.getAllEmergencyActions(),
    service.getAllNewsForAdmin(),
    service.getConnectedBanksCount(),
  ]) {
    try {
      await read.toList();
      throw StateError('A legacy read did not deny access.');
    } on LegacyAdminAccessDisabled {
      // The typed failure, not a missing Firebase app, is the required result.
    }
  }
  for (final write in [service.publishNews, service.deleteNews]) {
    try {
      await write('synthetic-reference');
      throw StateError('A legacy write did not deny access.');
    } on LegacyAdminAccessDisabled {
      // No SDK initialization or production operation is permitted.
    }
  }
  if (Firebase.apps.isNotEmpty) {
    throw StateError('Firebase must stay uninitialized.');
  }
  runApp(CyberUApp(startupInitialization: Completer<void>().future));
}
