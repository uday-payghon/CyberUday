import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/cyber_design_system.dart';
import '../../core/localization/app_localizations_helper.dart';
import '../../l10n/app_localizations.dart';
import '../../screens/login_screen.dart';
import '../../screens/portals/restricted_portal.dart';
import '../../services/localization_service.dart';
import '../../services/referrals/referral_repository.dart';
import '../../core/localization/referral_error_localizer.dart';
import '../team_portal/team_demo_labels.dart';
import '../team_portal/team_demo_workspace.dart';
import 'demo_referral_store.dart';

final cellDemoSession = CellDemoSession(TeamDemoWorkspace.instance.referrals);
const cellDemoRoute = '/cyber-cell/demo';

extension ReferralLabels on AppLocalizations {
  String referralStatus(DemoReferralStatus status) => switch (status) {
    DemoReferralStatus.pending => cpPending,
    DemoReferralStatus.reviewing => cpReviewing,
    DemoReferralStatus.informationRequested => cpInformationRequested,
    DemoReferralStatus.reviewed => cpReviewed,
  };
}

/// Both portals render the same referral events, including review responses.
class DemoReferralHistory extends StatelessWidget {
  const DemoReferralHistory({super.key, required this.store, this.incidentId});
  final ReferralRepository<DemoReferral, DemoReferralEvent> store;
  final String? incidentId;
  @override
  Widget build(BuildContext context) {
    final l = appLocalizationsFor(
      LocalizationService.instance.currentLocale.value,
    );
    final events = store.cachedActivity.where(
      (e) => incidentId == null || e.incidentId == incidentId,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.cpHistory, style: Theme.of(context).textTheme.titleMedium),
        if (events.isEmpty) Text(l.teamNoActivity),
        for (final event in events)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.history),
            title: Text(
              '${event.incidentId} · ${l.referralStatus(event.status)}',
            ),
            subtitle: Text(
              '${event.status == DemoReferralStatus.pending ? l.cpSubmittedBy : l.cpIdentity} · '
              '${DateFormat.yMd(l.localeName).add_Hm().format(event.at.toLocal())}',
            ),
          ),
      ],
    );
  }
}

