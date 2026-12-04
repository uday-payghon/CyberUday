import 'package:flutter/material.dart';

import 'portals/legacy_admin_unavailable_screen.dart';

/// Legacy entry retained only to fail closed for existing callers.
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) => const LegacyAdminUnavailableScreen();
}
