import 'package:flutter/material.dart';

import '../../core/localization/app_localizations_helper.dart';
import '../../services/localization_service.dart';

/// A compatibility destination, never an authentication or authorization path.
class LegacyAdminUnavailableScreen extends StatelessWidget {
  const LegacyAdminUnavailableScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = appLocalizationsFor(
      LocalizationService.instance.currentLocale.value,
    );
    return Scaffold(
      key: const ValueKey('legacy-admin-unavailable'),
      appBar: AppBar(title: Text(l.portalRestricted)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock_outline, size: 40),
                  const SizedBox(height: 16),
                  Text(l.portalRestriction, textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: () {
                      final navigator = Navigator.of(context);
                      if (navigator.canPop()) {
                        navigator.pop();
                      } else {
                        navigator.pushReplacementNamed('/');
                      }
                    },
                    icon: const Icon(Icons.arrow_back),
                    label: Text(l.portalBackCitizen),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
