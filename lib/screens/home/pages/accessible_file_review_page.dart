import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/localization/app_localizations_helper.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/local_report_draft.dart';
import '../../../services/accessible_file_review.dart';
import '../../../services/localization_service.dart';
import '../widgets/citizen_feature_state.dart';
import '../widgets/premium_citizen_style.dart';

class AccessibleFileReviewPage extends StatefulWidget {
  const AccessibleFileReviewPage({
    super.key,
    required this.sessionActive,
    this.canDraft = true,
  });

  final ValueListenable<bool> sessionActive;
  final bool canDraft;

  @override
  State<AccessibleFileReviewPage> createState() =>
      _AccessibleFileReviewPageState();
}

class _AccessibleFileReviewPageState extends State<AccessibleFileReviewPage> {
  static int _sequence = 0;
  static const _review = AccessibleFileReview();
  final _results = <AccessibleFileResult>[];
  String? _id;
  int? _total;
  bool _consented = false;
  bool _done = false;
  bool _failed = false;
  bool _cancelled = false;
  bool _partial = false;

  @override
  void initState() {
    super.initState();
    widget.sessionActive.addListener(_sessionChanged);
  }

  Future<void> _close(String id) async {
    try {
      await _review.close(id);
    } catch (_) {
      // The route still drops all local results if the channel is detached.
    }
  }

  void _discard() {
    final id = _id;
    _id = null;
    _results.clear();
    if (id != null) unawaited(_close(id));
  }

