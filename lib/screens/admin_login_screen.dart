import 'package:flutter/material.dart';

import 'portals/legacy_admin_unavailable_screen.dart';

/// Legacy entry retained only to fail closed for existing callers.
class AdminLoginScreen extends StatelessWidget {
  const AdminLoginScreen({super.key});

  @override
  Widget build(BuildContext context) => const LegacyAdminUnavailableScreen();
}
