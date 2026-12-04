import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import '../services/manual_file_picker_base.dart';
import 'threat_analysis.dart';

class LocalDraftException implements Exception {
  const LocalDraftException(this.code);
  final String code;
}

class ScanReportSnapshot {
  const ScanReportSnapshot({
    required this.requestId,
    required this.type,
    required this.summary,
    required this.verdict,
    required this.status,
    required this.analyzedAt,
    required this.evidence,
    required this.limitations,
  });
  factory ScanReportSnapshot.fromResult(
    ThreatAnalysisResult r,
    String submitted,
  ) {
    final facts = <String>[
      if (r.sha256 != null) 'Submitted file SHA-256: ${r.sha256}',
      ...r.evidence,
      for (final e in r.structuredEvidence.entries)
        ...e.value.map((v) => '${e.key}: $v'),
    ];
    return ScanReportSnapshot(
      requestId: r.requestId,
      type: r.inputType?.name ?? r.detectedType?.name ?? 'unknown',
      summary: submitted.substring(0, min(submitted.length, 2000)),
      verdict: r.verdict.name,
      status: r.status.name,
      analyzedAt: r.analyzedAt.toUtc(),
      evidence: List.unmodifiable(
        facts.take(20).map((v) => v.substring(0, min(v.length, 1000))),
      ),
      limitations: List.unmodifiable([
        'Static first-pass checks only. This is not a guarantee of safety.',
        'Analysis status: ${r.status.name}. Unavailable or incomplete checks remain inconclusive.',
        if (submitted.length > 2000 || facts.length > 20)
          'Long input or evidence was summarized; this is not a complete forensic record.',
        ...r.analyzerResults
            .take(10)
            .map((v) => v.substring(0, min(v.length, 1000))),
      ]),
    );
  }
  final String requestId, type, summary, verdict, status;
  final DateTime analyzedAt;
  final List<String> evidence, limitations;
  Map<String, Object> toMap() => {
    'requestId': requestId,
    'type': type,
    'summary': summary,
    'verdict': verdict,
    'status': status,
    'analyzedAt': analyzedAt.toIso8601String(),
    'evidence': evidence,
    'limitations': limitations,
  };
  factory ScanReportSnapshot.fromMap(Map<String, dynamic> m) =>
      ScanReportSnapshot(
        requestId: m['requestId'] as String,
        type: m['type'] as String,
        summary: m['summary'] as String,
        verdict: m['verdict'] as String,
        status: m['status'] as String,
        analyzedAt: DateTime.parse(m['analyzedAt'] as String),
        evidence: List<String>.from(m['evidence'] as List),
        limitations: List<String>.from(m['limitations'] as List),
      );
  String get reportText =>
      'Scan type: $type\nSubmitted summary: $summary\nRisk classification: $verdict\nAnalysis status: $status\nScan time (UTC): ${analyzedAt.toIso8601String()}\nRequest: $requestId\nEvidence:\n${evidence.isEmpty ? 'No supporting indicators reported.' : evidence.join('\n')}\nLimitations:\n${limitations.join('\n')}';
}

