import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'portal_routes.dart';

class PortalGatewayScreen extends StatelessWidget {
  const PortalGatewayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.portalGateway)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Brand(),
                  const SizedBox(height: 24),
                  Text(
                    l.portalChoose,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 24),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth >= 900
                          ? (constraints.maxWidth - 32) / 3
                          : constraints.maxWidth;
                      return Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        children: [
                          _PortalCard(
                            width: width,
                            icon: Icons.shield_outlined,
                            title: l.portalCitizen,
                            description: l.portalCitizenDescription,
                            action: l.portalOpenCitizen,
                            onTap: () => PortalRoutes.openCitizen(context),
                          ),
                          _PortalCard(
                            width: width,
                            icon: Icons.groups_outlined,
                            title: l.portalTeam,
                            description: l.portalTeamDescription,
                            badge: l.portalDemo,
                            action: l.portalOpenDemo,
                            onTap: () => Navigator.pushNamed(
                              context,
                              PortalRoutes.teamDemo,
                            ),
                          ),
                          _PortalCard(
                            width: width,
                            icon: Icons.account_balance_outlined,
                            title: l.portalCell,
                            description: l.portalCellDescription,
                            badge: l.portalProposed,
                            action: l.portalOpenProposal,
                            onTap: () => Navigator.pushNamed(
                              context,
                              PortalRoutes.cellProposal,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  _Notice(text: l.portalRestriction),
                  const SizedBox(height: 12),
                  Text(l.portalNoAffiliation),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Image.asset(
        'assets/cyber_uday_mark.png',
        width: 48,
        height: 48,
        excludeFromSemantics: true,
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Text(
          'CYBER UDAY',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    ],
  );
}

class _PortalCard extends StatelessWidget {
  const _PortalCard({
    required this.width,
    required this.icon,
    required this.title,
    required this.description,
    required this.action,
    required this.onTap,
    this.badge,
  });
  final double width;
  final IconData icon;
  final String title, description, action;
  final String? badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              size: 32,
              color: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Text(description),
            if (badge != null) ...[
              const SizedBox(height: 16),
              _Label(text: badge!),
            ],
            const SizedBox(height: 24),
            TextButton.icon(
              onPressed: onTap,
              icon: const Icon(Icons.arrow_forward),
              label: Text(action),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Synthetic view data, never a CyberIncident or trusted authorization record.
/// A future API adapter must provide authorized domain data separately.
enum _SampleIncident { message, account }

class PortalDemoScreen extends StatefulWidget {
  const PortalDemoScreen({super.key, this.collaboration = false});
  final bool collaboration;

  @override
  State<PortalDemoScreen> createState() => _PortalDemoScreenState();
}

class _PortalDemoScreenState extends State<PortalDemoScreen> {
  int _section = 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final cell = widget.collaboration;
    final labels = [
      cell ? l.portalReview : l.portalOverview,
      cell ? l.portalReferrals : l.portalQueue,
      cell ? l.portalEvidence : l.portalActivity,
    ];
    final icons = [
      Icons.space_dashboard_outlined,
      Icons.list_alt_outlined,
      cell ? Icons.folder_outlined : Icons.history,
    ];
    final wide = MediaQuery.sizeOf(context).width >= 900;
    Widget navigation({bool drawer = false}) => ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _Brand(),
        const SizedBox(height: 24),
        for (int i = 0; i < labels.length; i++)
          ListTile(
            leading: Icon(icons[i]),
            title: Text(labels[i]),
            selected: _section == i,
            selectedTileColor: Theme.of(context).colorScheme.secondaryContainer,
            onTap: () {
              setState(() => _section = i);
              if (drawer) Navigator.pop(context);
            },
          ),
        const Divider(height: 32),
        ListTile(
          leading: const Icon(Icons.apps),
          title: Text(l.portalBack),
          onTap: () {
            if (drawer) Navigator.pop(context);
            PortalRoutes.backToGateway(context);
          },
        ),
      ],
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(cell ? l.portalCell : l.portalTeam),
        actions: [
          IconButton(
            tooltip: l.portalBack,
            icon: const Icon(Icons.apps),
            onPressed: () => PortalRoutes.backToGateway(context),
          ),
        ],
      ),
      drawer: wide
          ? null
          : Drawer(child: SafeArea(child: navigation(drawer: true))),
      body: SafeArea(
        child: Row(
          children: [
            if (wide) ...[
              SizedBox(width: 260, child: navigation()),
              const VerticalDivider(width: 1),
            ],
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1000),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Label(text: cell ? l.portalProposed : l.portalDemo),
                        const SizedBox(height: 16),
                        Text(
                          labels[_section],
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 16),
                        _Notice(
                          text: cell
                              ? l.portalNoAffiliation
                              : l.portalDemoNotice,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l.portalRestricted,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(l.portalRestriction),
                        if (cell) ...[
                          const SizedBox(height: 8),
                          Text(l.portalDemoNotice),
                        ],
                        const SizedBox(height: 24),
                        if (_section == 0) ...[
                          Wrap(
                            spacing: 40,
                            runSpacing: 16,
                            children: [
                              _Metric(label: l.portalSampleCount, value: '2'),
                              _Metric(label: l.portalConnections, value: '0'),
                            ],
                          ),
                          const Divider(height: 40),
                        ],
                        if (_section != 2) ...[
                          Text(
                            cell ? l.portalReferrals : l.portalQueue,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 16),
                          for (final sample in _SampleIncident.values)
                            _SampleRow(
                              sample: sample,
                              onOpen: () => _showDetails(context, sample),
                            ),
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            onPressed: null,
                            icon: Icon(
                              cell
                                  ? Icons.send_outlined
                                  : Icons.person_add_outlined,
                            ),
                            label: Text(cell ? l.portalRefer : l.portalAssign),
                          ),
                        ],
                        if (_section == 2 && !cell) ...[
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.list_alt),
                            title: Text(l.portalActivityFirst),
                            subtitle: Text('DEMO-001'),
                          ),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.history),
                            title: Text(l.portalActivitySecond),
                            subtitle: Text('DEMO-002'),
                          ),
                        ],
                        if (_section == 2 && cell) ...[
                          Text(l.portalEvidenceNotice),
                          const SizedBox(height: 16),
                          for (final id in ['DEMO-REF-001', 'DEMO-REF-002'])
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(
                                Icons.insert_drive_file_outlined,
                              ),
                              title: Text(id),
                              subtitle: Text(l.portalProposed),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDetails(BuildContext context, _SampleIncident sample) {
    final l = AppLocalizations.of(context)!;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          sample == _SampleIncident.message ? 'DEMO-001' : 'DEMO-002',
        ),
        scrollable: true,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _Label(text: l.portalDemo),
            const SizedBox(height: 16),
            Text(l.portalDemoNotice),
            const SizedBox(height: 16),
            Text(
              l.portalEvidence,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              sample == _SampleIncident.message
                  ? 'DEMO-REF-001'
                  : 'DEMO-REF-002',
            ),
            const SizedBox(height: 8),
            Text(l.portalEvidenceNotice),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.portalClose),
          ),
        ],
      ),
    );
  }
}

class _SampleRow extends StatelessWidget {
  const _SampleRow({required this.sample, required this.onOpen});
  final _SampleIncident sample;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final first = sample == _SampleIncident.message;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            first ? 'DEMO-001' : 'DEMO-002',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 8),
          Text(
            first ? l.portalPhishing : l.portalAccount,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 24,
            runSpacing: 8,
            children: [
              Text(
                '${l.portalAssignment}: ${first ? l.portalUnassigned : l.portalReviewer}',
              ),
              Text(
                '${l.portalStatus}: ${first ? l.portalPending : l.portalInReview}',
              ),
            ],
          ),
          TextButton.icon(
            onPressed: onOpen,
            icon: const Icon(Icons.visibility_outlined),
            label: Text(l.portalDetails),
          ),
          const Divider(),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});
  final String label, value;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(value, style: Theme.of(context).textTheme.headlineMedium),
      Text(label),
    ],
  );
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(Icons.info_outline, color: Theme.of(context).colorScheme.secondary),
      const SizedBox(width: 12),
      Expanded(child: Text(text)),
    ],
  );
}

class _Label extends StatelessWidget {
  const _Label({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.labelLarge?.copyWith(
      color: Theme.of(context).colorScheme.secondary,
    ),
  );
}
