import 'package:flutter/material.dart';
import 'package:crypto/crypto.dart';
import '../widgets/home_shared_widgets.dart';
import '../../../services/pdf_service.dart';
import '../../../services/localization_service.dart';
import 'package:flutter/foundation.dart';
import '../../../models/local_report_draft.dart';
import '../../../services/local_report_draft_store.dart';
import '../../../services/manual_file_picker.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/cyber_design_system.dart';
import '../../../services/citizen_firebase_boundary.dart';
import '../../../services/report_file_export.dart';
import '../../../core/localization/app_localizations_helper.dart';
import '../../../widgets/cyber_status_dialog.dart';

class ReportCrimePage extends StatefulWidget {
  const ReportCrimePage({
    super.key,
    this.exportPdf,
    this.initialDraft,
    this.draftStore,
    this.evidencePicker,
    this.exportEvidence,
    this.onDraftKept,
  });
  final Future<void> Function(Map<String, dynamic>)? exportPdf;
  final LocalReportDraft? initialDraft;
  final LocalReportDraftStore? draftStore;
  final ValueChanged<String>? onDraftKept;
  final ManualFilePicker? evidencePicker;
  final Future<void> Function(String name, Uint8List bytes, String mime)?
  exportEvidence;

  @override
  State<ReportCrimePage> createState() => _ReportCrimePageState();
}

class _ReportCrimePageState extends State<ReportCrimePage> {
  final _descController = TextEditingController();
  final _timelineController = TextEditingController();
  final _evidenceController = TextEditingController();
  late LocalReportDraft _draft;
  final List<LocalReportEvidence> _attachments = [];
  List<LocalReportDraft> _saved = [];
  List<LocalReportDraft> _legacy = [];
  bool _legacyChecked = false, _legacyFailed = false;
  bool _consent = false, _busy = false, _loading = true;
  String? _message;
  bool _applyingDraft = false;
  final GlobalKey _detailsAnchor = GlobalKey();

  @override
  void initState() {
    super.initState();
    _applyDraft(widget.initialDraft ?? LocalReportDraft.blank());
    for (final c in [
      _descController,
      _timelineController,
      _evidenceController,
    ]) {
      c.addListener(_markEdited);
    }
    _loadSaved();
  }

  void _applyDraft(LocalReportDraft d) {
    _applyingDraft = true;
    _draft = d;
    _descController.text = d.description;
    _timelineController.text = d.timeline;
    _evidenceController.text = d.notes;
    _attachments
      ..clear()
      ..addAll(d.attachments);
    _applyingDraft = false;
  }

  void _markEdited() {
    if (mounted && !_applyingDraft) setState(() => _message = _l.reportUnsaved);
  }

  LocalReportDraft _current() => LocalReportDraft(
    id: _draft.id,
    description: _descController.text.trim(),
    timeline: _timelineController.text.trim(),
    notes: _evidenceController.text.trim(),
    updatedAt: DateTime.now().toUtc(),
    scan: _draft.scan,
    attachments: List.unmodifiable(_attachments),
  );
  AppLocalizations get _l =>
      appLocalizationsFor(LocalizationService.instance.currentLocale.value);
  Future<void> _loadSaved() async {
    try {
      final items = await widget.draftStore?.list() ?? <LocalReportDraft>[];
      if (mounted) {
        setState(() {
          _saved = items;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _message = _l.reportStorageFailed;
          _loading = false;
        });
      }
    }
  }