/// Only bounded passive formats. Extension/MIME alone never establish the type.
class LocalReportEvidence {
  LocalReportEvidence._(this.name, this.type, Uint8List data)
    : bytes = Uint8List.fromList(data).asUnmodifiableView(),
      hash = sha256.convert(data).toString();
  static const maxBytes = 512 * 1024;
  final String name, type, hash;
  final Uint8List bytes;
  factory LocalReportEvidence.fromPicked(ManualPickedFile f) {
    final b = f.bytes;
    if (b == null ||
        b.isEmpty ||
        b.length > maxBytes ||
        f.sizeBytes != b.length) {
      throw const LocalDraftException('attachment');
    }
    final name = f.name
        .split(RegExp(r'[/\\]'))
        .last
        .replaceAll(RegExp(r'[\x00-\x1f\x7f]'), '');
    if (name.isEmpty || name.length > 100) {
      throw const LocalDraftException('attachment');
    }
    final ext = name.toLowerCase().split('.').last;
    bool starts(List<int> s) =>
        b.length >= s.length &&
        List.generate(s.length, (i) => b[i] == s[i]).every((v) => v);
    String type;
    if (starts([137, 80, 78, 71, 13, 10, 26, 10])) {
      if (ext != 'png' ||
          b.length < 33 ||
          ascii.decode(b.sublist(12, 16)) != 'IHDR') {
        throw const LocalDraftException('attachment');
      }
      final d = ByteData.sublistView(b);
      final w = d.getUint32(16), h = d.getUint32(20);
      if (w < 1 || h < 1 || w > 4096 || h > 4096 || w * h > 8000000) {
        throw const LocalDraftException('attachment');
      }
      type = 'image/png';
    } else if (starts([37, 80, 68, 70, 45])) {
      if (ext != 'pdf' ||
          !latin1
              .decode(b.sublist(max(0, b.length - 1024)))
              .contains('%%EOF')) {
        throw const LocalDraftException('attachment');
      }
      type =
          'application/pdf'; // Metadata only; no scripts, attachments or PDF renderer.
    } else {
      if (ext != 'txt' || b.length > 64 * 1024) {
        throw const LocalDraftException('attachment');
      }
      String text;
      try {
        text = utf8.decode(b);
      } catch (_) {
        throw const LocalDraftException('attachment');
      }
      if (RegExp(r'[\x00-\x08\x0b\x0c\x0e-\x1f]').hasMatch(text) ||
          RegExp(r'^\s*(<|%PDF|MZ)').hasMatch(text)) {
        throw const LocalDraftException('attachment');
      }
      type = 'text/plain';
    }
    return LocalReportEvidence._(name, type, b);
  }
  Map<String, Object> toMap() => {
    'name': name,
    'type': type,
    'data': base64Encode(bytes),
    'sha256': hash,
  };
  factory LocalReportEvidence.fromMap(Map<String, dynamic> m) {
    final b = base64Decode(m['data'] as String);
    final e = LocalReportEvidence.fromPicked(
      ManualPickedFile(
        name: m['name'] as String,
        sizeBytes: b.length,
        bytes: b,
      ),
    );
    if (e.type != m['type'] || e.hash != m['sha256']) {
      throw const LocalDraftException('storage');
    }
    return e;
  }
  String get reportText =>
      '$name | $type | ${bytes.length} bytes | SHA-256 $hash (local attachment; not submitted)';
}

class LocalReportDraft {
  LocalReportDraft({
    required this.id,
    required this.description,
    required this.timeline,
    required this.notes,
    required this.updatedAt,
    this.scan,
    this.attachments = const [],
  });
  factory LocalReportDraft.blank({ScanReportSnapshot? scan}) =>
      LocalReportDraft(
        id: base64UrlEncode(
          List.generate(16, (_) => Random.secure().nextInt(256)),
        ).replaceAll('=', ''),
        description: '',
        timeline: '',
        notes: '',
        updatedAt: DateTime.now().toUtc(),
        scan: scan,
      );
  final String id, description, timeline, notes;
  final DateTime updatedAt;
  final ScanReportSnapshot? scan;
  final List<LocalReportEvidence> attachments;
  Map<String, Object?> toMap() => {
    'id': id,
    'description': description,
    'timeline': timeline,
    'notes': notes,
    'updatedAt': updatedAt.toIso8601String(),
    'scan': scan?.toMap(),
    'attachments': attachments.map((a) => a.toMap()).toList(),
  };
  factory LocalReportDraft.fromMap(Map<String, dynamic> m) => LocalReportDraft(
    id: m['id'] as String,
    description: m['description'] as String,
    timeline: m['timeline'] as String,
    notes: m['notes'] as String,
    updatedAt: DateTime.parse(m['updatedAt'] as String),
    scan: m['scan'] == null
        ? null
        : ScanReportSnapshot.fromMap(
            Map<String, dynamic>.from(m['scan'] as Map),
          ),
    attachments: (m['attachments'] as List)
        .map(
          (a) =>
              LocalReportEvidence.fromMap(Map<String, dynamic>.from(a as Map)),
        )
        .toList(),
  );
  void validate() {
    if (!RegExp(r'^[A-Za-z0-9_-]{10,64}$').hasMatch(id) ||
        description.trim().isEmpty ||
        [description, timeline, notes].any((s) => s.length > 10000) ||
        attachments.length > 2 ||
        (scan != null && jsonEncode(scan!.toMap()).length > 40000)) {
      throw const LocalDraftException('validation');
    }
  }

  Map<String, dynamic> get pdfData => {
    'id': id,
    'type': 'Local incident draft',
    'description': description,
    'timeline': timeline,
    'evidence': [
      notes,
      if (scan != null) scan!.reportText,
      ...attachments.map((a) => a.reportText),
    ].join('\n\n'),
  };
}
