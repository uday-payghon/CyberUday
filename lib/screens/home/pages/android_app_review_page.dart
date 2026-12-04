import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/localization/app_localizations_helper.dart';
import '../../../l10n/app_localizations.dart';
import '../../../services/android_app_inventory.dart';
import '../../../services/app_security_assessment.dart';
import '../../../services/localization_service.dart';
import '../../../services/permission_intelligence.dart';
import '../../../widgets/cyber_status_dialog.dart';
import '../widgets/app_security_findings.dart';
import '../widgets/citizen_feature_state.dart';
import '../widgets/permission_review_labels.dart';
import '../widgets/premium_citizen_style.dart';

class AndroidAppReviewPage extends StatefulWidget {
  const AndroidAppReviewPage({super.key, this.sessionActive});

  final ValueListenable<bool>? sessionActive;

  @override
  State<AndroidAppReviewPage> createState() => _AndroidAppReviewPageState();
}

enum _Mode { apps, permissions, changes, security }

enum _Sort { name, grants }

class _AndroidAppReviewPageState extends State<AndroidAppReviewPage> {
  static int _sequence = 0;
  static const _inventory = AndroidAppInventory();
  final _search = TextEditingController();
  final _scroll = ScrollController();
  final _securityFilterAnchor = GlobalKey();
  final _pending = <InstalledApp>[];
  PermissionReview? _snapshot;
  PermissionReview? _baseline;
  ({int skipped, bool limited})? _incompleteAttempt;
  AppSecurityReport? _securityReport;
  bool _securityStale = false;
  AppReviewPriority? _priority;
  List<PermissionChange> _changes = const [];
  bool _compared = false;
  String? _reviewId;
  String? _activeId;
  int? _total;
  int _processed = 0;
  bool _asking = true;
  bool _consented = false;
  bool _failed = false;
  bool _interrupted = false;
  _Mode _mode = _Mode.apps;
  PermissionCategory? _category;
  PermissionStatus? _filter;
  InstalledAppKind? _kind;
  _Sort _sort = _Sort.name;
  String? _details;

  bool get _sessionActive => widget.sessionActive?.value ?? true;
  AppLocalizations get _l =>
      appLocalizationsFor(LocalizationService.instance.currentLocale.value);

  @override
  void initState() {
    super.initState();
    widget.sessionActive?.addListener(_sessionChanged);
  }

