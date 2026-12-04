import 'package:flutter/material.dart';
import '../../models/api_referral.dart';
import '../../screens/login_screen.dart';
import '../../screens/portals/restricted_portal.dart';
import '../../services/referrals/referral_repository.dart';
import 'local_staff_integration.dart';

class LocalStaffGate extends StatelessWidget {
  const LocalStaffGate({super.key, required this.portal});
  final RestrictedPortal portal;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: LocalStaffIntegration.instance,
    builder: (_, _) => LocalStaffIntegration.instance.portal == portal
        ? _Workspace(portal: portal)
        : LoginScreen(portal: portal),
  );
}

class _Workspace extends StatefulWidget {
  const _Workspace({required this.portal});
  final RestrictedPortal portal;
  @override
  State<_Workspace> createState() => _WorkspaceState();
}

class _WorkspaceState extends State<_Workspace> {
  final integration = LocalStaffIntegration.instance;
  List<ApiReferral> records = [];
  List<ApiReferralActivity> history = [];
  ApiReferral? selected;
  bool busy = false;
  String message = '';
  bool get team => widget.portal == RestrictedPortal.team;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => perform(load));
  }

  Future<void> load() async {
    records = await integration.repository.list();
    final id = selected?.referralId;
    selected =
        records.where((r) => r.referralId == id).firstOrNull ??
        records.firstOrNull;
    history = selected == null
        ? []
        : await integration.repository.history(selected!.referralId);
  }

  Future<void> perform(Future<void> Function() action) async {
    if (busy) return;
    setState(() {
      busy = true;
      message = '';
    });
    try {
      await integration.revalidate(widget.portal);
      await action();
      if (mounted) setState(() => message = 'Confirmed by local backend');
    } catch (error) {
      if (error is LocalStaffAccessDenied ||
          (error is ReferralException &&
              {
                ReferralFailure.forbidden,
                ReferralFailure.unauthorized,
                ReferralFailure.identityRequired,
              }.contains(error.failure))) {
        records = [];
        selected = null;
        history = [];
        await integration.signOut();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Local access denied. Sign in with an active, scoped test account.',
              ),
            ),
          );
        }
      } else if (mounted) {
        setState(
          () => message = error is ReferralException
              ? 'Request rejected: ${error.failure.name}'
              : 'Local service unavailable. No success confirmed.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> change(
    Future<ApiReferral> Function(ChangeReferralRequest) operation,
  ) async {
    final record = selected;
    if (record == null) return;
    selected = await operation(
      ChangeReferralRequest(
        record.referralId,
        expectedVersion: record.workflowVersion,
        idempotencyKey: newReferralIdempotencyKey(),
      ),
    );
    await load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        team ? 'Local Team operations' : 'Local collaboration review',
      ),
      actions: [
        IconButton(
          tooltip: 'Sign out local account',
          icon: const Icon(Icons.logout),
          onPressed: () async {
            final navigator = Navigator.of(context);
            await integration.signOut();
            if (navigator.mounted) {
              navigator.pushNamedAndRemoveUntil(
                team ? '/login/team' : '/login/cyber-cell',
                (_) => false,
              );
            }
          },
        ),
      ],
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'LOCAL INTEGRATION - synthetic accounts and PostgreSQL only. No government affiliation.',
              ),
              Text(integration.account),
              if (integration.passkeysAvailable)
                Wrap(
                  spacing: 12,
                  children: [
                    OutlinedButton.icon(
                      icon: const Icon(Icons.key),
                      onPressed: busy
                          ? null
                          : () => perform(integration.enrollPasskey),
                      label: const Text('Enroll local passkey'),
                    ),
                    TextButton(
                      onPressed: busy
                          ? null
                          : () => perform(integration.revokePasskeys),
                      child: const Text('Revoke local passkeys'),
                    ),
                    const Text(
                      'Enrollment/recovery requires password sign-in within 5 minutes.',
                    ),
                  ],
                ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  OutlinedButton.icon(
                    onPressed: busy ? null : () => perform(load),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reload authorized records'),
                  ),
                  if (team)
                    FilledButton.icon(
                      onPressed: busy
                          ? null
                          : () => perform(() async {
                              final incident =
                                  integration.access!.teamIncidents.first;
                              selected = await integration.repository.create(
                                CreateReferralRequest(
                                  incident,
                                  idempotencyKey: newReferralIdempotencyKey(),
                                ),
                              );
                              await load();
                            }),
                      icon: const Icon(Icons.send_outlined),
                      label: const Text('Create local test referral'),
                    ),
                ],
              ),
              if (busy) const LinearProgressIndicator(),
              if (message.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    message,
                    key: const Key('local-operation-result'),
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                'Authorized referrals: ${records.length}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (!busy && records.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'No referral records in your server-authorized scope.',
                  ),
                ),
              for (final record in records)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(record.referralId),
                  subtitle: Text(
                    'Status: ${record.status.name} - Analysis: ${record.analysisStatus.name} / ${record.severity.name}',
                  ),
                  selected: selected?.referralId == record.referralId,
                  onTap: busy
                      ? null
                      : () => perform(() async {
                          selected = record;
                          await load();
                        }),
                  trailing: const Icon(Icons.chevron_right),
                ),
              if (selected case final record?) ...[
                const Divider(height: 32),
                Text(
                  'Case review',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                SelectableText('Incident: ${record.incidentId}'),
                Text('Server status: ${record.status.name}'),
                Text('Workflow version: ${record.workflowVersion}'),
                Text('Operational priority: ${record.priority.name}'),
                Text(
                  'Analysis: ${record.analysisStatus.name} - Severity: ${record.severity.name}',
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    if (!team)
                      OutlinedButton(
                        onPressed: busy
                            ? null
                            : () => perform(
                                () =>
                                    change(integration.repository.startReview),
                              ),
                        child: const Text('Start local review'),
                      ),
                    if (!team)
                      FilledButton(
                        onPressed: busy
                            ? null
                            : () => perform(
                                () => change(
                                  integration.repository.requestInformation,
                                ),
                              ),
                        child: const Text('Request local information'),
                      ),
                    if (team)
                      FilledButton(
                        onPressed: busy
                            ? null
                            : () => perform(
                                () => change(
                                  integration.repository.recordResponse,
                                ),
                              ),
                        child: const Text('Record local response'),
                      ),
                  ],
                ),
                const Divider(height: 32),
                Text(
                  'Server activity: ${history.length}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                for (final event in history)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(event.action.name),
                    subtitle: Text(
                      '${event.status.name} - ${event.occurredAt.toIso8601String()}',
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
