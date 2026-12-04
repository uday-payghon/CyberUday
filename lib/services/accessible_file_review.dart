import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/local_report_draft.dart';
import 'apk_static_analysis.dart';
import 'archive_static_analysis.dart';
import 'file_hash_service.dart';

enum FileReviewKind { file, apk, zip }

enum FileInspectionStatus {
  inspected,
  fingerprintOnly,
  partial,
  limited,
  unavailable,
}

enum ApkVerificationStatus { verified, notVerified, unavailable }

enum FileObservation {
  formatMismatch,
  incompleteArchive,
  nestedArchive,
  executableEntries,
  compressionLimit,
  debuggable,
  permissionListLimited,
  unsupportedArchive,
}

class ApkCheck {
  const ApkCheck(this.status, {this.sdk, this.schemes = const []});
  final ApkVerificationStatus status;
  final int? sdk;
  final List<String> schemes;
}

class AccessibleFileResult {
  AccessibleFileResult({
    required this.name,
    required this.kind,
    required this.status,
    this.sizeBytes,
    this.sha256,
    this.manifest,
    this.permissionCount,
    this.archiveCount,
    this.declaredExpandedBytes,
    this.archiveNames = const [],
    this.observations = const [],
    this.signature,
  }) : reviewedAt = DateTime.now();

  final String name;
  final FileReviewKind kind;
  final FileInspectionStatus status;
  final int? sizeBytes;
  final String? sha256;
  final ApkManifestMetadata? manifest;
  final int? permissionCount;
  final int? archiveCount;
  final int? declaredExpandedBytes;
  final List<String> archiveNames;
  final List<FileObservation> observations;
  final ApkCheck? signature;
  final DateTime reviewedAt;

  AccessibleFileResult withSignature(ApkCheck check) => AccessibleFileResult(
    name: name,
    kind: kind,
    status:
        check.status == ApkVerificationStatus.verified ||
            status != FileInspectionStatus.inspected
        ? status
        : FileInspectionStatus.partial,
    sizeBytes: sizeBytes,
    sha256: sha256,
    manifest: manifest,
    permissionCount: permissionCount,
    archiveCount: archiveCount,
    declaredExpandedBytes: declaredExpandedBytes,
    archiveNames: archiveNames,
    observations: observations,
    signature: check,
  );

  ScanReportSnapshot toReport() {
    final check = signature;
    final facts = [
      if (sha256 case final hash?) 'SHA-256: $hash',
      if (sizeBytes case final size?) 'File size (bytes): $size',
      if (check != null)
        'APK signature: ${check.status.name}${check.sdk == null ? '' : ' (Android API ${check.sdk})'}'
            '${check.schemes.isEmpty ? '' : ' [${check.schemes.join(', ')}]'}',
      if (manifest?.packageName case final package?) 'APK package: $package',
      if (manifest?.versionName case final version?) 'APK version: $version',
      if (manifest?.minSdk case final sdk?) 'APK minimum SDK: $sdk',
      if (manifest?.targetSdk case final sdk?) 'APK target SDK: $sdk',
      if (permissionCount case final count?)
        'Requested permissions (not grants): $count',
      if (archiveCount case final count?) 'ZIP inventory entries: $count',
      if (declaredExpandedBytes case final size?)
        'ZIP declared expanded bytes: $size',
      ...observations.map(
        (observation) => 'Observation: ${_reportObservation(observation)}',
      ),
      for (final permission in (manifest?.permissions ?? const <String>[]).take(
        8,
      ))
        'Requested permission: $permission',
    ];
    return ScanReportSnapshot(
      requestId: 'file-review-${reviewedAt.microsecondsSinceEpoch}',
      type: kind.name,
      summary: name.isEmpty ? 'Selected file' : name,
      verdict: 'unknown',
      status: status.name,
      analyzedAt: reviewedAt.toUtc(),
      evidence: List.unmodifiable(facts.take(20)),
      limitations: [
        'Local static review only. This is not a malware verdict or guarantee of safety.',
        'A verified APK signature checks integrity for the tested Android version, not publisher trust.',
        'Requested APK permissions are not runtime grants. File contents and paths are not attached.',
        if (facts.length > 20 || (permissionCount ?? 0) > 8)
          'The evidence was summarized; this is not a complete forensic record.',
      ],
    );
  }
}

