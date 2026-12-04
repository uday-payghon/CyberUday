import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/cyber_design_system.dart';
import '../../core/localization/app_localizations_helper.dart';
import '../../l10n/app_localizations.dart';
import '../../models/cyber_incident.dart';
import '../../models/threat_analysis.dart';
import '../../screens/login_screen.dart';
import '../../screens/portals/restricted_portal.dart';
import '../../services/localization_service.dart';
import 'team_demo_labels.dart';
import 'team_demo_workspace.dart';
import '../portal_demo/cell_demo_screen.dart';
import '../portal_demo/demo_referral_store.dart';
import '../../services/referrals/referral_repository.dart';
import '../../core/localization/referral_error_localizer.dart';

/// Every entry, including a direct deep link, checks the build gate AND the
/// independent transient demo session. Firebase identity cannot satisfy this.
class TeamDemoGate extends StatelessWidget {
  const TeamDemoGate({super.key, this.workspace});
  final TeamDemoWorkspace? workspace;

  @override
  Widget build(BuildContext context) {
    final state = workspace ?? TeamDemoWorkspace.instance;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => !teamDemoEnabled || !state.active
          ? const LoginScreen(portal: RestrictedPortal.team)
          : _TeamWorkspace(state: state),
    );
  }
}

enum _Section { overview, queue, mine, activity, analytics, members }

class _TeamWorkspace extends StatefulWidget {
  const _TeamWorkspace({required this.state});
  final TeamDemoWorkspace state;
  @override
  State<_TeamWorkspace> createState() => _TeamWorkspaceState();
}

class _TeamWorkspaceState extends State<_TeamWorkspace> {
  _Section _section = _Section.overview;
  String? _selectedId;
  bool _referralBusy = false;
  final _search = TextEditingController();
  CyberIncidentLifecycleStatus? _status;
  ThreatVerdict? _severity;
  String _assignment = 'all';
  DemoCaseSort _sort = DemoCaseSort.newest;
  TeamDemoWorkspace get state => widget.state;
  AppLocalizations get l =>
      appLocalizationsFor(LocalizationService.instance.currentLocale.value);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String sectionName(_Section section) => switch (section) {
    _Section.overview => l.portalOverview,
    _Section.queue => l.portalQueue,
    _Section.mine => l.teamMyAssignments,
    _Section.activity => l.portalActivity,
    _Section.analytics => l.teamAnalytics,
    _Section.members => l.teamMembers,
  };
  static const sectionIcons = [
    Icons.space_dashboard_outlined,
    Icons.list_alt,
    Icons.assignment_ind_outlined,
    Icons.history,
    Icons.bar_chart,
    Icons.groups_outlined,
  ];

  void select(_Section section) => setState(() {
    _section = section;
    _selectedId = null;
    if (section == _Section.mine) {
      _assignment = 'all';
      _status = null;
      _severity = null;
      _search.clear();
    }
  });
  void openCase(DemoTeamCase item) =>
      setState(() => _selectedId = item.incident.incidentId);
  String time(DateTime at) =>
      DateFormat.MMMd(l.localeName).add_Hm().format(at.toLocal());