  void _sessionChanged() {
    if (_sessionActive) return;
    _discard();
    final route = ModalRoute.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (route != null && route.isActive) route.navigator?.removeRoute(route);
    });
    // Auth can invalidate this route during its own build.
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Future<void> _clearNative(String id) async {
    try {
      await _inventory.clear(id);
    } catch (_) {
      // The Flutter copy is cleared even if the channel is detached.
    }
  }

  void _evict(Iterable<InstalledApp> apps) {
    for (final app in apps) {
      if (app.icon case final icon?) {
        PaintingBinding.instance.imageCache.evict(MemoryImage(icon));
      }
    }
  }

  void _discard() {
    final ids = [_activeId, _reviewId];
    _activeId = _reviewId = null;
    _evict(_pending);
    if (_snapshot case final previous?) {
      _evict(previous.apps.values.map((row) => row.app));
    }
    _pending.clear();
    _snapshot = _baseline = null;
    _incompleteAttempt = null;
    _securityReport = null;
    _changes = const [];
    _details = null;
    for (final id in ids) {
      if (id != null) unawaited(_clearNative(id));
    }
  }

  @override
  void dispose() {
    widget.sessionActive?.removeListener(_sessionChanged);
    _discard();
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _prepare() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
    setState(() {
      _asking = true;
      _consented = false;
      _failed = false;
      _interrupted = false;
      _details = null;
    });
  }

  void _cancel() {
    final id = _activeId;
    _evict(_pending);
    setState(() {
      _pending.clear();
      _activeId = null;
      _asking = _snapshot == null;
      _consented = false;
      _interrupted = _snapshot != null;
      _securityStale = _securityReport != null;
    });
    if (id != null) unawaited(_clearNative(id));
  }

  bool _isCurrent(String id) => mounted && _sessionActive && _activeId == id;

  Future<void> _review() async {
    if (!AndroidAppInventory.available ||
        !_sessionActive ||
        !_consented ||
        !_asking ||
        _activeId != null) {
      return;
    }
    final id = 'device-review-${++_sequence}';
    setState(() {
      _activeId = id;
      _asking = false;
      _total = null;
      _processed = 0;
      _incompleteAttempt = null;
      _securityStale = _securityReport != null;
    });
    try {
      final start = await _inventory.begin(id, retainedReviewId: _reviewId);
      if (!_isCurrent(id)) return;
      if (start.total < 0 || start.total > 500) {
        throw const FormatException('invalid review size');
      }
      setState(() => _total = start.total);
      while (_processed < start.total) {
        final batch = await _inventory.next(id);
        if (!_isCurrent(id)) return;
        if (batch.processed <= _processed ||
            batch.processed > start.total ||
            batch.apps.length > batch.processed - _processed) {
          throw const FormatException('invalid review progress');
        }
        setState(() {
          _processed = batch.processed;
          _pending.addAll(batch.apps);
        });
        await WidgetsBinding.instance.endOfFrame;
        if (!_isCurrent(id)) return;
      }
      final next = PermissionReview(
        sdk: start.sdk,
        total: start.total,
        limited: start.limited,
        finishedAt: DateTime.now(),
        apps: _pending,
      );
      final previous = _snapshot;
      final previousId = _reviewId;
      if (!next.complete && previous?.complete == true) {
        _evict(_pending);
        setState(() {
          _activeId = null;
          _pending.clear();
          _incompleteAttempt = (
            skipped: next.total - next.apps.length,
            limited: next.limited,
          );
        });
        unawaited(_clearNative(id));
        return;
      }
      setState(() {
        _snapshot = next;
        _reviewId = id;
        _activeId = null;
        _pending.clear();
        if (next.complete) {
          final baseline = _baseline;
          if (baseline != null && baseline.sdk == next.sdk) {
            _changes = comparePermissionReviews(baseline, next);
            _compared = true;
          } else {
            _changes = const [];
            _compared = false;
          }
          _baseline = next;
        }
        _securityReport = const AppSecurityAssessmentEngine().assess(
          next,
          compared: _compared,
          changes: _changes,
        );
        _securityStale = false;
      });
      if (previous != null) _evict(previous.apps.values.map((row) => row.app));
      if (previousId != null) unawaited(_clearNative(previousId));
    } catch (_) {
      if (!_isCurrent(id)) return;
      _cancel();
      setState(() {
        _failed = true;
        _asking = false;
      });
    }
  }

  Future<void> _settings(InstalledApp app) async {
    final id = _reviewId;
    if (id == null || !_sessionActive) return;
    try {
      await _inventory.openSettings(id, app.packageName);
    } catch (_) {
      if (!mounted || !_sessionActive) return;
      final l = _l;
      await _dialog(l.deviceReviewManage, l.deviceReviewSettingsFailed);
    }
  }

  Future<void> _dialog(String title, String message) => showCyberStatusDialog(
    context,
    title: title,
    message: message,
    primaryLabel: MaterialLocalizations.of(context).okButtonLabel,
    tone: CyberDialogTone.info,
  );

  void _select(_Mode mode, [PermissionCategory? category]) {
    setState(() {
      _mode = mode;
      _category = category;
      _filter = null;
    });
  }

  void _openApp(String packageName) {
    FocusScope.of(context).unfocus();
    setState(() => _details = packageName);
  }

  Iterable<PermissionApp> _matches(PermissionReview review) {
    final query = _search.text.trim().toLowerCase();
    final category = _category;
    final filter = _filter;
    return review.apps.values.where((row) {
      final app = row.app;
      if (_kind != null && app.kind != _kind) return false;
      if (!app.name.toLowerCase().contains(query) &&
          !app.packageName.toLowerCase().contains(query)) {
        return false;
      }
      if (category != null) {
        if (filter != null) return row.status(category) == filter;
        return row.categories[category]!.isNotEmpty;
      }
      return switch (filter) {
        PermissionStatus.granted => app.hasPermission(
          AppPermissionGrant.granted,
        ),
        PermissionStatus.notGranted => app.hasPermission(
          AppPermissionGrant.notGranted,
        ),
        PermissionStatus.unknown => app.hasPermission(
          AppPermissionGrant.unknown,
        ),
        _ => true,
      };
    }).toList()..sort((a, b) {
      if (_sort == _Sort.grants) {
        final grants = b.grantedCategories.compareTo(a.grantedCategories);
        if (grants != 0) return grants;
      }
      final names = a.app.name.toLowerCase().compareTo(
        b.app.name.toLowerCase(),
      );
      return names != 0
          ? names
          : a.app.packageName.compareTo(b.app.packageName);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = _l;
    final review = _snapshot;
    final selected = review?.apps[_details];
    final searching =
        _mode == _Mode.apps ||
        (_mode == _Mode.permissions && _category != null);
    final rows = review != null && searching
        ? _matches(review).toList()
        : <PermissionApp>[];
    if (!_sessionActive) return const Scaffold();
    return PopScope(
      canPop: selected == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && selected != null) setState(() => _details = null);
      },
      child: Scaffold(
        backgroundColor: CitizenPalette.canvasFor(context),
        appBar: AppBar(
          title: Text(
            selected == null ? l.permissionCenterTitle : l.deviceReviewDetails,
          ),
          leading: selected == null
              ? null
              : BackButton(onPressed: () => setState(() => _details = null)),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: selected != null
                  ? _detailsView(l, selected)
                  : CustomScrollView(
                      controller: _scroll,
                      slivers: [
                        _section(_overview(l, review)),
                        if (review != null) ...[
                          _section(_navigation(l)),
                          if (_mode == _Mode.changes) _section(_changePanel(l)),
                          if (_mode == _Mode.security &&
                              _securityReport != null)
                            ..._securitySlivers(l, review, _securityReport!),
                          if (_mode == _Mode.permissions && _category == null)
                            _section(_categoryGrid(l, review)),
                          if (searching) ...[
                            if (_mode == _Mode.permissions)
                              _section(_categoryPanel(l, review, _category!)),
                            _section(_filters(l)),
                            if (rows.isEmpty)
                              _section(
                                Text(
                                  review.apps.isEmpty
                                      ? l.deviceReviewEmpty
                                      : l.deviceReviewNoMatch,
                                ),
                              ),
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                              sliver: SliverList.builder(
                                itemCount: rows.length,
                                itemBuilder: (_, index) {
                                  final row = rows[index];
                                  return CitizenPageEntrance(
                                    key: ValueKey((
                                      row.app.packageName,
                                      _category,
                                      _filter,
                                      _kind,
                                      _sort,
                                    )),
                                    child: _appTile(l, row),
                                  );
                                },
                              ),
                            ),
                          ],
                        ],
                        _section(_specialAccess(l)),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _section(Widget child) => SliverPadding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
    sliver: SliverToBoxAdapter(child: child),
  );

  Widget _overview(AppLocalizations l, PermissionReview? review) {
    final material = MaterialLocalizations.of(context);
    final total = _total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CitizenPageEntrance(
          child: CitizenSurface(
            background: CitizenPalette.aqua,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _mode == _Mode.security
                        ? l.securityReviewHero
                        : l.permissionHero,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: 12),
                Image.asset(
                  'assets/premium_security_laptop.png',
                  width: 94,
                  height: 76,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (review != null && _mode != _Mode.security) ...[
          Text(
            l.deviceReviewInspected(review.apps.length),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text('${l.permissionLast}: ${_date(review.finishedAt, l)}'),
          const SizedBox(height: 8),
          _metrics(l, review),
          if (!review.complete) Text(l.permissionPartial),
          if (review.total > review.apps.length)
            Text(l.deviceReviewSkipped(review.total - review.apps.length)),
          if (review.limited) Text(l.deviceReviewCapped),
        ],
        if (_incompleteAttempt case final attempt?) ...[
          Text(l.permissionPartial),
          if (attempt.skipped > 0) Text(l.deviceReviewSkipped(attempt.skipped)),
          if (attempt.limited) Text(l.deviceReviewCapped),
        ],
        if (_failed || _interrupted)
          Text(review != null ? l.permissionPreserved : l.deviceReviewFailed),
        if (_asking) ...[
          const SizedBox(height: 6),
          Text(l.deviceReviewScope),
          const SizedBox(height: 6),
          Text(l.deviceReviewPrivacy),
          CheckboxListTile(
            key: const Key('device-review-consent'),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(l.deviceReviewConsent),
            value: _consented,
            onChanged: (value) => setState(() => _consented = value ?? false),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: _consented ? _review : null,
                icon: const Icon(Icons.fact_check_outlined),
                label: Text(l.deviceReviewStart),
              ),
              TextButton(
                onPressed: review == null
                    ? () => Navigator.of(context).maybePop()
                    : _cancel,
                child: Text(material.cancelButtonLabel),
              ),
            ],
          ),
        ] else if (_activeId != null) ...[
          const SizedBox(height: 12),
          Text(
            total == null
                ? l.deviceReviewFinding
                : l.deviceReviewProgress(_processed, total),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: total == null || total == 0 ? null : _processed / total,
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: _cancel,
              child: Text(material.cancelButtonLabel),
            ),
          ),
        ] else ...[
          if (review != null)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(l.permissionDetails),
              children: [
                Text(l.deviceReviewScope),
                const SizedBox(height: 8),
                Text(l.deviceReviewPrivacy),
              ],
            ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: _prepare,
              icon: const Icon(Icons.refresh),
              label: Text(l.deviceReviewAgain),
            ),
          ),
        ],
      ],
    );
  }

  Widget _metrics(AppLocalizations l, PermissionReview review) => LayoutBuilder(
    builder: (context, constraints) {
      final items = [
        (
          l.permissionGrantedCount,
          review.grantedCategories,
          Icons.verified_user_outlined,
        ),
        (
          l.permissionAvailable,
          review.supportedCategories,
          Icons.category_outlined,
        ),
        (l.permissionUnknownCount, review.unknownFlags, Icons.help_outline),
      ];
      final columns =
          constraints.maxWidth >= 330 &&
          MediaQuery.textScalerOf(context).scale(12) < 17;
      final cards = [
        for (final (label, value, icon) in items)
          Semantics(
            label: '$label: $value',
            excludeSemantics: true,
            child: CitizenSurface(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        icon,
                        size: 18,
                        color: CitizenPalette.accentFor(context),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          '$value',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(label, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ),
      ];
      if (!columns) {
        return Column(
          spacing: 6,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: cards,
        );
      }
      return IntrinsicHeight(
        child: Row(
          spacing: 8,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [for (final card in cards) Expanded(child: card)],
        ),
      );
    },
  );

  Widget _navigation(AppLocalizations l) => Wrap(
    spacing: 8,
    runSpacing: 4,
    children: [
      for (final (mode, label, icon) in [
        (_Mode.apps, l.permissionByApp, Icons.apps_outlined),
        (
          _Mode.permissions,
          l.permissionByCategory,
          Icons.admin_panel_settings_outlined,
        ),
        (_Mode.changes, l.permissionChanges, Icons.history),
        (_Mode.security, l.securityReviewTitle, Icons.shield_outlined),
      ])
        ChoiceChip(
          avatar: Icon(icon, size: 18),
          label: Text(label),
          selected: _mode == mode,
          onSelected: (_) => _select(mode),
        ),
    ],
  );

  Widget _categoryGrid(AppLocalizations l, PermissionReview review) =>
      LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 650
              ? 3
              : (constraints.maxWidth >= 310 ? 2 : 1);
          final width = (constraints.maxWidth - (columns - 1) * 10) / columns;
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final category in PermissionCategory.values)
                SizedBox(
                  width: width,
                  child: CitizenPageEntrance(
                    child: CitizenSurface(
                      padding: EdgeInsets.zero,
                      child: InkWell(
                        borderRadius: CitizenPalette.radius,
                        onTap: () => _select(_Mode.permissions, category),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                permissionPresentation(l, category).icon,
                                color: CitizenPalette.accentFor(context),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                permissionPresentation(l, category).title,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 4),
                              if (category.supportedOn(review.sdk)
                                  case final bool supported)
                                Text(
                                  supported
                                      ? _countText(l, review.counts(category))
                                      : l.permissionUnsupported,
                                )
                              else
                                Text(l.deviceReviewUnknown),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      );

  String _countText(AppLocalizations l, PermissionCounts counts) =>
      '${l.permissionRequested}: ${counts.requested}\n${l.deviceReviewGranted}: ${counts.granted}';

  Widget _categoryPanel(
    AppLocalizations l,
    PermissionReview review,
    PermissionCategory category,
  ) {
    final item = permissionPresentation(l, category);
    final counts = review.counts(category);
    return CitizenSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton.icon(
            onPressed: () => _select(_Mode.permissions),
            icon: const Icon(Icons.arrow_back),
            label: Text(l.permissionAllCategories),
          ),
          CitizenSectionTitle(item.title),
          const SizedBox(height: 8),
          if (category.supportedOn(review.sdk) == true) ...[
            Text(_countText(l, counts)),
            Text('${l.deviceReviewNotGranted}: ${counts.notGranted}'),
            Text('${l.deviceReviewUnknown}: ${counts.unknown}'),
          ] else
            Text(
              category.supportedOn(review.sdk) == false
                  ? l.permissionUnsupported
                  : l.deviceReviewUnknown,
            ),
          TextButton.icon(
            onPressed: () => _dialog(
              item.title,
              '${item.description}\n\n${l.deviceReviewGrantNote}',
            ),
            icon: const Icon(Icons.info_outline),
            label: Text(l.permissionExplain),
          ),
        ],
      ),
    );
  }

  Widget _filters(AppLocalizations l) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TextField(
        controller: _search,
        decoration: InputDecoration(
          labelText: l.deviceReviewSearch,
          prefixIcon: const Icon(Icons.search),
        ),
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: 8),
      LayoutBuilder(
        builder: (context, constraints) {
          final narrow = constraints.maxWidth < 330;
          final width = narrow
              ? constraints.maxWidth
              : (constraints.maxWidth - 10) / 2;
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              if (_mode == _Mode.apps)
                SizedBox(
                  width: width,
                  child: DropdownButtonFormField<PermissionCategory>(
                    key: ValueKey(('categories', _category)),
                    initialValue: _category,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l.permissionCategory,
                    ),
                    items: [
                      DropdownMenuItem(child: Text(l.permissionAllCategories)),
                      for (final category in PermissionCategory.values)
                        DropdownMenuItem(
                          value: category,
                          child: Text(
                            permissionPresentation(l, category).title,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (value) => setState(() {
                      _category = value;
                      _filter = null;
                    }),
                  ),
                ),
              SizedBox(
                width: width,
                child: DropdownButtonFormField<String>(
                  key: ValueKey(('status', _category, _filter)),
                  initialValue: _filter?.name ?? 'all',
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l.deviceReviewFilter),
                  items: [
                    DropdownMenuItem(
                      value: 'all',
                      child: Text(l.permissionAllStatuses),
                    ),
                    for (final status in PermissionStatus.values)
                      if (_category != null ||
                          (status != PermissionStatus.notRequested &&
                              status != PermissionStatus.unsupported))
                        DropdownMenuItem(
                          value: status.name,
                          child: Text(
                            permissionStatusLabel(l, status),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                  ],
                  onChanged: (value) => setState(
                    () => _filter = value == null || value == 'all'
                        ? null
                        : PermissionStatus.values.byName(value),
                  ),
                ),
              ),
              SizedBox(
                width: width,
                child: DropdownButtonFormField<InstalledAppKind>(
                  initialValue: _kind,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l.deviceReviewKind),
                  items: [
                    DropdownMenuItem(child: Text(l.permissionAllTypes)),
                    for (final kind in InstalledAppKind.values)
                      DropdownMenuItem(
                        value: kind,
                        child: Text(
                          installedAppKindLabel(l, kind),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) => setState(() => _kind = value),
                ),
              ),
              SizedBox(
                width: width,
                child: DropdownButtonFormField<_Sort>(
                  initialValue: _sort,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l.permissionSort),
                  items: [
                    DropdownMenuItem(
                      value: _Sort.name,
                      child: Text(l.permissionName),
                    ),
                    DropdownMenuItem(
                      value: _Sort.grants,
                      child: Text(
                        l.permissionSortGrants,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                  onChanged: (value) =>
                      setState(() => _sort = value ?? _Sort.name),
                ),
              ),
            ],
          );
        },
      ),
      const SizedBox(height: 8),
      Text(l.permissionSortNote, style: Theme.of(context).textTheme.bodySmall),
    ],
  );

  Widget _appTile(AppLocalizations l, PermissionApp row) {
    final category = _category;
    final subtitle = category == null
        ? row.app.packageName
        : '${row.app.packageName}\n${permissionStatusLabel(l, row.status(category))}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: CitizenSurface(
        padding: const EdgeInsets.all(2),
        child: ListTile(
          leading: _AppIcon(row.app),
          title: Text(row.app.name),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _openApp(row.app.packageName),
        ),
      ),
    );
  }

  Widget _changePanel(AppLocalizations l) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(l.permissionChangesNote),
      const SizedBox(height: 8),
      if (!_compared)
        Text(l.permissionTwoReviews)
      else if (_changes.isEmpty)
        Text(l.permissionNoChanges),
      for (final change in _changes)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(switch (change.kind) {
            PermissionChangeKind.granted => Icons.add_moderator_outlined,
            PermissionChangeKind.noLongerGranted =>
              Icons.remove_moderator_outlined,
            _ => Icons.history,
          }),
          title: Text(permissionChangeLabel(l, change.kind)),
          subtitle: Text([change.appName, ?change.permission].join('\n')),
          onTap: _snapshot?.apps.containsKey(change.packageName) == true
              ? () => setState(() => _details = change.packageName)
              : null,
        ),
    ],
  );

  Widget _specialAccess(AppLocalizations l) => ExpansionTile(
    tilePadding: EdgeInsets.zero,
    leading: const Icon(Icons.admin_panel_settings_outlined),
    title: Text(l.permissionSpecial),
    subtitle: Text(l.permissionSpecialReview),
    children: [
      Text(l.permissionSpecialList),
      const SizedBox(height: 6),
      Text(l.permissionSpecialNote),
    ],
  );

  String _date(DateTime? value, AppLocalizations l) {
    final m = MaterialLocalizations.of(context);
    return value == null
        ? l.deviceReviewUnknown
        : '${m.formatMediumDate(value)} · ${m.formatTimeOfDay(TimeOfDay.fromDateTime(value))}';
  }

  List<Widget> _securitySlivers(
    AppLocalizations l,
    PermissionReview review,
    AppSecurityReport report,
  ) {
    final query = _search.text.trim().toLowerCase();
    final rows =
        report.assessments.values.where((assessment) {
          final app = review.apps[assessment.packageName]!.app;
          return (_priority == null || assessment.priority == _priority) &&
              (app.name.toLowerCase().contains(query) ||
                  assessment.packageName.toLowerCase().contains(query));
        }).toList()..sort((a, b) {
          final priority = a.priority.index.compareTo(b.priority.index);
          if (priority != 0) return priority;
          final first = review.apps[a.packageName]!.app.name.toLowerCase();
          final second = review.apps[b.packageName]!.app.name.toLowerCase();
          final names = first.compareTo(second);
          return names != 0 ? names : a.packageName.compareTo(b.packageName);
        });
    return [
      _section(
        AppSecuritySummary(
          l: l,
          report: report,
          timestamp: _date(report.assessedAt, l),
          stale: _securityStale,
          onFilter: (priority) {
            setState(() => _priority = _priority == priority ? null : priority);
            if (_securityFilterAnchor.currentContext case final filter?) {
              Scrollable.ensureVisible(
                filter,
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
              );
            }
          },
        ),
      ),
      if (report.assessments.isNotEmpty)
        _section(
          Column(
            key: _securityFilterAnchor,
            children: [
              TextField(
                controller: _search,
                decoration: InputDecoration(
                  labelText: l.deviceReviewSearch,
                  prefixIcon: const Icon(Icons.search),
                ),
                onChanged: (_) => setState(() {}),
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<AppReviewPriority>(
                key: ValueKey(_priority),
                initialValue: _priority,
                isExpanded: true,
                decoration: InputDecoration(labelText: l.securityReviewFilter),
                items: [
                  DropdownMenuItem(child: Text(l.securityReviewAll)),
                  for (final priority in AppReviewPriority.values)
                    DropdownMenuItem(
                      value: priority,
                      child: Text(
                        appReviewPriorityLabel(l, priority),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) => setState(() => _priority = value),
              ),
            ],
          ),
        ),
      if (rows.isEmpty)
        _section(
          Text(
            report.assessments.isEmpty
                ? l.deviceReviewEmpty
                : l.deviceReviewNoMatch,
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          sliver: SliverList.builder(
            itemCount: rows.length,
            itemBuilder: (context, index) {
              final row = rows[index];
              final app = review.apps[row.packageName]!.app;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: _AppIcon(app),
                title: Text(
                  app.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${appReviewPriorityLabel(l, row.priority)}\n${app.packageName}',
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Icon(appReviewPriorityIcon(row.priority)),
                onTap: () => _openApp(row.packageName),
              );
            },
          ),
        ),
    ];
  }

  Widget _detailsView(AppLocalizations l, PermissionApp row) {
    final app = row.app;
    final assessment = _securityReport?.assessments[app.packageName];
    final findings = assessment == null
        ? null
        : AppSecurityDetails(
            l: l,
            assessment: assessment,
            stale: _securityStale,
          );
    return ListView(
      key: ValueKey(app.packageName),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        CitizenSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _AppIcon(app),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CitizenSectionTitle(
                      app.name,
                      subtitle: app.packageName,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              for (final (label, value) in [
                (l.deviceReviewVersion, app.version ?? l.deviceReviewUnknown),
                (l.deviceReviewKind, installedAppKindLabel(l, app.kind)),
                (
                  l.deviceReviewInstaller,
                  app.installer ?? l.deviceReviewUnknown,
                ),
                (l.deviceReviewInstalled, _date(app.installedAt, l)),
                (l.deviceReviewUpdated, _date(app.updatedAt, l)),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text('$label: $value'),
                ),
              const SizedBox(height: 6),
              FilledButton.icon(
                onPressed: () => _settings(app),
                icon: const Icon(Icons.settings_outlined),
                label: Text(l.deviceReviewManage),
              ),
              const SizedBox(height: 6),
              Text(l.permissionSettingsReturn),
              TextButton.icon(
                onPressed: _prepare,
                icon: const Icon(Icons.refresh),
                label: Text(l.deviceReviewAgain),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (_mode == _Mode.security && findings != null) findings,
        CitizenSectionTitle(
          l.deviceReviewRequested,
          subtitle: l.deviceReviewGrantNote,
        ),
        if (app.permissions.isEmpty) Text(l.deviceReviewNoPermissions),
        for (final permission in app.permissions)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(permission.name),
            subtitle: Text(permissionGrantLabel(l, permission.grant)),
          ),
        if (_mode != _Mode.security && findings != null) findings,
        ExpansionTile(
          title: Text(l.permissionCategory),
          tilePadding: EdgeInsets.zero,
          children: [
            for (final category in PermissionCategory.values)
              ListTile(
                title: Text(permissionPresentation(l, category).title),
                subtitle: Text(permissionStatusLabel(l, row.status(category))),
                trailing: const Icon(Icons.info_outline),
                onTap: () {
                  final item = permissionPresentation(l, category);
                  _dialog(item.title, item.description);
                },
              ),
          ],
        ),
        _specialAccess(l),
      ],
    );
  }
}

class _AppIcon extends StatelessWidget {
  const _AppIcon(this.app);
  final InstalledApp app;

  @override
  Widget build(BuildContext context) {
    final icon = app.icon;
    return icon == null
        ? const CitizenGlyph(Icons.apps_rounded, size: 40)
        : Image.memory(
            icon,
            width: 40,
            height: 40,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) =>
                const CitizenGlyph(Icons.apps_rounded, size: 40),
          );
  }
}
