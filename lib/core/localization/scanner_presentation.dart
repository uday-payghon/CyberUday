import '../../l10n/app_localizations.dart';
import '../../models/cyber_risk_signal.dart';
import '../../models/incoming_share_payload.dart';
import '../../models/threat_analysis.dart';

String localizedContentType(
  AppLocalizations localizations,
  IncomingShareContentType type,
) => switch (type) {
  IncomingShareContentType.image => localizations.scannerTypeImage,
  IncomingShareContentType.pdf => localizations.scannerTypePdf,
  IncomingShareContentType.document => localizations.scannerTypeDocument,
  IncomingShareContentType.link => localizations.scannerTypeLink,
  IncomingShareContentType.message => localizations.scannerTypeMessage,
  IncomingShareContentType.apk => localizations.scannerTypeApk,
  IncomingShareContentType.archive => localizations.scannerTypeArchive,
  IncomingShareContentType.audio => localizations.scannerTypeAudio,
  IncomingShareContentType.video => localizations.scannerTypeVideo,
  IncomingShareContentType.executable => localizations.scannerTypeExecutable,
  IncomingShareContentType.script => localizations.scannerTypeScript,
  IncomingShareContentType.unsupported => localizations.scannerTypeUnsupported,
};

String localizedAttachmentName(
  AppLocalizations localizations,
  IncomingShareAttachment attachment,
) {
  final String? fileName = attachment.fileName?.trim();
  if (fileName != null && fileName.isNotEmpty) return fileName;
  return '${localizations.shareReceived} ${localizedContentType(localizations, attachment.contentType).toLowerCase()}';
}

String localizedRiskLabel(
  AppLocalizations localizations,
  CyberRiskLevel level,
) => switch (level) {
  CyberRiskLevel.low => localizations.scannerRiskLow,
  CyberRiskLevel.caution => localizations.scannerRiskCaution,
  CyberRiskLevel.high => localizations.scannerRiskHigh,
  CyberRiskLevel.critical => localizations.scannerRiskCritical,
  CyberRiskLevel.unknown => localizations.scannerRiskUnknown,
};

String localizedRiskSummary(
  AppLocalizations localizations,
  CyberRiskLevel level,
) => switch (level) {
  CyberRiskLevel.low => localizations.scannerLowSummary,
  CyberRiskLevel.caution => localizations.scannerCautionSummary,
  CyberRiskLevel.high => localizations.scannerHighSummary,
  CyberRiskLevel.critical => localizations.scannerCriticalSummary,
  CyberRiskLevel.unknown => localizations.scannerUnknownSummary,
};

String localizedRiskAction(
  AppLocalizations localizations,
  CyberRiskLevel level,
) => switch (level) {
  CyberRiskLevel.low => localizations.scannerLowRiskAction,
  CyberRiskLevel.caution => localizations.scannerCautionAction,
  CyberRiskLevel.high ||
  CyberRiskLevel.critical => localizations.scannerHighRiskAction,
  CyberRiskLevel.unknown => localizations.scannerCautionAction,
};

String localizedAnalysisStage(
  AppLocalizations localizations,
  ThreatAnalysisStage stage,
) => switch (stage) {
  ThreatAnalysisStage.receiving => localizations.scannerStageSecuringInput,
  ThreatAnalysisStage.identifying => localizations.scannerStageIdentifyingType,
  ThreatAnalysisStage.extractingIndicators =>
    localizations.scannerStageInspecting,
  ThreatAnalysisStage.checkingThreats => localizations.scannerStageChecking,
  ThreatAnalysisStage.calculatingRisk => localizations.scannerStageCalculating,
  ThreatAnalysisStage.preparingResult => localizations.scannerStagePreparing,
};