  void result(DemoMutationResult value) {
    final text = switch (value) {
      DemoMutationResult.applied => l.teamSaved,
      DemoMutationResult.unchanged => l.teamUnchanged,
      DemoMutationResult.invalidTransition => l.teamInvalidTransition,
      DemoMutationResult.invalidNote => l.teamInvalidNote,
      DemoMutationResult.unavailable => l.teamUnavailable,
    };
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> referCase(String id) async {
    if (_referralBusy || !state.active) return;
    setState(() => _referralBusy = true);
    try {
      await state.referralRepository.create(
        CreateReferralRequest(id, idempotencyKey: newReferralIdempotencyKey()),
      );
      if (mounted && state.active) result(DemoMutationResult.applied);
    } on ReferralException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizedReferralFailure(l, error.failure))),
        );
      }
    } finally {
      if (mounted) setState(() => _referralBusy = false);
    }
  }

  Future<void> reset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.teamReset),
        content: Text(l.teamResetConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.shareNotNow),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.teamResetAction),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() {
      _selectedId = null;
      _search.clear();
      _status = null;
      _severity = null;
      _assignment = 'all';
    });
    state.reset();
  }

  void signOut() {
    final navigator = Navigator.of(context);
    state.signOut();
    navigator.pushNamedAndRemoveUntil(
      RestrictedPortal.team.routeName,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String>(
    valueListenable: LocalizationService.instance.currentLocale,
    builder: (context, _, child) {
      final wide = MediaQuery.sizeOf(context).width >= 1100;
      Widget navigation(bool drawer) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Image.asset(
                'assets/cyber_uday_mark.png',
                width: 40,
                height: 40,
                excludeFromSemantics: true,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'CYBER UDAY',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          for (final section in _Section.values)
            ListTile(
              key: ValueKey('team-nav-${section.name}'),
              selected: _section == section && _selectedId == null,
              selectedTileColor: CyberColors.infoContainer,
              leading: Icon(sectionIcons[section.index]),
              title: Text(sectionName(section)),
              onTap: () {
                select(section);
                if (drawer) Navigator.pop(context);
              },
            ),
          const Divider(height: 32),
          ListTile(
            leading: const Icon(Icons.restore),
            title: Text(l.teamReset),
            onTap: () {
              if (drawer) Navigator.pop(context);
              reset();
            },
          ),
        ],
      );
      final selected = _selectedId == null
          ? null
          : state.findCase(_selectedId!);
      return Theme(
        data: CyberTheme.lightTheme,
        child: Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.teamWorkspace,
                  style: const TextStyle(fontSize: 16),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  l.teamDemoMode,
                  style: const TextStyle(
                    fontSize: 12,
                    color: CyberColors.brandAccent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            actions: [
              const CyberLanguageButton(),
              IconButton(
                tooltip: l.teamNotifications,
                icon: Badge(
                  isLabelVisible: state.unread > 0,
                  label: Text('${state.unread}'),
                  child: const Icon(Icons.notifications_none),
                ),
                onPressed: () {
                  select(_Section.activity);
                  state.markActivityRead();
                },
              ),
              PopupMenuButton<String>(
                tooltip: l.teamIdentity,
                icon: const Icon(Icons.account_circle_outlined),
                onSelected: (_) => signOut(),
                itemBuilder: (_) => [
                  PopupMenuItem<String>(
                    enabled: false,
                    child: Text(l.teamIdentity),
                  ),
                  PopupMenuItem<String>(
                    value: 'out',
                    child: Text(l.teamSignOut),
                  ),
                ],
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        child: Text(
                          '${l.teamIdentity}\n${l.teamDemoNotice}',
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.all(wide ? 24 : 16),
                          child: FocusTraversalGroup(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (selected != null)
                                  _caseDetail(selected)
                                else ...[
                                  Text(
                                    sectionName(_section),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.headlineSmall,
                                  ),
                                  const SizedBox(height: 24),
                                  switch (_section) {
                                    _Section.overview => _overview(),
                                    _Section.queue || _Section.mine => _queue(),
                                    _Section.activity => Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _activity(state.activity),
                                        const Divider(height: 32),
                                        DemoReferralHistory(
                                          store: state.referralRepository,
                                        ),
                                      ],
                                    ),
                                    _Section.analytics => _analytics(),
                                    _Section.members => _members(),
                                  },
                                ],
                              ],
                            ),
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

  Widget _overview() {
    final records = state.cases;
    final metrics = <(String, int, VoidCallback)>[
      (l.teamTotal, records.length, () => _filterQueue()),
      (
        l.teamTriage,
        records
            .where(
              (c) =>
                  c.incident.lifecycleStatus ==
                  CyberIncidentLifecycleStatus.created,
            )
            .length,
        () => _filterQueue(status: CyberIncidentLifecycleStatus.created),
      ),
      (
        l.teamReview,
        records
            .where(
              (c) =>
                  c.incident.lifecycleStatus ==
                  CyberIncidentLifecycleStatus.underReview,
            )
            .length,
        () => _filterQueue(status: CyberIncidentLifecycleStatus.underReview),
      ),
      (
        l.teamHighPriority,
        records.where((c) => c.priority != DemoPriority.routine).length,
        () => _filterQueue(prioritySort: true),
      ),
      (
        l.teamAssigned,
        records.where((c) => c.assignee != null).length,
        () => select(_Section.members),
      ),
      (
        l.teamResolved,
        records
            .where(
              (c) =>
                  c.incident.lifecycleStatus ==
                  CyberIncidentLifecycleStatus.resolved,
            )
            .length,
        () => _filterQueue(status: CyberIncidentLifecycleStatus.resolved),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            for (final (index, metric) in metrics.indexed)
              SizedBox(
                key: ValueKey('team-metric-$index'),
                width: 160,
                child: InkWell(
                  onTap: metric.$3,
                  borderRadius: BorderRadius.circular(4),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${metric.$2}',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        Text(metric.$1),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        const Divider(height: 40),
        _heading(l.teamHighPriority),
        _caseList(
          state.queryCases(sort: DemoCaseSort.priority).take(3).toList(),
        ),
        const Divider(height: 32),
        _heading(l.teamRecent),
        _activity(state.activity.take(3).toList()),
        if (state.referralRepository.cachedReferrals.isNotEmpty) ...[
          const Divider(height: 32),
          DemoReferralHistory(store: state.referralRepository),
        ],
        const Divider(height: 32),
        _breakdown(l.teamCategories, [
          for (final category in CyberIncidentCategory.values)
            (
              l.category(category),
              records.where((c) => c.incident.category == category).length,
            ),
        ]),
        const SizedBox(height: 24),
        _workload(),
      ],
    );
  }

  void _filterQueue({
    CyberIncidentLifecycleStatus? status,
    bool prioritySort = false,
  }) => setState(() {
    _section = _Section.queue;
    _selectedId = null;
    _status = status;
    _severity = null;
    _assignment = 'all';
    _search.clear();
    _sort = prioritySort ? DemoCaseSort.priority : DemoCaseSort.newest;
  });

  Widget _queue() {
    final records = state.queryCases(
      query: _search.text,
      titleFor: l.scenario,
      status: _status,
      severity: _severity,
      mineOnly: _section == _Section.mine,
      unassignedOnly: _assignment == 'unassigned',
      assignee: _assignment == 'all' || _assignment == 'unassigned'
          ? null
          : DemoMember.values.byName(_assignment),
      sort: _sort,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _search,
          decoration: InputDecoration(
            labelText: l.teamSearch,
            prefixIcon: const Icon(Icons.search),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _filter<CyberIncidentLifecycleStatus?>(
              key: const ValueKey('team-filter-status'),
              label: l.portalStatus,
              value: _status,
              options: [
                (null, l.teamAny),
                for (final v in demoLifecycleStates) (v, l.lifecycle(v)),
              ],
              onChanged: (v) => setState(() => _status = v),
            ),
            _filter<ThreatVerdict?>(
              key: const ValueKey('team-filter-severity'),
              label: l.teamSeverity,
              value: _severity,
              options: [
                (null, l.teamAny),
                for (final v in ThreatVerdict.values) (v, l.verdict(v)),
              ],
              onChanged: (v) => setState(() => _severity = v),
            ),
            if (_section != _Section.mine)
              _filter<String>(
                label: l.portalAssignment,
                value: _assignment,
                options: [
                  ('all', l.teamAny),
                  ('unassigned', l.portalUnassigned),
                  for (final v in DemoMember.values) (v.name, l.member(v)),
                ],
                onChanged: (v) => setState(() => _assignment = v!),
              ),
            _filter<DemoCaseSort>(
              label: l.teamCreated,
              value: _sort,
              options: [
                (DemoCaseSort.newest, l.teamNewest),
                (DemoCaseSort.oldest, l.teamOldest),
                (DemoCaseSort.priority, l.teamPrioritySort),
              ],
              onChanged: (v) => setState(() => _sort = v!),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          '${records.length} / ${state.cases.length}',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        _caseList(records),
      ],
    );
  }

  Widget _filter<T>({
    Key? key,
    required String label,
    required T value,
    required List<(T, String)> options,
    required ValueChanged<T?> onChanged,
  }) => SizedBox(
    width: 210,
    child: DropdownButtonFormField<T>(
      key: key ?? ValueKey('$label-$value'),
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final option in options)
          DropdownMenuItem<T>(
            value: option.$1,
            child: Text(
              option.$2,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: onChanged,
    ),
  );

  Widget _caseList(List<DemoTeamCase> records) {
    if (records.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Text(l.teamEmpty),
      );
    }
    return Column(
      children: [
        for (final item in records)
          InkWell(
            key: ValueKey('team-case-${item.incident.incidentId}'),
            onTap: () => openCase(item),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.incident.incidentId,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                        Text(
                          l.scenario(item.scenario),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 16,
                          runSpacing: 8,
                          children: [
                            Text(
                              '${l.teamPriority}: ${l.priority(item.priority)}',
                            ),
                            Text(
                              '${l.teamSeverity}: ${l.verdict(item.incident.severity)}',
                              style: TextStyle(
                                color:
                                    item.incident.severity == ThreatVerdict.high
                                    ? CyberColors.danger
                                    : CyberColors.textSecondary,
                              ),
                            ),
                            Text(l.lifecycle(item.incident.lifecycleStatus)),
                            Text(l.member(item.assignee)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${l.teamCreated}: ${time(item.incident.createdAt)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l.teamOpenCase,
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () => openCase(item),
                  ),
                ],
              ),
            ),
          ),
        const Divider(height: 1),
      ],
    );
  }

  Widget _caseDetail(DemoTeamCase item) {
    final incident = item.incident;
    final events = state.activity
        .where((e) => e.caseId == incident.incidentId)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: () => select(_Section.queue),
          icon: const Icon(Icons.arrow_back),
          label: Text(l.teamBackQueue),
        ),
        const SizedBox(height: 8),
        Text(
          incident.incidentId,
          style: Theme.of(context).textTheme.labelLarge,
        ),
        Text(
          l.scenario(item.scenario),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 24,
          runSpacing: 12,
          children: [
            Text('${l.teamCategories}: ${l.category(incident.category)}'),
            Text(l.teamManualSource),
            Text('${l.teamCreated}: ${time(incident.createdAt)}'),
            Text('${l.teamUpdated}: ${time(incident.updatedAt)}'),
          ],
        ),
        const Divider(height: 32),
        _heading(l.teamAnalysis),
        Text(
          '${l.teamSeverity}: ${l.verdict(incident.severity)} · ${l.analysis(incident.analysisStatus)}',
        ),
        const SizedBox(height: 8),
        Text(l.teamSyntheticAnalysis),
        if (incident.analysisStatus != IncidentAnalysisStatus.complete) ...[
          const SizedBox(height: 8),
          Text(l.teamUncertainty),
        ],
        const SizedBox(height: 12),
        SelectableText(incident.analysis!.requestId),
        const Divider(height: 32),
        _WorkflowEditor(
          key: ValueKey(
            '${incident.incidentId}-${incident.updatedAt.toIso8601String()}',
          ),
          item: item,
          l: l,
          onApply: (member, status, priority) => result(
            state.applyWorkflow(
              incident.incidentId,
              assignee: member,
              status: status,
              priority: priority,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            OutlinedButton.icon(
              onPressed:
                  incident.lifecycleStatus ==
                      CyberIncidentLifecycleStatus.underReview
                  ? () => result(
                      state.applyWorkflow(
                        incident.incidentId,
                        assignee: item.assignee,
                        status: CyberIncidentLifecycleStatus
                            .additionalInformationRequired,
                        priority: item.priority,
                      ),
                    )
                  : null,
              icon: const Icon(Icons.help_outline),
              label: Text(l.teamMoreInfo),
            ),
            OutlinedButton.icon(
              onPressed:
                  item.escalated ||
                      incident.lifecycleStatus ==
                          CyberIncidentLifecycleStatus.resolved
                  ? null
                  : () => result(state.escalate(incident.incidentId)),
              icon: const Icon(Icons.flag_outlined),
              label: Text(l.teamEscalate),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(l.teamNotTransmitted),
        if (cellDemoEnabled) ...[
          const Divider(height: 32),
          Text(l.cpSessionNotice),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const ValueKey('team-refer-cell'),
            onPressed:
                _referralBusy ||
                    state.referralRepository.cachedReferral(
                          incident.incidentId,
                        ) !=
                        null ||
                    incident.lifecycleStatus ==
                        CyberIncidentLifecycleStatus.resolved
                ? null
                : () => referCase(incident.incidentId),
            icon: _referralBusy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.forward_to_inbox_outlined),
            label: Text(l.cpRefer),
          ),
          Text(l.cpDemoNotice),
          if (state.referralRepository.cachedReferral(incident.incidentId)
              case final referral?)
            Text(l.referralStatus(referral.status)),
          DemoReferralHistory(
            store: state.referralRepository,
            incidentId: incident.incidentId,
          ),
        ],
        const Divider(height: 32),
        _heading(l.portalEvidence),
        Text(l.portalEvidenceNotice),
        for (final evidence in incident.evidenceReferences)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.insert_drive_file_outlined),
            title: SelectableText(evidence.evidenceId),
            subtitle: Text(
              '${evidence.type.name.toUpperCase()} · ${l.teamUnknown}',
            ),
          ),
        const Divider(height: 32),
        _heading(l.teamNotes),
        _NoteEditor(
          key: ValueKey('note-${incident.incidentId}'),
          l: l,
          onAdd: (text) {
            final value = state.addNote(incident.incidentId, text);
            result(value);
            return value == DemoMutationResult.applied;
          },
        ),
        for (final event in events.where(
          (e) => e.type == DemoActivityType.note,
        ))
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(event.note!),
            subtitle: Text('${time(event.at)} · ${l.member(event.actor)}'),
          ),
        const Divider(height: 32),
        _heading(l.portalActivity),
        _activity(events),
      ],
    );
  }

  Widget _activity(List<DemoTeamActivity> events) {
    if (events.isEmpty) return Text(l.teamNoActivity);
    return Column(
      children: [
        for (final event in events)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.history),
            title: Text(l.activityType(event.type)),
            subtitle: Text(
              '${event.caseId} · ${l.member(event.actor)} · ${time(event.at)}'
              '${event.status == null ? '' : '\n${l.lifecycle(event.status!)} · ${l.member(event.assignee)} · ${l.priority(event.priority!)}'}',
            ),
            trailing: IconButton(
              tooltip: l.teamOpenCase,
              icon: const Icon(Icons.chevron_right),
              onPressed: () {
                final item = state.findCase(event.caseId);
                if (item != null) openCase(item);
              },
            ),
          ),
      ],
    );
  }

  Widget _workload() => _breakdown(l.teamWorkload, [
    for (final member in DemoMember.values)
      (
        l.member(member),
        state.cases
            .where(
              (c) =>
                  c.assignee == member &&
                  c.incident.lifecycleStatus !=
                      CyberIncidentLifecycleStatus.resolved,
            )
            .length,
      ),
  ]);

  Widget _analytics() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _breakdown(l.teamStatusDistribution, [
        for (final status in demoLifecycleStates)
          (
            l.lifecycle(status),
            state.cases
                .where((c) => c.incident.lifecycleStatus == status)
                .length,
          ),
      ]),
      const Divider(height: 40),
      _breakdown(l.teamSeverityDistribution, [
        for (final verdict in ThreatVerdict.values)
          (
            l.verdict(verdict),
            state.cases.where((c) => c.incident.severity == verdict).length,
          ),
      ]),
      const Divider(height: 40),
      _breakdown(l.teamCategories, [
        for (final category in CyberIncidentCategory.values)
          (
            l.category(category),
            state.cases.where((c) => c.incident.category == category).length,
          ),
      ]),
      const Divider(height: 40),
      _workload(),
      const Divider(height: 40),
      _heading(l.teamRecent),
      _activity(state.activity.take(5).toList()),
    ],
  );

  Widget _breakdown(String title, List<(String, int)> values) {
    final max = values.fold<int>(1, (max, row) => row.$2 > max ? row.$2 : max);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heading(title),
        for (final row in values)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(row.$1)),
                    Text('${row.$2}'),
                  ],
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: row.$2 / max,
                  minHeight: 6,
                  semanticsLabel: row.$1,
                  semanticsValue: '${row.$2}',
                  color: CyberColors.brandAccent,
                  backgroundColor: CyberColors.disabled,
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _members() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(l.teamRoleNotice),
      const SizedBox(height: 20),
      for (final member in DemoMember.values) ...[
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.person_outline),
          title: Text(l.member(member)),
          subtitle: Text('${l.role(member)}\n${l.teamAvailable}'),
        ),
        Text(
          '${l.teamAssigned}: ${state.cases.where((c) => c.assignee == member).length}',
        ),
        Text(
          '${l.teamWorkload}: ${state.cases.where((c) => c.assignee == member && c.incident.lifecycleStatus != CyberIncidentLifecycleStatus.resolved).length}',
        ),
        TextButton.icon(
          icon: const Icon(Icons.list_alt),
          label: Text(l.portalQueue),
          onPressed: () => setState(() {
            _section = _Section.queue;
            _assignment = member.name;
            _status = null;
            _severity = null;
            _search.clear();
          }),
        ),
        const Divider(height: 32),
      ],
    ],
  );

  Widget _heading(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(text, style: Theme.of(context).textTheme.titleLarge),
  );
}