String _reportObservation(FileObservation observation) => switch (observation) {
  FileObservation.formatMismatch =>
    'The expected format did not match the file.',
  FileObservation.incompleteArchive =>
    'The archive could not be fully inventoried within the limits.',
  FileObservation.nestedArchive =>
    'Nested packages were listed only, not opened.',
  FileObservation.executableEntries =>
    'Some names have executable extensions; entries were not executed.',
  FileObservation.compressionLimit =>
    'The declared compression ratio exceeded a review limit.',
  FileObservation.debuggable =>
    'The manifest marks the application as debuggable.',
  FileObservation.permissionListLimited =>
    'Only a bounded preview of requested permissions is shown.',
  FileObservation.unsupportedArchive =>
    'This archive format was not inspected.',
};

typedef AccessibleSelection = ({int total, bool limited, bool inaccessible});

class AccessibleFileReview {
  const AccessibleFileReview();
  static const channel = MethodChannel('cyberuday/accessible_files');
  static const maxBytes = 25 * 1024 * 1024;
  static bool get available =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<AccessibleSelection?> pick(String id, {required bool folder}) async {
    final data = await channel.invokeMapMethod<String, Object?>('pick', {
      'id': id,
      'folder': folder,
    });
    if (data == null) return null;
    final total = data['total'] as int;
    if (total < 0 || total > 20) throw const FormatException('Invalid scope');
    return (
      total: total,
      limited: data['limited'] == true,
      inaccessible: data['inaccessible'] == true,
    );
  }

  Future<AccessibleFileResult?> next(String id) async {
    final data = await channel.invokeMapMethod<String, Object?>('next', {
      'id': id,
    });
    if (data == null) return null;
    final name = _label(data['name'] as String? ?? '');
    final reference = data['reference'] as String?;
    if (reference == null) {
      return AccessibleFileResult(
        name: name,
        kind: FileReviewKind.file,
        status: data['issue'] == 'limit'
            ? FileInspectionStatus.limited
            : FileInspectionStatus.unavailable,
      );
    }
    try {
      final size = data['size'] as int;
      if (size < 0 || size > maxBytes) throw const FormatException('File size');
      final review = await compute(inspectStagedFile, (
        name: name,
        reference: reference,
        size: size,
        zip: data['zip'] == true,
        mime: data['mime'] as String?,
      ));
      if (review.kind != FileReviewKind.apk ||
          review.sha256 == null ||
          data['zip'] != true) {
        return review;
      }
      final proof = await channel.invokeMapMethod<String, Object?>(
        'signature',
        {'id': id},
      );
      final signature = switch (proof?['status']) {
        'verified' => ApkVerificationStatus.verified,
        'notVerified' => ApkVerificationStatus.notVerified,
        _ => ApkVerificationStatus.unavailable,
      };
      return review.withSignature(
        ApkCheck(
          signature,
          sdk: proof?['sdk'] as int?,
          schemes: signature == ApkVerificationStatus.verified
              ? List.unmodifiable(
                  (proof?['schemes'] as List? ?? const [])
                      .whereType<String>()
                      .where(const {'v1', 'v2', 'v3', 'v3.1'}.contains),
                )
              : const [],
        ),
      );
    } finally {
      await channel.invokeMethod<void>('release', {'id': id});
    }
  }

  Future<void> close(String id) =>
      channel.invokeMethod<void>('cancel', {'id': id});
}

typedef StagedFileInput = ({
  String reference,
  String name,
  int size,
  bool zip,
  String? mime,
});