class CellDemoGate extends StatelessWidget {
  const CellDemoGate({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: cellDemoSession,
    builder: (context, _) => cellDemoSession.active
        ? const _CellWorkspace()
        : const LoginScreen(portal: RestrictedPortal.cyberCell),
  );
}

class _CellWorkspace extends StatefulWidget {
  const _CellWorkspace();
  @override
  State<_CellWorkspace> createState() => _CellWorkspaceState();
}

class _CellWorkspaceState extends State<_CellWorkspace> {
  int section = 0;
  String? selectedId;
  ReferralRepository<DemoReferral, DemoReferralEvent> get store =>
      cellDemoSession.repository;
  bool _busy = false;
  void select(int index) => setState(() {
    section = index;
    selectedId = null;
  });
  Future<void> review(DemoReferralStatus status) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await cellDemoSession.reviewUsingRepository(selectedId!, status);
    } on ReferralException catch (error) {
      if (!mounted) return;
      final l = appLocalizationsFor(
        LocalizationService.instance.currentLocale.value,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localizedReferralFailure(l, error.failure))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      store,
      LocalizationService.instance.currentLocale,
    ]),
    builder: (context, _) {
      final l = appLocalizationsFor(
        LocalizationService.instance.currentLocale.value,
      );
      final wide = MediaQuery.sizeOf(context).width >= 1100;
      final labels = [l.portalOverview, l.cpReferrals, l.cpHistory];
      Widget navigation(bool drawer) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'CYBER UDAY',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 24),
          for (var i = 0; i < labels.length; i++)
            ListTile(
              key: ValueKey('cell-nav-$i'),
              leading: Icon(
                [
                  Icons.space_dashboard_outlined,
                  Icons.inbox_outlined,
                  Icons.history,
                ][i],
              ),
              title: Text(labels[i]),
              selected: section == i,
              onTap: () {
                select(i);
                if (drawer) Navigator.pop(context);
              },
            ),
        ],
      );
      final referral = selectedId == null
          ? null
          : store.cachedReferral(selectedId!);
      return Theme(
        data: CyberTheme.lightTheme,
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              l.cpWorkspace,
              style: const TextStyle(fontSize: 16),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              if (_busy)
                const Padding(
                  padding: EdgeInsets.all(18),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              const CyberLanguageButton(),
              IconButton(
                tooltip: l.teamSignOut,
                icon: const Icon(Icons.logout),
                onPressed: () {
                  final navigator = Navigator.of(context);
                  cellDemoSession.signOut();
                  navigator.pushNamedAndRemoveUntil(
                    RestrictedPortal.cyberCell.routeName,
                    (_) => false,
                  );
                },
              ),
            ],
          ),
          drawer: wide
              ? null
              : Drawer(child: SafeArea(child: navigation(true))),
          body: SafeArea(
            child: Row(
              children: [
                if (wide) ...[
                  SizedBox(width: 240, child: navigation(false)),
                  const VerticalDivider(width: 1),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        color: CyberColors.infoContainer,
                        padding: const EdgeInsets.all(16),
                        child: Text(l.cpDemoNotice),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.cpIdentity),
                              const SizedBox(height: 8),
                              Text(l.cpSessionNotice),
                              const SizedBox(height: 24),
                              if (referral != null) ...[
                                TextButton.icon(
                                  onPressed: () => select(1),
                                  icon: const Icon(Icons.arrow_back),
                                  label: Text(l.cpBackInbox),
                                ),
                                Text(
                                  referral.incident.incidentId,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.headlineSmall,
                                ),
                                Text(l.category(referral.incident.category)),
                                Text(l.referralStatus(referral.status)),
                                const Divider(height: 32),
                                Text(
                                  l.teamAnalysis,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                Text(
                                  '${l.teamSeverity}: ${l.verdict(referral.incident.severity)} · ${l.analysis(referral.incident.analysisStatus)}',
                                ),
                                Text(l.teamSyntheticAnalysis),
                                Text(l.teamUncertainty),
                                const SizedBox(height: 16),
                                Text(
                                  l.portalEvidence,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                Text(l.portalEvidenceNotice),
                                for (final evidence
                                    in referral.incident.evidenceReferences)
                                  ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: const Icon(
                                      Icons.description_outlined,
                                    ),
                                    title: Text(evidence.evidenceId),
                                    subtitle: Text(l.teamUnknown),
                                  ),
                                const SizedBox(height: 16),
                                Wrap(
                                  spacing: 12,
                                  runSpacing: 12,
                                  children: [
                                    FilledButton(
                                      onPressed:
                                          !_busy &&
                                              (referral.status ==
                                                      DemoReferralStatus
                                                          .pending ||
                                                  referral.status ==
                                                      DemoReferralStatus
                                                          .informationRequested)
                                          ? () => review(
                                              DemoReferralStatus.reviewing,
                                            )
                                          : null,
                                      child: Text(l.cpStartReview),
                                    ),
                                    OutlinedButton(
                                      onPressed:
                                          !_busy &&
                                              referral.status ==
                                                  DemoReferralStatus.reviewing
                                          ? () => review(
                                              DemoReferralStatus
                                                  .informationRequested,
                                            )
                                          : null,
                                      child: Text(l.cpRequestInfo),
                                    ),
                                    OutlinedButton(
                                      onPressed:
                                          !_busy &&
                                              referral.status ==
                                                  DemoReferralStatus.reviewing
                                          ? () => review(
                                              DemoReferralStatus.reviewed,
                                            )
                                          : null,
                                      child: Text(l.cpCompleteReview),
                                    ),
                                  ],
                                ),
                                const Divider(height: 32),
                                DemoReferralHistory(
                                  store: store,
                                  incidentId: selectedId,
                                ),
                              ] else if (section == 2)
                                DemoReferralHistory(store: store)
                              else ...[
                                Text(
                                  labels[section],
                                  style: Theme.of(
                                    context,
                                  ).textTheme.headlineSmall,
                                ),
                                const SizedBox(height: 24),
                                if (section == 0) ...[
                                  Wrap(
                                    spacing: 32,
                                    runSpacing: 16,
                                    children: [
                                      for (final status
                                          in DemoReferralStatus.values)
                                        InkWell(
                                          onTap: () => select(1),
                                          child: Padding(
                                            padding: const EdgeInsets.all(8),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  '${store.cachedReferrals.where((r) => r.status == status).length}',
                                                  style: Theme.of(
                                                    context,
                                                  ).textTheme.headlineMedium,
                                                ),
                                                Text(l.referralStatus(status)),
                                              ],
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const Divider(height: 32),
                                ],
                                Text(
                                  '${l.cpReferralsCount}: ${store.cachedReferrals.length}',
                                ),
                                if (store.cachedReferrals.isEmpty)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 24,
                                    ),
                                    child: Text(l.cpEmpty),
                                  ),
                                for (final item in store.cachedReferrals)
                                  ListTile(
                                    key: ValueKey(
                                      'cell-referral-${item.incident.incidentId}',
                                    ),
                                    contentPadding: EdgeInsets.zero,
                                    title: Text(item.incident.incidentId),
                                    subtitle: Text(
                                      '${l.category(item.incident.category)} · ${l.referralStatus(item.status)}',
                                    ),
                                    trailing: const Icon(Icons.chevron_right),
                                    onTap: () => setState(
                                      () =>
                                          selectedId = item.incident.incidentId,
                                    ),
                                  ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
