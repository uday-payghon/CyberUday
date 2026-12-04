import 'package:flutter/material.dart';

import '../login_screen.dart';
import 'restricted_portal.dart';
import 'legacy_admin_unavailable_screen.dart';
import '../../dev/team_portal/team_demo_screen.dart';
import '../../dev/team_portal/team_demo_workspace.dart';
import '../../dev/portal_demo/cell_demo_screen.dart';
import '../../dev/local_staff/local_staff_integration.dart';
import '../../dev/local_staff/local_staff_workspace.dart';

/// Real operational access is unavailable. Local demo routes have separate gates.
abstract final class PortalRoutes {
  static const gateway = '/portals';
  static const teamDemo = '/portals/team-demo';
  static const cellProposal = '/portals/cyber-cell-proposal';
  static const teamLogin = '/login/team';
  static const cellLogin = '/login/cyber-cell';

  static final Map<String, WidgetBuilder> builders = {
    teamLogin: (_) => const LoginScreen(portal: RestrictedPortal.team),
    cellLogin: (_) => const LoginScreen(portal: RestrictedPortal.cyberCell),
    TeamDemoWorkspace.routeName: (_) => const TeamDemoGate(),
    cellDemoRoute: (_) => const CellDemoGate(),
    '/team/local': (_) => const LocalStaffGate(portal: RestrictedPortal.team),
    '/cyber-cell/local': (_) =>
        const LocalStaffGate(portal: RestrictedPortal.cyberCell),
  };

  static bool _isLegacyAdminRoute(String name) {
    String path;
    try {
      path = Uri.decodeComponent(Uri.parse(name).path).toLowerCase();
    } on FormatException {
      path = name.toLowerCase();
    }
    return RegExp(
      r'^/(admin(?:[/_.-]|$)|login/admin(?:[/_.-]|$))',
    ).hasMatch(path);
  }

  static Route<dynamic>? restrictedRoute(RouteSettings settings) {
    if (!_isLegacyAdminRoute(settings.name ?? '')) return null;
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => const LegacyAdminUnavailableScreen(),
    );
  }

  static List<Route<dynamic>> initialRoutes(String name, Widget citizenLaunch) {
    final denied = restrictedRoute(RouteSettings(name: name));
    if (denied != null) return [denied];
    if (name == '/team/local' &&
        LocalStaffIntegration.instance.portal != RestrictedPortal.team) {
      name = teamLogin;
    }
    if (name == '/cyber-cell/local' &&
        LocalStaffIntegration.instance.portal != RestrictedPortal.cyberCell) {
      name = cellLogin;
    }
    // Reload discards the in-memory demo session. Return to its login URL,
    // without attempting Firebase identity/role verification for the demo.
    if (name == TeamDemoWorkspace.routeName &&
        !TeamDemoWorkspace.instance.active) {
      name = teamLogin;
    }
    if (name == cellDemoRoute && !cellDemoSession.active) {
      name = cellLogin;
    }
    // Old gateway/demo URLs return to the normal citizen launch flow.
    final builder = builders[name];
    if (builder != null) {
      // Dedicated login deep links must not run another launch flow underneath.
      return [
        MaterialPageRoute<void>(
          settings: RouteSettings(name: name),
          builder: builder,
        ),
      ];
    }
    return [
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/'),
        builder: (_) => citizenLaunch,
      ),
    ];
  }

  static void openCitizen(BuildContext context) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.popUntil((route) => route.isFirst);
    } else {
      navigator.pushReplacementNamed('/');
    }
  }

  static void backToGateway(BuildContext context) {
    openCitizen(context);
  }
}
