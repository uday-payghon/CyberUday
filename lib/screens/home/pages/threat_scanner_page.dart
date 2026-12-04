import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/cyber_design_system.dart';
import '../../../core/localization/scanner_presentation.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/incoming_share_payload.dart';
import '../../../models/threat_analysis.dart';
import '../../../models/cyber_risk_signal.dart';
import '../../../services/auth_service.dart';
import '../../../services/firebase_service.dart';
import '../../../services/citizen_firebase_boundary.dart';
import '../../../services/pdf_service.dart';
import '../../../services/manual_file_upload_service.dart';
import '../../../services/share_threat_analysis_service.dart';
import '../../../services/threat_analysis_engine.dart';
import '../../../models/local_report_draft.dart';
import '../../../widgets/cyber_status_dialog.dart';
import 'report_crime_page.dart';
import '../widgets/home_shared_widgets.dart';

class ThreatScannerPage extends StatefulWidget {
  const ThreatScannerPage({
    super.key,
    this.incomingShare,
    this.uploadService,
    this.onCreateReport,
    this.onAnalysisFinished,
  });
  final ValueChanged<ScanReportSnapshot>? onCreateReport;
  final ValueChanged<ThreatAnalysisResult>? onAnalysisFinished;

  final IncomingSharePayload? incomingShare;
  final ManualFileUploadService? uploadService;

  @override
  State<ThreatScannerPage> createState() => _ThreatScannerPageState();
}

class _ThreatScannerPageState extends State<ThreatScannerPage> {
  final TextEditingController _intakeController = TextEditingController();
  final ThreatAnalysisEngine _analysisEngine = const ThreatAnalysisEngine();
  late final ManualFileUploadService _uploadService;
  ShareThreatAnalysis? _shareAnalysis;
  ThreatAnalysisResult? _analysisResult;
  ThreatAnalysisStage _analysisStage = ThreatAnalysisStage.receiving;
  IncomingSharePayload? _selectedFile;
  bool _isAnalyzing = false;
  bool _isSubmitting = false;
  bool _isPicking = false;
  bool _ownsSelectedFile = false;
  final GlobalKey _resultAnchor = GlobalKey();
  String _analyzedSummary = '';

  @override
  void initState() {
    super.initState();
    _uploadService = widget.uploadService ?? ManualFileUploadService();
    if (widget.incomingShare?.attachments.isNotEmpty ?? false) {
      _selectedFile = widget.incomingShare;
    }
    _applyIncomingShare();
  }

  @override
  void dispose() {
    if (_ownsSelectedFile && _selectedFile != null) {
      _uploadService.releasePayload(_selectedFile!);
    }
    _intakeController.dispose();
    super.dispose();
  }

  void _applyIncomingShare() {
    final IncomingSharePayload? payload = widget.incomingShare;
    if (payload == null) return;

    if (payload.attachments.isEmpty && payload.urls.isNotEmpty) {
      _intakeController.text = payload.urls.first;
    } else if (payload.attachments.isEmpty && payload.text != null) {
      _intakeController.text = payload.text!;
    }
    _runIncomingAnalysis();
  }