class _WorkflowEditor extends StatefulWidget {
  const _WorkflowEditor({
    super.key,
    required this.item,
    required this.l,
    required this.onApply,
  });
  final DemoTeamCase item;
  final AppLocalizations l;
  final void Function(DemoMember?, CyberIncidentLifecycleStatus, DemoPriority)
  onApply;
  @override
  State<_WorkflowEditor> createState() => _WorkflowEditorState();
}

class _WorkflowEditorState extends State<_WorkflowEditor> {
  late DemoMember? _member = widget.item.assignee;
  late CyberIncidentLifecycleStatus _status =
      widget.item.incident.lifecycleStatus;
  late DemoPriority _priority = widget.item.priority;

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 16,
          children: [
            SizedBox(
              width: 230,
              child: DropdownButtonFormField<DemoMember>(
                key: const ValueKey('demo-edit-assignee'),
                initialValue: _member,
                isExpanded: true,
                hint: Text(l.portalUnassigned),
                decoration: InputDecoration(labelText: l.portalAssignment),
                items: [
                  DropdownMenuItem(
                    value: null,
                    child: Text(l.portalUnassigned),
                  ),
                  for (final v in DemoMember.values)
                    DropdownMenuItem(
                      value: v,
                      child: Text(l.member(v), overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (v) => setState(() => _member = v),
              ),
            ),
            SizedBox(
              width: 230,
              child: DropdownButtonFormField<CyberIncidentLifecycleStatus>(
                key: const ValueKey('demo-edit-status'),
                initialValue: _status,
                isExpanded: true,
                decoration: InputDecoration(labelText: l.portalStatus),
                items: [
                  for (final v in demoLifecycleStates.where(
                    (v) => validDemoTransition(
                      widget.item.incident.lifecycleStatus,
                      v,
                    ),
                  ))
                    DropdownMenuItem(
                      value: v,
                      child: Text(
                        l.lifecycle(v),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (v) => setState(() => _status = v!),
              ),
            ),
            SizedBox(
              width: 200,
              child: DropdownButtonFormField<DemoPriority>(
                key: const ValueKey('demo-edit-priority'),
                initialValue: _priority,
                isExpanded: true,
                decoration: InputDecoration(labelText: l.teamPriority),
                items: [
                  for (final v in DemoPriority.values)
                    DropdownMenuItem(value: v, child: Text(l.priority(v))),
                ],
                onChanged: (v) => setState(() => _priority = v!),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => widget.onApply(_member, _status, _priority),
          icon: const Icon(Icons.check),
          label: Text(l.teamApply),
        ),
      ],
    );
  }
}

class _NoteEditor extends StatefulWidget {
  const _NoteEditor({super.key, required this.l, required this.onAdd});
  final AppLocalizations l;
  final bool Function(String) onAdd;
  @override
  State<_NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<_NoteEditor> {
  final _controller = TextEditingController();
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(widget.l.teamNoteHint),
      const SizedBox(height: 12),
      TextField(
        key: const ValueKey('demo-note-input'),
        controller: _controller,
        maxLength: TeamDemoWorkspace.maxNoteLength,
        minLines: 2,
        maxLines: 4,
        decoration: InputDecoration(labelText: widget.l.teamNotes),
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: () {
          if (widget.onAdd(_controller.text)) _controller.clear();
        },
        icon: const Icon(Icons.note_add_outlined),
        label: Text(widget.l.teamAddNote),
      ),
    ],
  );
}