  Future<void> _recoverLegacy() async {
    final consent = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: Text(_l.reportLegacyWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(MaterialLocalizations.of(c).cancelButtonLabel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(_l.reportLegacyOpen),
          ),
        ],
      ),
    );
    if (consent != true || !mounted) return;
    try {
      final result = await widget.draftStore!.readLegacyForRecovery();
      if (mounted) {
        setState(() {
          _legacy = result.drafts;
          _legacyChecked = true;
          _legacyFailed = result.skipped;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _legacy = [];
          _legacyChecked = true;
          _legacyFailed = true;
        });
      }
    }
  }

  Future<void> _saveLocal() async {
    if (!_consent || widget.draftStore == null) {
      setState(() => _message = _l.reportStorageConsent);
      return;
    }
    final d = _current();
    try {
      d.validate();
    } catch (_) {
      setState(() => _message = _l.reportValidation);
      return;
    }
    setState(() => _busy = true);
    try {
      await widget.draftStore!.save(d);
      if (mounted) widget.onDraftKept?.call(d.id);
      await _loadSaved();
      if (mounted) {
        setState(() {
          _draft = d;
          _message = _l.reportSavedLocal;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _message = _l.reportStorageFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickEvidence() async {
    if (_busy || _attachments.length >= 2) return;
    setState(() => _busy = true);
    try {
      final f = await (widget.evidencePicker ?? createManualFilePicker())
          .pickFile(apkOnly: false, maxBytes: LocalReportEvidence.maxBytes);
      if (f == null || !mounted) return;
      final e = LocalReportEvidence.fromPicked(f);
      if (_attachments.any((a) => a.hash == e.hash)) return;
      setState(() {
        _attachments.add(e);
        _message = _l.reportUnsaved;
      });
    } catch (_) {
      if (mounted) setState(() => _message = _l.reportAttachmentFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(LocalReportDraft d) async {
    final yes = await showCyberStatusDialog(
      context,
      title: _l.reportDelete,
      message: _l.reportDeleteConfirm,
      primaryLabel: MaterialLocalizations.of(context).deleteButtonTooltip,
      secondaryLabel: MaterialLocalizations.of(context).cancelButtonLabel,
      tone: CyberDialogTone.warning,
    );
    if (!yes || !mounted) return;
    try {
      await widget.draftStore!.delete(d.id);
      if (mounted) setState(() => _message = _l.reportDeleted);
      if (mounted && _draft.id == d.id) {
        setState(() => _applyDraft(LocalReportDraft.blank()));
      }
      await _loadSaved();
    } catch (_) {
      if (mounted) setState(() => _message = _l.reportStorageFailed);
    }
  }

  Future<void> _openSaved(LocalReportDraft d) async {
    final changed =
        _descController.text != _draft.description ||
        _timelineController.text != _draft.timeline ||
        _evidenceController.text != _draft.notes ||
        _attachments.length != _draft.attachments.length;
    if (changed) {
      final yes = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          content: Text(_l.reportReplaceConfirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text(MaterialLocalizations.of(c).cancelButtonLabel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(_l.reportOpen),
            ),
          ],
        ),
      );
      if (yes != true || !mounted) return;
    }
    if (mounted) {
      setState(() {
        _applyDraft(d);
        _message = _l.reportOpenedLocal;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_l.reportOpenedLocal)));
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final target = _detailsAnchor.currentContext;
        if (mounted && target != null) {
          Scrollable.ensureVisible(
            target,
            alignment: 0.05,
            duration: CyberMotion.duration(context, CyberMotion.standard),
            curve: CyberMotion.standardCurve,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _descController.dispose();
    _timelineController.dispose();
    _evidenceController.dispose();
    super.dispose();
  }

  Future<void> _generatePdf() async {
    try {
      _current().validate();
    } catch (_) {
      setState(() => _message = _l.reportValidation);
      return;
    }
    if (_descController.text.isNotEmpty) {
      final draft = _current().pdfData;
      try {
        await (widget.exportPdf ?? PdfService.generateReportPdf)(draft);
      } catch (error) {
        if (mounted) {
          await showCyberStatusDialog(
            context,
            title: _l.reportExportFailedTitle,
            message: error is FormatException
                ? _l.reportPdfUnsupported
                : _l.betaPdfFailed,
            primaryLabel: MaterialLocalizations.of(context).okButtonLabel,
            tone: CyberDialogTone.error,
          );
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            LocalizationService.instance.translate('report_fill_first'),
          ),
        ),
      );
      return;
    }
  }

  Future<void> _exportEvidence(LocalReportEvidence evidence) async {
    String feedback;
    try {
      if (sha256.convert(evidence.bytes).toString() != evidence.hash) {
        throw const LocalDraftException('attachment');
      }
      await (widget.exportEvidence ?? downloadReportFile)(
        evidence.name,
        evidence.bytes,
        evidence.type,
      );
      feedback = _l.reportEvidenceExported;
    } catch (_) {
      feedback = _l.reportEvidenceExportFailed;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(feedback)));
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String>(
    valueListenable: LocalizationService.instance.currentLocale,
    builder: (context, locale, _) => _buildReport(context),
  );

  Widget _buildReport(BuildContext context) {
    final beta = appLocalizationsFor(
      LocalizationService.instance.currentLocale.value,
    );
    return Material(
      type: MaterialType.transparency,
      child: ListView(
        children: [
          Text(
            beta.reportLocalLabel,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 12),
          HeroBanner(
            title: beta.reportTitle,
            subtitle: beta.reportDetailsHelp,
            icon: Icons.assignment_outlined,
          ),
          const SizedBox(height: 18),
          if (CitizenFirebaseBoundary.cloudDisabled) ...[
            Text(
              beta.betaSubmissionUnavailable,
              key: const Key('beta-submission-unavailable'),
            ),
            const SizedBox(height: 12),
            Text(beta.betaHistoryUnavailable),
            const SizedBox(height: 18),
          ],
          Text(
            widget.draftStore == null
                ? beta.betaLocalDraftNotice
                : beta.reportStorageNotice,
          ),
          const SizedBox(height: 12),
          if (_draft.scan != null)
            ExpansionTile(
              key: ValueKey('scan-evidence-${_draft.id}'),
              initiallyExpanded: true,
              title: Text(beta.reportScanEvidence),
              children: [SelectableText(_draft.scan!.reportText)],
            ),
          SectionCard(
            key: _detailsAnchor,
            title: beta.reportDetailsStep,
            subtitle: beta.reportDetailsHelp,
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                children: [
                  FieldPlaceholder(
                    label: LocalizationService.instance.translate(
                      'report_description_label',
                    ),
                    controller: _descController,
                  ),
                  const SizedBox(height: 12),
                  FieldPlaceholder(
                    label: LocalizationService.instance.translate(
                      'report_timeline_label',
                    ),
                    controller: _timelineController,
                  ),
                  const SizedBox(height: 12),
                  FieldPlaceholder(
                    label: LocalizationService.instance.translate(
                      'report_evidence_label',
                    ),
                    controller: _evidenceController,
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      beta.reportEvidenceStep,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(beta.reportAttachmentHelp),
                  ),
                  const SizedBox(height: 12),
                  for (final e in _attachments) ...[
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        e.type == 'image/png'
                            ? Icons.image_outlined
                            : e.type == 'application/pdf'
                            ? Icons.picture_as_pdf_outlined
                            : Icons.description_outlined,
                      ),
                      title: Text(e.name),
                      subtitle: Text('${e.type} | ${e.bytes.length} bytes'),
                      trailing: IconButton(
                        tooltip: beta.reportRemove,
                        icon: const Icon(Icons.close),
                        onPressed: _busy
                            ? null
                            : () => setState(() {
                                _attachments.remove(e);
                                _message = _l.reportUnsaved;
                              }),
                      ),
                    ),
                    if (kIsWeb || widget.exportEvidence != null)
                      OutlinedButton.icon(
                        onPressed: _busy ? null : () => _exportEvidence(e),
                        icon: const Icon(Icons.download_outlined),
                        label: Text(beta.reportEvidenceDownload),
                      ),
                    ExpansionTile(
                      title: Text(beta.reportMetadata),
                      children: [SelectableText(e.reportText)],
                    ),
                  ],
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      onPressed: _busy || _attachments.length >= 2
                          ? null
                          : _pickEvidence,
                      icon: const Icon(Icons.attach_file),
                      label: Text(beta.reportAttach),
                    ),
                  ),
                  Text(beta.reportEvidenceExportWarning),
                  Text(beta.reportPortableUnavailable),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      beta.reportSaveStep,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  if (_message != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          _message!,
                          key: const Key('local-report-message'),
                        ),
                      ),
                    ),
                  if (widget.draftStore != null)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _consent,
                      onChanged: _busy
                          ? null
                          : (v) => setState(() => _consent = v ?? false),
                      title: Text(beta.reportStorageConsent),
                    ),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      if (widget.draftStore != null)
                        ActionChipWidget(
                          label: beta.reportSaveLocal,
                          icon: Icons.save_outlined,
                          isLoading: _busy,
                          onTap: _saveLocal,
                        ),
                      ActionChipWidget(
                        label: LocalizationService.instance.translate(
                          'report_generate_pdf',
                        ),
                        icon: Icons.description_rounded,
                        onTap: _generatePdf,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (widget.draftStore != null) ...[
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: _recoverLegacy,
              icon: const Icon(Icons.restore),
              label: Text(beta.reportLegacyOpen),
            ),
            Text(beta.reportLegacyWarning),
            if (_legacyFailed)
              Semantics(liveRegion: true, child: Text(beta.reportLegacyFailed))
            else if (_legacyChecked && _legacy.isEmpty)
              Text(beta.reportLegacyEmpty),
            for (final d in _legacy)
              ListTile(
                title: Text(
                  d.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${beta.reportLegacyItem} • ${d.updatedAt.toLocal()}',
                ),
                trailing: IconButton(
                  tooltip: beta.reportOpen,
                  icon: const Icon(Icons.visibility_outlined),
                  onPressed: () => _openSaved(d),
                ),
              ),
            Text(
              beta.reportSavedDrafts,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (_loading) const LinearProgressIndicator(),
            if (!_loading && _saved.isEmpty) Text(beta.reportNoDrafts),
            for (final d in _saved)
              ListTile(
                title: Text(
                  d.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(d.updatedAt.toLocal().toString()),
                onTap: () => _openSaved(d),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: beta.reportOpen,
                      icon: const Icon(Icons.folder_open_outlined),
                      onPressed: () => _openSaved(d),
                    ),
                    IconButton(
                      tooltip: beta.reportDelete,
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _delete(d),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 14),
        ],
      ),
    );
  }
}