  Future<void> _analyzePayload(IncomingSharePayload payload) async {
    final summary = [
      if (payload.text != null) payload.text!,
      ...payload.urls,
      ...payload.attachments.map((a) => a.displayName),
    ].join('\n');
    if (mounted) {
      setState(() {
        _shareAnalysis = null;
        _analysisResult = null;
        _analysisStage = ThreatAnalysisStage.receiving;
        _isAnalyzing = true;
      });
    }
    final ThreatAnalysisRun run = await _analysisEngine.analyze(
      payload,
      onStage: (stage) {
        if (mounted) setState(() => _analysisStage = stage);
      },
    );
    if (!mounted) return;
    setState(() {
      _shareAnalysis = run.analysis;
      _analysisResult = run.result;
      _analyzedSummary = summary;
      _isAnalyzing = false;
    });
    widget.onAnalysisFinished?.call(run.result);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _resultAnchor.currentContext;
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

  Future<void> _runIncomingAnalysis() async {
    final IncomingSharePayload? payload = widget.incomingShare;
    if (payload != null) await _analyzePayload(payload);
  }

  Future<void> _reanalyzeIncomingShare() => _runIncomingAnalysis();

  Future<void> _pickFile() async {
    if (_isPicking) return;
    setState(() => _isPicking = true);
    try {
      final IncomingSharePayload? payload = await _uploadService.pickFiles();
      if (payload == null) return;
      if (!mounted) {
        _uploadService.releasePayload(payload);
        return;
      }
      _releaseSelectedFile();
      setState(() {
        _selectedFile = payload;
        _ownsSelectedFile = true;
        _intakeController.clear();
        _shareAnalysis = null;
        _analysisResult = null;
      });
    } on ManualFilePickerException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.scannerTryAgain),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.scannerFileChooserError,
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  void _releaseSelectedFile() {
    if (_ownsSelectedFile && _selectedFile != null) {
      _uploadService.releasePayload(_selectedFile!);
    }
    _selectedFile = null;
    _ownsSelectedFile = false;
  }

  void _changeFile() {
    setState(() {
      _releaseSelectedFile();
      _shareAnalysis = null;
      _analysisResult = null;
    });
  }

  Future<void> _analyzeSelectedFile() async {
    final IncomingSharePayload? payload = _selectedFile;
    if (payload != null) await _analyzePayload(payload);
  }

  Future<void> _analyzeIntake() async {
    final String input = _intakeController.text.trim();
    if (input.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.scannerInputRequired),
        ),
      );
      return;
    }

    setState(() {
      _shareAnalysis = null;
      _analysisResult = null;
      _analysisStage = ThreatAnalysisStage.receiving;
      _isAnalyzing = true;
    });
    await _analyzePayload(
      IncomingSharePayload(
        id: 'manual-${DateTime.now().microsecondsSinceEpoch}',
        receivedAt: DateTime.now(),
        text: input,
        attachments: const <IncomingShareAttachment>[],
        sourceApplication: 'Cyber Uday manual scanner',
      ),
    );
  }

  Future<void> _saveScanReport() async {
    if (CitizenFirebaseBoundary.cloudDisabled) {
      final l = AppLocalizations.of(context)!;
      final scan = _analysisResult;
      final summary = _analyzedSummary;
      final export = await showCyberStatusDialog(
        context,
        title: l.betaCloudUnavailableTitle,
        message: l.betaCloudSaveUnavailable,
        primaryLabel: l.betaExportPdf,
        secondaryLabel: MaterialLocalizations.of(context).closeButtonLabel,
      );
      if (!export || !mounted) return;
      try {
        await PdfService.generateReportPdf({
          'id': 'Draft',
          'type': 'Local scan result',
          'description':
              'Status: ${scan?.status.name ?? 'unknown'}; verdict: ${scan?.verdict.name ?? 'unknown'}. Not a guarantee of safety.',
          'evidence': summary,
        });
      } catch (error) {
        if (!mounted) return;
        await showCyberStatusDialog(
          context,
          title: l.reportExportFailedTitle,
          message: error is FormatException
              ? l.reportPdfUnsupported
              : l.betaPdfFailed,
          primaryLabel: MaterialLocalizations.of(context).okButtonLabel,
          tone: CyberDialogTone.error,
        );
      }
      return;
    }
    if (AuthService.instance.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.scannerSignInToSave),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await FirebaseService.instance.submitThreat({
        'headline': 'Threat Scan Request',
        'source': widget.incomingShare != null
            ? 'Android Share Target'
            : _selectedFile != null
            ? 'Manual File Picker'
            : 'Scanner Page',
        'url': _intakeController.text,
        'appName': '',
        'note':
            _selectedFile?.attachments.firstOrNull?.displayName ??
            _intakeController.text,
        if (_selectedFile != null) 'fileType': _selectedFile!.primaryType.label,
        if (_selectedFile?.attachments.firstOrNull?.sizeBytes != null)
          'fileSizeBytes': _selectedFile!.attachments.first.sizeBytes,
        if (widget.incomingShare != null)
          'sharedMimeType': widget.incomingShare!.mimeType,
        if (widget.incomingShare != null)
          'sharedAttachmentCount': widget.incomingShare!.attachments.length,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.scannerReportSaved),
          ),
        );
        _intakeController.clear();
      }
    } catch (_) {
      if (mounted) {
        final l = AppLocalizations.of(context)!;
        await showCyberStatusDialog(
          context,
          title: l.betaCloudUnavailableTitle,
          message: l.scannerTryAgain,
          primaryLabel: MaterialLocalizations.of(context).okButtonLabel,
          tone: CyberDialogTone.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _createReport() {
    final r = _analysisResult;
    if (r == null) return;
    final snapshot = ScanReportSnapshot.fromResult(r, _analyzedSummary);
    if (widget.onCreateReport != null) {
      widget.onCreateReport!(snapshot);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: Text(AppLocalizations.of(context)!.reportCreateFromScan),
          ),
          body: ReportCrimePage(
            initialDraft: LocalReportDraft.blank(scan: snapshot),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool fromShare = widget.incomingShare != null;
    return ListView(
      padding: CyberSpacing.pagePadding,
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ScannerHeader(fromShare: fromShare),
                CyberSpacing.vertical(CyberSpacing.lg),
                _UnifiedScanIntake(
                  controller: _intakeController,
                  isBusy: _isPicking || _isAnalyzing,
                  selectedFile: _selectedFile,
                  onChooseFile: _pickFile,
                  onAnalyzeFile: _analyzeSelectedFile,
                  onChangeFile: _changeFile,
                  onAnalyze: _analyzeIntake,
                ),
                CyberSpacing.vertical(CyberSpacing.md),
                const _ScannerExamples(),
                if (_isAnalyzing) ...[
                  CyberSpacing.vertical(CyberSpacing.lg),
                  _AnalysisProgressCard(stage: _analysisStage),
                ],
                if (_shareAnalysis != null && _analysisResult != null) ...[
                  CyberSpacing.vertical(CyberSpacing.lg),
                  _ShareAnalysisCard(
                    key: _resultAnchor,
                    analysis: _shareAnalysis!,
                    result: _analysisResult!,
                    onAnalyzeAgain: fromShare
                        ? _reanalyzeIncomingShare
                        : _selectedFile != null
                        ? _analyzeSelectedFile
                        : _analyzeIntake,
                    onSaveReport: _saveScanReport,
                    onCreateReport: _createReport,
                    isSaving: _isSubmitting,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ScannerHeader extends StatelessWidget {
  const _ScannerHeader({required this.fromShare});

  final bool fromShare;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context)!;
    return HeroBanner(
      title: localizations.scannerTagline,
      eyebrow: localizations.scannerTitle,
      subtitle: fromShare
          ? localizations.scannerSharedIntro
          : localizations.scannerIntro,
      icon: Icons.radar_rounded,
    );
  }
}

class _UnifiedScanIntake extends StatelessWidget {
  const _UnifiedScanIntake({
    required this.controller,
    required this.isBusy,
    required this.selectedFile,
    required this.onChooseFile,
    required this.onAnalyzeFile,
    required this.onChangeFile,
    required this.onAnalyze,
  });

  final TextEditingController controller;
  final bool isBusy;
  final IncomingSharePayload? selectedFile;
  final VoidCallback onChooseFile;
  final VoidCallback onAnalyzeFile;
  final VoidCallback onChangeFile;
  final VoidCallback onAnalyze;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations localizations = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          localizations.scannerWhatToCheck,
          style: theme.textTheme.titleLarge,
        ),
        CyberSpacing.vertical(CyberSpacing.xs),
        Text(
          localizations.scannerInputHelp,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
          ),
        ),
        CyberSpacing.vertical(CyberSpacing.md),
        Text(
          localizations.scannerFileIntake,
          style: theme.textTheme.labelLarge,
        ),
        CyberSpacing.vertical(CyberSpacing.xs),
        if (selectedFile == null)
          _SecureFileDropZone(isBusy: isBusy, onChooseFile: onChooseFile)
        else
          _SelectedFileCard(
            payload: selectedFile!,
            isBusy: isBusy,
            onAnalyze: onAnalyzeFile,
            onChangeFile: onChangeFile,
          ),
        CyberSpacing.vertical(CyberSpacing.md),
        Row(
          children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: CyberSpacing.sm),
              child: Text(
                localizations.scannerOr,
                style: theme.textTheme.labelMedium,
              ),
            ),
            const Expanded(child: Divider()),
          ],
        ),
        CyberSpacing.vertical(CyberSpacing.md),
        Text(
          localizations.scannerLinkTextIntake,
          style: theme.textTheme.labelLarge,
        ),
        CyberSpacing.vertical(CyberSpacing.xs),
        TextField(
          controller: controller,
          enabled: selectedFile == null && !isBusy,
          minLines: 1,
          maxLines: 3,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) {
            if (!isBusy) onAnalyze();
          },
          decoration: InputDecoration(
            labelText: localizations.scannerInputLabel,
            hintText: localizations.scannerInputHint,
            prefixIcon: const Icon(Icons.link_rounded),
          ),
        ),
        CyberSpacing.vertical(CyberSpacing.sm),
        if (selectedFile == null)
          CyberButton(
            label: localizations.scannerCheckSafely,
            icon: const Icon(Icons.shield_outlined),
            expand: true,
            isLoading: isBusy,
            onPressed: isBusy ? null : onAnalyze,
          ),
        if (selectedFile == null) ...[
          CyberSpacing.vertical(CyberSpacing.xs),
          Text(
            localizations.scannerNothingOpened,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.62),
            ),
          ),
        ],
        CyberSpacing.vertical(CyberSpacing.md),
        Wrap(
          spacing: CyberSpacing.xs,
          runSpacing: CyberSpacing.xs,
          children: [
            _InputTypeChip(localizations.scannerInputUrl),
            _InputTypeChip(localizations.scannerInputText),
            _InputTypeChip(localizations.scannerInputImage),
            _InputTypeChip(localizations.scannerInputPdf),
            _InputTypeChip(localizations.scannerInputApk),
            _InputTypeChip(localizations.scannerInputZip),
            _InputTypeChip(localizations.scannerInputDocuments),
          ],
        ),
      ],
    );
  }
}