Future<AccessibleFileResult> inspectStagedFile(StagedFileInput input) async {
  final name = _label(input.name);
  final extension = name.contains('.')
      ? name.split('.').last.toLowerCase()
      : '';
  final expectedApk =
      extension == 'apk' ||
      input.mime == 'application/vnd.android.package-archive';
  final expectedZip = extension == 'zip' || input.mime == 'application/zip';
  final unsupportedArchive = const {
    'rar',
    '7z',
    'tar',
    'tgz',
    'gz',
  }.contains(extension);
  final hash = await sha256ForReference(
    input.reference,
    maxBytes: AccessibleFileReview.maxBytes,
  );
  if (hash == null) {
    return AccessibleFileResult(
      name: name,
      kind: FileReviewKind.file,
      status: FileInspectionStatus.unavailable,
    );
  }
  ArchiveStaticAnalysisResult? archive;
  if (input.zip && !expectedApk) {
    archive = await const LocalArchiveStaticAnalyzer(
      inventoryOnly: true,
    ).analyze(reference: input.reference, fileName: name, mimeType: input.mime);
  }
  final manifestInZip =
      archive?.entries.any((entry) => entry.path == 'AndroidManifest.xml') ??
      false;
  if (expectedApk || manifestInZip) {
    if (!input.zip) {
      return AccessibleFileResult(
        name: name,
        kind: FileReviewKind.apk,
        status: FileInspectionStatus.partial,
        sizeBytes: input.size,
        sha256: hash,
        observations: const [FileObservation.formatMismatch],
        signature: const ApkCheck(ApkVerificationStatus.unavailable),
      );
    }
    final result = await const LocalApkStaticAnalyzer(
      manifestOnly: true,
    ).analyze(reference: input.reference, fileName: name, mimeType: input.mime);
    final raw = result.manifest;
    final permissions =
        raw.permissions
            .map(_label)
            .where((text) => text.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
    return AccessibleFileResult(
      name: name,
      kind: FileReviewKind.apk,
      status:
          result.status == ApkAnalysisStatus.complete && raw.packageName != null
          ? FileInspectionStatus.inspected
          : FileInspectionStatus.partial,
      sizeBytes: input.size,
      sha256: hash,
      manifest: ApkManifestMetadata(
        packageName: _optionalLabel(raw.packageName),
        applicationLabel: _optionalLabel(raw.applicationLabel),
        versionCode: _optionalLabel(raw.versionCode),
        versionName: _optionalLabel(raw.versionName),
        minSdk: _optionalLabel(raw.minSdk),
        targetSdk: _optionalLabel(raw.targetSdk),
        debuggable: raw.debuggable,
        permissions: List.unmodifiable(permissions.take(120)),
      ),
      permissionCount: raw.packageName == null ? null : permissions.length,
      observations: [
        if (extension.isNotEmpty && extension != 'apk')
          FileObservation.formatMismatch,
        if (result.status != ApkAnalysisStatus.complete)
          FileObservation.incompleteArchive,
        if (raw.debuggable == true) FileObservation.debuggable,
        if (permissions.length > 120) FileObservation.permissionListLimited,
      ],
    );
  }
  if (archive != null) {
    final valid =
        archive.status == ArchiveAnalysisStatus.complete ||
        archive.status == ArchiveAnalysisStatus.partial;
    return AccessibleFileResult(
      name: name,
      kind: FileReviewKind.zip,
      status: archive.status == ArchiveAnalysisStatus.complete
          ? FileInspectionStatus.inspected
          : FileInspectionStatus.partial,
      sizeBytes: input.size,
      sha256: hash,
      archiveCount: valid ? archive.entries.length : null,
      declaredExpandedBytes: valid
          ? archive.entries.fold<int>(
              0,
              (sum, entry) => sum + entry.uncompressedSize,
            )
          : null,
      archiveNames: List.unmodifiable(
        archive.entries.take(20).map((entry) => _label(entry.path)),
      ),
      observations: [
        if (extension.isNotEmpty &&
            !const {
              'zip',
              'jar',
              'docx',
              'xlsx',
              'pptx',
              'odt',
              'ods',
              'odp',
              'epub',
              'aab',
              'apks',
            }.contains(extension))
          FileObservation.formatMismatch,
        if (!valid) FileObservation.incompleteArchive,
        if (archive.entries.any(
          (entry) => entry.isNestedArchive || entry.extension == 'apk',
        ))
          FileObservation.nestedArchive,
        if (archive.entries.any((entry) => entry.isExecutableLike))
          FileObservation.executableEntries,
        if (archive.indicators.any(
          (text) => text.startsWith('ARCHIVE_COMPRESSION_RATIO_INDICATOR'),
        ))
          FileObservation.compressionLimit,
      ],
    );
  }
  return AccessibleFileResult(
    name: name,
    kind: expectedZip ? FileReviewKind.zip : FileReviewKind.file,
    status: expectedZip
        ? FileInspectionStatus.partial
        : FileInspectionStatus.fingerprintOnly,
    sha256: hash,
    sizeBytes: input.size,
    observations: [
      if (expectedZip) FileObservation.formatMismatch,
      if (unsupportedArchive) FileObservation.unsupportedArchive,
    ],
  );
}

String? _optionalLabel(String? text) {
  if (text == null) return null;
  final label = _label(text);
  return label.isEmpty ? null : label;
}

String _label(String text) => String.fromCharCodes(text.runes.take(160))
    .replaceAll(
      RegExp(
        r'[\x00-\x1f\x7f-\x9f\u061c\u200e\u200f\u2028-\u202e\u2066-\u2069]',
      ),
      ' ',
    )
    .trim();