  void _sessionChanged() {
    if (widget.sessionActive.value) return;
    _discard();
    final route = ModalRoute.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (route != null && route.isActive) route.navigator?.removeRoute(route);
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  void dispose() {
    widget.sessionActive.removeListener(_sessionChanged);
    _discard();
    super.dispose();
  }

  bool _isCurrent(String id) =>
      mounted && widget.sessionActive.value && _id == id;

  void _cancel() => setState(() {
    _discard();
    _cancelled = true;
    _consented = false;
  });

  Future<void> _start({required bool folder}) async {
    if (!_consented ||
        _id != null ||
        !widget.sessionActive.value ||
        !AccessibleFileReview.available) {
      return;
    }
    final id = 'accessible-file-review-${++_sequence}';
    setState(() {
      _id = id;
      _total = null;
      _results.clear();
      _consented = false;
      _done = _failed = _cancelled = _partial = false;
    });
    try {
      final selection = await _review.pick(id, folder: folder);
      if (!_isCurrent(id)) return;
      if (selection == null) {
        setState(() => _cancelled = true);
        return;
      }
      setState(() {
        _total = selection.total;
        _partial = selection.limited || selection.inaccessible;
      });
      for (var index = 0; index < selection.total; index++) {
        final result = await _review.next(id);
        if (!_isCurrent(id)) return;
        if (result == null) {
          throw const FormatException('Review was interrupted');
        }
        setState(() => _results.add(result));
      }
      setState(() => _done = true);
    } catch (_) {
      if (!_isCurrent(id)) return;
      setState(() {
        _results.clear();
        _failed = true;
      });
    } finally {
      await _close(id);
      if (_isCurrent(id)) setState(() => _id = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.sessionActive.value) return const Scaffold();
    final l = appLocalizationsFor(
      LocalizationService.instance.currentLocale.value,
    );
    final busy = _id != null;
    final total = _total;
    final reviewed = _results.where((result) => result.sha256 != null).length;
    final skipped = _results.length - reviewed;
    return Scaffold(
      backgroundColor: CitizenPalette.canvasFor(context),
      appBar: AppBar(title: Text(l.fileReviewTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 840),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                CitizenPageEntrance(
                  child: CitizenSurface(
                    background: CitizenPalette.aqua,
                    child: Row(
                      children: [
                        Expanded(
                          child: CitizenSectionTitle(
                            l.fileReviewTitle,
                            subtitle: l.fileReviewScope,
                          ),
                        ),
                        if (MediaQuery.sizeOf(context).width > 350) ...[
                          const SizedBox(width: 10),
                          Image.asset(
                            'assets/premium_security_laptop.png',
                            width: 78,
                            height: 74,
                            fit: BoxFit.contain,
                            excludeFromSemantics: true,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(l.fileReviewLimits),
                const SizedBox(height: 6),
                if (busy) ...[
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      total == null
                          ? l.fileReviewOpening
                          : '${l.fileReviewProcessed}: ${_results.length} / $total',
                    ),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: total == null || total == 0
                        ? null
                        : _results.length / total,
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      onPressed: _cancel,
                      child: Text(
                        MaterialLocalizations.of(context).cancelButtonLabel,
                      ),
                    ),
                  ),
                ] else ...[
                  CheckboxListTile(
                    key: const Key('file-review-consent'),
                    contentPadding: EdgeInsets.zero,
                    value: _consented,
                    title: Text(l.fileReviewConsent),
                    controlAffinity: ListTileControlAffinity.leading,
                    onChanged: (value) =>
                        setState(() => _consented = value ?? false),
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        icon: const Icon(Icons.file_open_outlined),
                        label: Text(l.fileReviewChooseFile),
                        onPressed: _consented
                            ? () => _start(folder: false)
                            : null,
                      ),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.folder_open_outlined),
                        label: Text(l.fileReviewChooseFolder),
                        onPressed: _consented
                            ? () => _start(folder: true)
                            : null,
                      ),
                    ],
                  ),
                  if (_failed || _cancelled)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        _failed ? l.fileReviewFailure : l.fileReviewCancelled,
                      ),
                    ),
                  if (_done) ...[
                    const SizedBox(height: 16),
                    Text(
                      '${l.fileReviewProgress}: $reviewed',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(l.fileReviewNotVerdict),
                    if (skipped > 0) Text('${l.fileReviewSkipped}: $skipped'),
                    if (_partial) Text(l.fileReviewPartialScope),
                    if (reviewed == 0) Text(l.fileReviewEmpty),
                    for (final (index, result) in _results.indexed)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: _FileResultTile(
                          key: ValueKey((result.reviewedAt, index)),
                          l: l,
                          result: result,
                          expanded: _results.length == 1,
                          onDraft: !widget.canDraft || result.sha256 == null
                              ? null
                              : () {
                                  if (widget.sessionActive.value) {
                                    Navigator.of(
                                      context,
                                    ).pop<ScanReportSnapshot>(
                                      result.toReport(),
                                    );
                                  }
                                },
                        ),
                      ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FileResultTile extends StatelessWidget {
  const _FileResultTile({
    super.key,
    required this.l,
    required this.result,
    required this.expanded,
    this.onDraft,
  });
  final AppLocalizations l;
  final AccessibleFileResult result;
  final bool expanded;
  final VoidCallback? onDraft;

  @override
  Widget build(BuildContext context) {
    final (kind, icon) = switch (result.kind) {
      FileReviewKind.apk => (l.fileReviewApk, Icons.android_outlined),
      FileReviewKind.zip => (l.fileReviewArchive, Icons.folder_zip_outlined),
      FileReviewKind.file => (l.fileReviewFile, Icons.description_outlined),
    };
    final status = switch (result.status) {
      FileInspectionStatus.inspected => l.fileReviewInspected,
      FileInspectionStatus.fingerprintOnly => l.fileReviewFingerprint,
      FileInspectionStatus.partial => l.fileReviewPartial,
      FileInspectionStatus.limited => l.fileReviewLimited,
      FileInspectionStatus.unavailable => l.fileReviewUnavailable,
    };
    final signature = result.signature;
    final manifest = result.manifest;
    return CitizenSurface(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        initiallyExpanded: expanded,
        leading: Icon(icon, color: CitizenPalette.accentFor(context)),
        title: Text(
          result.name.isEmpty ? l.fileReviewFile : result.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text('$kind\n$status'),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (result.sizeBytes case final bytes?)
            Text('${l.fileReviewBytes}: $bytes'),
          if (result.sha256 case final hash?) ...[
            const SizedBox(height: 6),
            Text('SHA-256', style: Theme.of(context).textTheme.titleSmall),
            Row(
              children: [
                Expanded(child: SelectableText(hash)),
                IconButton(
                  icon: const Icon(Icons.copy_outlined),
                  tooltip: MaterialLocalizations.of(context).copyButtonLabel,
                  onPressed: () => Clipboard.setData(ClipboardData(text: hash)),
                ),
              ],
            ),
          ],
          if (signature != null) ...[
            const SizedBox(height: 8),
            Text(
              l.fileReviewSignature,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            Text(
              '${switch (signature.status) {
                ApkVerificationStatus.verified => l.fileReviewVerified,
                ApkVerificationStatus.notVerified => l.fileReviewNotVerified,
                ApkVerificationStatus.unavailable => l.fileReviewVerifyUnavailable,
              }}${signature.sdk == null ? '' : ' · Android API ${signature.sdk}'}'
              '${signature.schemes.isEmpty ? '' : ' · ${signature.schemes.join(', ')}'}',
            ),
            Text(l.fileReviewSignatureScope),
            if (signature.status == ApkVerificationStatus.notVerified)
              Text(l.fileReviewSignatureFailed),
          ],
          if (manifest != null) ...[
            const SizedBox(height: 8),
            Text(
              '${l.fileReviewPackage}: ${manifest.packageName ?? l.deviceReviewUnknown}',
            ),
            if (manifest.applicationLabel case final label?) Text(label),
            if (manifest.versionName != null || manifest.versionCode != null)
              Text(
                '${l.deviceReviewVersion}: ${[?manifest.versionName, ?manifest.versionCode].join(' / ')}',
              ),
            if (manifest.minSdk case final sdk?)
              Text('${l.fileReviewMinSdk}: $sdk'),
            if (manifest.targetSdk case final sdk?)
              Text('${l.fileReviewTargetSdk}: $sdk'),
            if (result.permissionCount case final count?)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text('${l.fileReviewRequested}: $count'),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final permission in manifest.permissions)
                    Text(permission),
                ],
              ),
          ],
          if (result.archiveCount case final count?)
            Text('${l.fileReviewArchiveEntries}: $count'),
          if (result.declaredExpandedBytes case final bytes?)
            Text('${l.fileReviewExpandedBytes}: $bytes'),
          if (result.archiveNames.isNotEmpty)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(l.fileReviewPreview),
              children: [for (final name in result.archiveNames) Text(name)],
            ),
          if (result.observations.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              l.fileReviewObservations,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            for (final observation in result.observations)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(switch (observation) {
                  FileObservation.formatMismatch => l.fileReviewMismatch,
                  FileObservation.incompleteArchive =>
                    l.fileReviewIncompleteArchive,
                  FileObservation.nestedArchive => l.fileReviewNested,
                  FileObservation.executableEntries => l.fileReviewExecutables,
                  FileObservation.compressionLimit => l.fileReviewRatio,
                  FileObservation.debuggable => l.fileReviewDebuggable,
                  FileObservation.permissionListLimited =>
                    l.fileReviewPermissionLimit,
                  FileObservation.unsupportedArchive =>
                    l.fileReviewUnsupportedArchive,
                }),
              ),
          ],
          if (onDraft != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.edit_note_outlined),
                label: Text(l.reportCreateFromScan),
                onPressed: onDraft,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
