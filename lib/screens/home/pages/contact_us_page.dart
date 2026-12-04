import 'package:flutter/material.dart';

import '../../../core/localization/app_localizations_helper.dart';
import '../../../services/localization_service.dart';
import '../../profile/profile_panels.dart';
import '../widgets/home_shared_widgets.dart';

class ContactUsPage extends StatelessWidget {
  const ContactUsPage({super.key, this.onEmergency});
  final VoidCallback? onEmergency;

  @override
  Widget build(BuildContext context) {
    final locale = LocalizationService.instance;
    final l = appLocalizationsFor(locale.currentLocale.value);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 72),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HeroBanner(
                  title: locale.translate('contact_us'),
                  subtitle: l.citizenContactNotice,
                  icon: Icons.support_agent_outlined,
                ),
                const SizedBox(height: 16),
                ProfileHelpPanel(l, onEmergency: onEmergency),
                const SizedBox(height: 16),
                ProfilePanel(
                  title: l.profWebsite,
                  icon: Icons.public,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => openProfileLink(
                          context,
                          l,
                          Uri.https('cyberuday.in'),
                        ),
                        icon: const Icon(Icons.open_in_new),
                        label: const Text('cyberuday.in'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