class _SecureFileDropZone extends StatefulWidget {
  const _SecureFileDropZone({required this.isBusy, required this.onChooseFile});

  final bool isBusy;
  final VoidCallback onChooseFile;

  @override
  State<_SecureFileDropZone> createState() => _SecureFileDropZoneState();
}

class _SecureFileDropZoneState extends State<_SecureFileDropZone> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations localizations = AppLocalizations.of(context)!;
    final bool highlighted = _hovered || _focused;
    final Duration motion = CyberMotion.duration(context, CyberMotion.standard);
    return Semantics(
      button: true,
      label: localizations.scannerChooseFileSemantic,
      child: MouseRegion(
        cursor: widget.isBusy
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.isBusy ? null : widget.onChooseFile,
            onFocusChange: (focused) => setState(() => _focused = focused),
            borderRadius: CyberRadius.standardRadius,
            child: AnimatedContainer(
              duration: motion,
              curve: CyberMotion.standardCurve,
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 236),
              padding: CyberSpacing.cardPadding,
              decoration: BoxDecoration(
                color: highlighted
                    ? theme.colorScheme.secondaryContainer
                    : theme.colorScheme.surfaceContainerHighest,
                borderRadius: CyberRadius.standardRadius,
                border: Border.all(
                  color: highlighted
                      ? theme.colorScheme.secondary
                      : theme.colorScheme.outlineVariant,
                  width: highlighted ? 2 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: CyberRadius.smallRadius,
                    ),
                    child: Icon(
                      Icons.shield_outlined,
                      color: theme.colorScheme.secondary,
                      size: CyberDimensions.iconLarge,
                    ),
                  ),
                  CyberSpacing.vertical(CyberSpacing.sm),
                  Text(
                    localizations.scannerChooseFileHeading,
                    style: theme.textTheme.titleLarge,
                  ),
                  CyberSpacing.vertical(CyberSpacing.xxs),
                  Text(
                    localizations.scannerSupportedFileTypes,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(
                        alpha: 0.68,
                      ),
                    ),
                  ),
                  CyberSpacing.vertical(CyberSpacing.md),
                  CyberButton(
                    label: localizations.scannerChooseFile,
                    variant: CyberButtonVariant.secondary,
                    icon: const Icon(Icons.upload_file_rounded),
                    isLoading: widget.isBusy,
                    onPressed: widget.isBusy ? null : widget.onChooseFile,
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

class _SelectedFileCard extends StatelessWidget {
  const _SelectedFileCard({
    required this.payload,
    required this.isBusy,
    required this.onAnalyze,
    required this.onChangeFile,
  });

  final IncomingSharePayload payload;
  final bool isBusy;
  final VoidCallback onAnalyze;
  final VoidCallback onChangeFile;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations localizations = AppLocalizations.of(context)!;
    final IncomingShareAttachment attachment = payload.attachments.first;
    return Semantics(
      container: true,
      label:
          '${localizations.scannerSelectedFile}: ${localizedAttachmentName(localizations, attachment)}',
      child: CyberCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  _fileIcon(attachment.contentType),
                  size: CyberDimensions.iconLarge,
                  color: theme.colorScheme.secondary,
                ),
                CyberSpacing.horizontal(CyberSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localizedAttachmentName(localizations, attachment),
                        style: theme.textTheme.titleMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                      CyberSpacing.vertical(CyberSpacing.xxs),
                      Text(
                        '${localizations.scannerFileType}: ${localizedContentType(localizations, attachment.contentType)}\n${localizations.scannerFileSize}: ${_sizeLabel(attachment.sizeBytes)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.68,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            CyberSpacing.vertical(CyberSpacing.md),
            Wrap(
              spacing: CyberSpacing.xs,
              runSpacing: CyberSpacing.xs,
              children: [
                CyberButton(
                  label: localizations.scannerCheckSafely,
                  icon: const Icon(Icons.shield_outlined),
                  isLoading: isBusy,
                  onPressed: isBusy ? null : onAnalyze,
                ),
                TextButton.icon(
                  onPressed: isBusy ? null : onChangeFile,
                  icon: const Icon(Icons.swap_horiz_rounded),
                  label: Text(localizations.scannerChangeFile),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static IconData _fileIcon(IncomingShareContentType type) => switch (type) {
    IncomingShareContentType.image => Icons.image_outlined,
    IncomingShareContentType.pdf => Icons.picture_as_pdf_outlined,
    IncomingShareContentType.apk => Icons.android_rounded,
    IncomingShareContentType.archive => Icons.folder_zip_outlined,
    IncomingShareContentType.document => Icons.description_outlined,
    _ => Icons.insert_drive_file_outlined,
  };

  static String _sizeLabel(int? bytes) {
    if (bytes == null) return '—';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

class _InputTypeChip extends StatelessWidget {
  const _InputTypeChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Chip(
    label: Text(label),
    visualDensity: VisualDensity.compact,
    side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
  );
}

class _ScannerExamples extends StatelessWidget {
  const _ScannerExamples();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations localizations = AppLocalizations.of(context)!;
    final List<({String label, IconData icon})> examples =
        <({String label, IconData icon})>[
          (
            label: localizations.scannerExampleSuspiciousLink,
            icon: Icons.link_rounded,
          ),
          (
            label: localizations.scannerExampleUnknownApk,
            icon: Icons.android_rounded,
          ),
          (
            label: localizations.scannerExamplePdf,
            icon: Icons.picture_as_pdf_outlined,
          ),
          (
            label: localizations.scannerExampleScreenshot,
            icon: Icons.image_outlined,
          ),
        ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          localizations.scannerExamplesTitle,
          style: theme.textTheme.titleMedium,
        ),
        CyberSpacing.vertical(CyberSpacing.xs),
        Wrap(
          spacing: CyberSpacing.xs,
          runSpacing: CyberSpacing.xs,
          children: [
            for (final (:label, :icon) in examples)
              Chip(
                avatar: Icon(
                  icon,
                  size: 16,
                  color: theme.colorScheme.secondary,
                ),
                label: Text(label),
                visualDensity: VisualDensity.compact,
                side: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
          ],
        ),
      ],
    );
  }
}

class _ShareAnalysisCard extends StatelessWidget {
  const _ShareAnalysisCard({
    super.key,
    required this.analysis,
    required this.result,
    required this.onAnalyzeAgain,
    required this.onSaveReport,
    required this.onCreateReport,
    required this.isSaving,
  });

  final ShareThreatAnalysis analysis;
  final ThreatAnalysisResult result;
  final VoidCallback onAnalyzeAgain;
  final VoidCallback onSaveReport;
  final VoidCallback onCreateReport;
  final bool isSaving;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations localizations = AppLocalizations.of(context)!;
    final CyberRiskSignal signal = CyberRiskSignal.fromResult(result);
    final bool isIncomplete =
        result.verdict == ThreatVerdict.unknown ||
        result.status != ThreatResultStatus.complete;
    final (
      CyberCardVariant variant,
      CyberStatus status,
      String statusLabel,
    ) = switch (signal.level) {
      CyberRiskLevel.low => (
        CyberCardVariant.status,
        CyberStatus.safe,
        localizedRiskLabel(localizations, signal.level),
      ),
      CyberRiskLevel.caution => (
        CyberCardVariant.standard,
        CyberStatus.warning,
        localizedRiskLabel(localizations, signal.level),
      ),
      CyberRiskLevel.high || CyberRiskLevel.critical => (
        CyberCardVariant.criticalAlert,
        CyberStatus.danger,
        localizedRiskLabel(localizations, signal.level),
      ),
      CyberRiskLevel.unknown => (
        CyberCardVariant.standard,
        CyberStatus.neutral,
        localizedRiskLabel(localizations, signal.level),
      ),
    };

    return CyberCard(
      variant: variant,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            localizations.scannerResult,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.secondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          CyberSpacing.vertical(CyberSpacing.xs),
          CyberStatusIndicator(status: status, label: statusLabel),
          CyberSpacing.vertical(CyberSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  localizedRiskLabel(localizations, signal.level),
                  style: theme.textTheme.headlineSmall,
                ),
              ),
              if (isIncomplete)
                Text(
                  localizations.scannerIncomplete,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.62),
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          CyberSpacing.vertical(CyberSpacing.xs),
          Text(
            localizations.scannerWhatThisMeans,
            style: theme.textTheme.titleSmall,
          ),
          CyberSpacing.vertical(CyberSpacing.xs),
          Text(
            localizedRiskSummary(localizations, signal.level),
            style: theme.textTheme.bodyMedium,
          ),
          if (isIncomplete) ...[
            CyberSpacing.vertical(CyberSpacing.sm),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(CyberSpacing.sm),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: CyberRadius.smallRadius,
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: Text(
                localizations.scannerIncompleteDescription,
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
          CyberSpacing.vertical(CyberSpacing.md),
          Text(
            localizations.scannerWhatToDoNow,
            style: theme.textTheme.titleSmall,
          ),
          CyberSpacing.vertical(CyberSpacing.xs),
          Text(
            localizedRiskAction(localizations, signal.level),
            style: theme.textTheme.bodyMedium,
          ),
          if (result.structuredEvidence.isNotEmpty ||
              analysis.indicators.isNotEmpty) ...[
            CyberSpacing.vertical(CyberSpacing.sm),
            Material(
              color: Colors.transparent,
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(
                  localizations.scannerViewTechnicalDetails,
                  style: theme.textTheme.titleSmall,
                ),
                children: [
                  Text(
                    localizations.scannerTechnicalDetails,
                    style: theme.textTheme.titleSmall,
                  ),
                  CyberSpacing.vertical(CyberSpacing.xs),
                  _DevelopmentDetail(
                    label: localizations.scannerAnalysisMethod,
                    value: analysis.analyzerName,
                  ),
                  _DevelopmentDetail(
                    label: localizations.scannerDuration,
                    value: '${result.durationMs} ms',
                  ),
                  if (analysis.indicators.isNotEmpty) ...[
                    Text(
                      localizations.scannerIndicators,
                      style: theme.textTheme.labelMedium,
                    ),
                    for (final String indicator in analysis.indicators)
                      Text('- $indicator', style: theme.textTheme.bodySmall),
                  ],
                  for (final MapEntry<String, List<String>> category
                      in result.structuredEvidence.entries)
                    Padding(
                      padding: const EdgeInsets.only(bottom: CyberSpacing.sm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            category.key,
                            style: theme.textTheme.labelMedium,
                          ),
                          for (final String item in category.value)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: CyberSpacing.xxs,
                              ),
                              child: Text(
                                '- $item',
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (kDebugMode)
            Material(
              color: Colors.transparent,
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(localizations.scannerTechnicalDetails),
                children: [
                  _DevelopmentDetail(
                    label: localizations.scannerRequestId,
                    value: result.requestId,
                  ),
                  _DevelopmentDetail(
                    label: localizations.scannerFileType,
                    value: result.detectedType == null
                        ? '—'
                        : localizedContentType(
                            localizations,
                            result.detectedType!,
                          ),
                  ),
                  _DevelopmentDetail(
                    label: localizations.scannerSha256,
                    value: result.sha256 ?? localizations.scannerNotAvailable,
                  ),
                  _DevelopmentDetail(
                    label: localizations.scannerDuration,
                    value: '${result.durationMs} ms',
                  ),
                ],
              ),
            ),
          CyberSpacing.vertical(CyberSpacing.sm),
          Wrap(
            spacing: CyberSpacing.xs,
            runSpacing: CyberSpacing.xs,
            children: [
              CyberButton(
                label: localizations.reportCreateFromScan,
                icon: const Icon(Icons.edit_note_rounded),
                onPressed: onCreateReport,
              ),
              CyberButton(
                label: localizations.scannerSaveReport,
                variant: CyberButtonVariant.secondary,
                icon: const Icon(Icons.bookmark_add_outlined),
                isLoading: isSaving,
                onPressed: isSaving ? null : onSaveReport,
              ),
              TextButton.icon(
                onPressed: onAnalyzeAgain,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(localizations.scannerTryAgain),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AnalysisProgressCard extends StatelessWidget {
  const _AnalysisProgressCard({required this.stage});

  final ThreatAnalysisStage stage;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations localizations = AppLocalizations.of(context)!;
    final List<ThreatAnalysisStage> stages = ThreatAnalysisStage.values;
    final int currentIndex = stages.indexOf(stage);
    return CyberCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: MediaQuery.disableAnimationsOf(context)
                    ? Icon(
                        Icons.radar_rounded,
                        size: 20,
                        color: theme.colorScheme.secondary,
                      )
                    : CircularProgressIndicator(
                        strokeWidth: 2,
                        color: theme.colorScheme.secondary,
                      ),
              ),
              CyberSpacing.horizontal(CyberSpacing.sm),
              Text(
                localizations.scannerProgressTitle,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.secondary,
                ),
              ),
            ],
          ),
          CyberSpacing.vertical(CyberSpacing.sm),
          Text(
            localizedAnalysisStage(localizations, stage),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
            ),
          ),
          CyberSpacing.vertical(CyberSpacing.sm),
          LinearProgressIndicator(
            value: (currentIndex + 1) / stages.length,
            color: theme.colorScheme.secondary,
            backgroundColor: theme.colorScheme.secondaryContainer,
          ),
          CyberSpacing.vertical(CyberSpacing.xs),
          Text(
            localizations.scannerProgressReassurance,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.62),
            ),
          ),
        ],
      ),
    );
  }
}

class _DevelopmentDetail extends StatelessWidget {
  const _DevelopmentDetail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: CyberSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: theme.textTheme.labelMedium),
          ),
          Expanded(
            child: SelectableText(value, style: theme.textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}
