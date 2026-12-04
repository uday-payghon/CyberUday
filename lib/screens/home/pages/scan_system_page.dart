import 'package:flutter/material.dart';

import '../../../core/localization/app_localizations_helper.dart';
import '../../../models/local_report_draft.dart';
import '../../../services/android_app_inventory.dart';
import '../../../services/localization_service.dart';
import '../citizen_safety_session.dart';
import '../widgets/citizen_learning_widgets.dart';
import '../widgets/premium_citizen_style.dart';
import 'accessible_file_review_page.dart';
import 'android_app_review_page.dart';

class ScanSystemPage extends StatefulWidget {
  const ScanSystemPage({
    super.key,
    this.onOpenScanner,
    this.onCreateReport,
    required this.session,
  });
  final VoidCallback? onOpenScanner;
  final ValueChanged<ScanReportSnapshot>? onCreateReport;
  final CitizenSafetySession session;

  @override
  State<ScanSystemPage> createState() => _ScanSystemPageState();
}

class _ScanSystemPageState extends State<ScanSystemPage> {
  bool _mobile = false;

  @override
  Widget build(BuildContext context) {
    final locales = LocalizationService.instance;
    final l = appLocalizationsFor(locales.currentLocale.value);
    final title = _mobile ? l.premiumMobile : l.premiumPc;
    final nativeReview = _mobile && AndroidAppInventory.available;
    final sessionActive = widget.session.active;
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 72),
      children: [
        Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CitizenSectionTitle(
                  locales.translate('scan_system'),
                  subtitle: nativeReview
                      ? l.deviceReviewScope
                      : l.premiumDeviceLimit,
                ),
                const SizedBox(height: 20),
                SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: false,
                      icon: const Icon(Icons.laptop),
                      label: Text(l.premiumPc),
                    ),
                    ButtonSegment(
                      value: true,
                      icon: const Icon(Icons.phone_android),
                      label: Text(l.premiumMobile),
                    ),
                  ],
                  selected: {_mobile},
                  onSelectionChanged: (value) =>
                      setState(() => _mobile = value.single),
                ),
                const SizedBox(height: 16),
                CitizenSurface(
                  background: _mobile
                      ? CitizenPalette.paleBlue
                      : CitizenPalette.aqua,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final illustration = _mobile
                          ? const _MobileIllustration()
                          : Image.asset(
                              'assets/premium_security_laptop.png',
                              fit: BoxFit.contain,
                              excludeFromSemantics: true,
                            );
                      final details = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            nativeReview
                                ? l.deviceReviewPrivacy
                                : _mobile
                                ? l.deviceReviewUnavailable
                                : l.premiumPcIntro,
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (nativeReview)
                                FilledButton.icon(
                                  icon: const Icon(Icons.fact_check_outlined),
                                  onPressed: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => AndroidAppReviewPage(
                                        sessionActive: sessionActive,
                                      ),
                                    ),
                                  ),
                                  label: Text(l.permissionCenterTitle),
                                ),
                              if (nativeReview)
                                OutlinedButton.icon(
                                  icon: const Icon(
                                    Icons.snippet_folder_outlined,
                                  ),
                                  onPressed: () async {
                                    final snapshot = await Navigator.of(context)
                                        .push<ScanReportSnapshot>(
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                AccessibleFileReviewPage(
                                                  sessionActive: sessionActive,
                                                  canDraft:
                                                      widget.onCreateReport !=
                                                      null,
                                                ),
                                          ),
                                        );
                                    if (mounted &&
                                        sessionActive.value &&
                                        snapshot != null) {
                                      widget.onCreateReport?.call(snapshot);
                                    }
                                  },
                                  label: Text(l.fileReviewTitle),
                                ),
                              if (widget.onOpenScanner != null)
                                FilledButton.icon(
                                  icon: const Icon(Icons.radar_rounded),
                                  onPressed: widget.onOpenScanner,
                                  label: Text(l.premiumCheckFile),
                                ),
                              OutlinedButton.icon(
                                icon: const Icon(Icons.checklist_rounded),
                                onPressed: () => showSafetyChecklist(
                                  context,
                                  l,
                                  widget.session,
                                  title: l.premiumDeviceSettings,
                                  habits: _mobile
                                      ? const [
                                          SafetyHabit.updates,
                                          SafetyHabit.lock,
                                          SafetyHabit.recovery,
                                        ]
                                      : const [
                                          SafetyHabit.updates,
                                          SafetyHabit.passwords,
                                          SafetyHabit.twoFactor,
                                        ],
                                ),
                                label: Text(l.premiumDeviceSettings),
                              ),
                            ],
                          ),
                        ],
                      );
                      return constraints.maxWidth >= 570
                          ? Row(
                              children: [
                                Expanded(child: details),
                                const SizedBox(width: 12),
                                SizedBox(
                                  width: constraints.maxWidth * .36,
                                  height: 180,
                                  child: illustration,
                                ),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SizedBox(height: 126, child: illustration),
                                const SizedBox(height: 14),
                                details,
                              ],
                            );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MobileIllustration extends StatelessWidget {
  const _MobileIllustration();
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Center(
      child: AspectRatio(
        aspectRatio: .57,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: CitizenPalette.ink,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Color(0x40275B90),
                blurRadius: 18,
                offset: Offset(3, 7),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: const LinearGradient(
                  colors: [Colors.white, Color(0xFFB7E4E5)],
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.verified_user_rounded,
                  color: CitizenPalette.teal,
                  size: 32,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
