import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cyberuday/models/local_report_draft.dart';
import 'package:cyberuday/models/incoming_share_payload.dart';
import 'package:cyberuday/models/threat_analysis.dart';
import 'package:cyberuday/services/local_report_draft_store.dart';
import 'package:cyberuday/services/manual_file_picker.dart';

const features = ThreatFeatures(
  suspiciousDomain: false,
  phishingIndicator: false,
  suspiciousUrl: false,
  impersonationIndicator: false,
  urgencyIndicator: false,
  credentialTheftIndicator: false,
  suspiciousFileType: false,
  knownThreat: false,
  unknownRisk: true,
);
ThreatAnalysisResult result(ThreatResultStatus status) => ThreatAnalysisResult(
  requestId: 'real-test-request',
  status: status,
  verdict: ThreatVerdict.unknown,
  riskScore: 0,
  confidence: 0,
  detectedThreats: [],
  evidence: ['Observed indicator only'],
  recommendedActions: [],
  analyzedAt: DateTime.utc(2026, 11, 26),
  analyzerResults: ['Reputation NOT_CONFIGURED'],
  durationMs: 1,
  features: features,
  inputType: IncomingShareContentType.link,
);
LocalReportDraft draft(
  String text, {
  ScanReportSnapshot? scan,
  List<LocalReportEvidence> attachments = const [],
}) {
  final blank = LocalReportDraft.blank(scan: scan);
  return LocalReportDraft(
    id: blank.id,
    description: text,
    timeline: '',
    notes: '',
    updatedAt: DateTime.now(),
    scan: scan,
    attachments: attachments,
  );
}

ManualPickedFile file(String name, List<int> data) => ManualPickedFile(
  name: name,
  sizeBytes: data.length,
  bytes: Uint8List.fromList(data),
);
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LocalReportDraftStore.clearSession();
  });
  test(
    'scan snapshot preserves every uncertainty status and actual evidence',
    () {
      for (final s in ThreatResultStatus.values) {
        final d = ScanReportSnapshot.fromResult(
          result(s),
          'https://example.com/',
        );
        expect(d.status, s.name);
        expect(d.verdict, 'unknown');
        expect(d.evidence, ['Observed indicator only']);
        expect(d.limitations.join(), contains('NOT_CONFIGURED'));
        expect(d.reportText, contains('not a guarantee'));
      }
    },
  );
  test('safe passive evidence is bounded and hash verified on reload', () {
    final e = LocalReportEvidence.fromPicked(
      file('note.txt', utf8.encode('Harmless evidence')),
    );
    expect(LocalReportEvidence.fromMap(e.toMap()).hash, e.hash);
    expect(
      () => LocalReportEvidence.fromMap({...e.toMap(), 'sha256': 'bad'}),
      throwsA(isA<LocalDraftException>()),
    );
    expect(
      () => LocalReportEvidence.fromPicked(
        file('photo.png', utf8.encode('not png')),
      ),
      throwsA(isA<LocalDraftException>()),
    );
    expect(
      () => LocalReportEvidence.fromPicked(
        file('page.svg', utf8.encode('<svg onload="x"/>')),
      ),
      throwsA(isA<LocalDraftException>()),
    );
    expect(
      () => LocalReportEvidence.fromPicked(file('bad.txt', [0, 1, 2])),
      throwsA(isA<LocalDraftException>()),
    );
    expect(
      () => LocalReportEvidence.fromPicked(
        file('large.pdf', List.filled(513 * 1024, 1)),
      ),
      throwsA(isA<LocalDraftException>()),
    );
    final pdf = LocalReportEvidence.fromPicked(
      file('passive.pdf', utf8.encode('%PDF-1.4\nstatic test\n%%EOF')),
    );
    expect(pdf.type, 'application/pdf');
  });
  test('PNG pixel budget blocks decompression-sized dimensions', () {
    final png = Uint8List(33)
      ..setRange(0, 8, [137, 80, 78, 71, 13, 10, 26, 10])
      ..setRange(12, 16, ascii.encode('IHDR'));
    ByteData.sublistView(png)
      ..setUint32(16, 10000)
      ..setUint32(20, 10000);
    expect(
      () => LocalReportEvidence.fromPicked(file('large.png', png)),
      throwsA(isA<LocalDraftException>()),
    );
  });
  test(
    'save, reopen, edit and delete persist bytes in only the owner scope',
    () async {
      final a = LocalReportDraftStore(ownerScope: 'citizen-a'),
          b = LocalReportDraftStore(ownerScope: 'citizen-b');
      final e = LocalReportEvidence.fromPicked(
        file('note.txt', utf8.encode('Harmless evidence')),
      );
      final d = draft(
        'Original',
        scan: ScanReportSnapshot.fromResult(
          result(ThreatResultStatus.partial),
          'https://example.com/',
        ),
        attachments: [e],
      );
      await a.save(d);
      expect(await b.list(), isEmpty);
      final saved = (await LocalReportDraftStore(
        ownerScope: 'citizen-a',
      ).list()).single;
      expect(saved.attachments.single.bytes, e.bytes);
      expect(saved.scan!.status, 'partial');
      await a.save(
        LocalReportDraft(
          id: saved.id,
          description: 'Edited',
          timeline: '',
          notes: '',
          updatedAt: DateTime.now(),
          scan: saved.scan,
          attachments: saved.attachments,
        ),
      );
      expect((await a.list()).single.description, 'Edited');
      await a.delete(saved.id);
      expect(await a.list(), isEmpty);
    },
  );
  test('concurrent local saves do not overwrite each other', () async {
    await Future.wait([
      LocalReportDraftStore(ownerScope: 'a').save(draft('First')),
      LocalReportDraftStore(ownerScope: 'a').save(draft('Second')),
    ]);
    expect((await LocalReportDraftStore(ownerScope: 'a').list()).length, 2);
  });
  test(
    'validation and storage limit failures preserve existing saved drafts',
    () async {
      final store = LocalReportDraftStore(ownerScope: 'a');
      for (var i = 0; i < 5; i++) {
        await store.save(draft('Draft $i'));
      }
      await expectLater(
        store.save(draft('Sixth')),
        throwsA(isA<LocalDraftException>()),
      );
      expect((await store.list()).length, 5);
      await expectLater(
        store.save(draft('')),
        throwsA(isA<LocalDraftException>()),
      );
      await expectLater(
        store.save(draft('x' * 10001)),
        throwsA(isA<LocalDraftException>()),
      );
    },
  );
  test(
    'session end clears new drafts and preserves legacy stored bytes',
    () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('cyber_uday.local_reports.legacy', 'legacy-data');
      final store = LocalReportDraftStore(ownerScope: 'a');
      await store.save(draft('Session only'));
      expect((await store.list()).single.description, 'Session only');
      LocalReportDraftStore.clearSession();
      expect(await store.list(), isEmpty);
      expect(prefs.getString('cyber_uday.local_reports.legacy'), 'legacy-data');
    },
  );
  test(
    'legacy recovery is explicit, validated, and leaves original bytes intact',
    () async {
      final owner = 'legacy-citizen';
      final legacy = draft('Recovered older report');
      final key =
          'cyber_uday.local_reports.v1.${sha256.convert(utf8.encode(owner))}';
      final raw = jsonEncode([legacy.toMap()]);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, raw);
      final store = LocalReportDraftStore(ownerScope: owner);
      final recovered = await store.readLegacyForRecovery();
      expect(recovered.drafts.single.description, 'Recovered older report');
      expect(recovered.skipped, isFalse);
      expect(await store.list(), isEmpty);
      expect(prefs.getString(key), raw);
    },
  );
  test(
    'malformed legacy recovery fails without deleting source bytes',
    () async {
      final owner = 'legacy-invalid';
      final key =
          'cyber_uday.local_reports.v1.${sha256.convert(utf8.encode(owner))}';
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, 'not-json');
      final store = LocalReportDraftStore(ownerScope: owner);
      await expectLater(
        store.readLegacyForRecovery(),
        throwsA(isA<LocalDraftException>()),
      );
      expect(prefs.getString(key), 'not-json');
    },
  );
  test('a malformed row does not hide valid legacy drafts', () async {
    final owner = 'legacy-mixed';
    final key =
        'cyber_uday.local_reports.v1.${sha256.convert(utf8.encode(owner))}';
    final raw = jsonEncode([null, draft('Recoverable').toMap()]);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, raw);
    final recovered = await LocalReportDraftStore(
      ownerScope: owner,
    ).readLegacyForRecovery();
    expect(recovered.drafts.single.description, 'Recoverable');
    expect(recovered.skipped, isTrue);
    expect(prefs.getString(key), raw);
  });
  test(
    'Unicode stays intact in local drafts even when PDF fonts cannot export it',
    () async {
      final store = LocalReportDraftStore(ownerScope: 'unicode-citizen');
      await store.save(draft('नमस्ते सुरक्षित स्थानीय मसौदा'));
      expect(
        (await store.list()).single.description,
        'नमस्ते सुरक्षित स्थानीय मसौदा',
      );
    },
  );
  test('aggregate byte quota preserves prior drafts on failure', () async {
    final bytes = Uint8List(LocalReportEvidence.maxBytes)
      ..fillRange(0, LocalReportEvidence.maxBytes, 65);
    bytes.setRange(0, 9, ascii.encode('%PDF-1.4\n'));
    bytes.setRange(bytes.length - 5, bytes.length, ascii.encode('%%EOF'));
    final e = LocalReportEvidence.fromPicked(file('bounded.pdf', bytes));
    final store = LocalReportDraftStore(ownerScope: 'quota');
    await store.save(draft('First', attachments: [e, e]));
    await store.save(draft('Second', attachments: [e, e]));
    await expectLater(
      store.save(draft('Too large', attachments: [e, e])),
      throwsA(isA<LocalDraftException>()),
    );
    expect(
      (await store.list()).map((d) => d.description),
      containsAll(['First', 'Second']),
    );
    expect((await store.list()).length, 2);
  });
  test(
    'PDF export data includes snapshot and metadata, not attachment bodies',
    () {
      final e = LocalReportEvidence.fromPicked(
        file('note.txt', utf8.encode('PRIVATE LOCAL CONTENT')),
      );
      final d = draft(
        'Report',
        scan: ScanReportSnapshot.fromResult(
          result(ThreatResultStatus.timeout),
          'text',
        ),
        attachments: [e],
      );
      expect(d.pdfData['evidence'], contains('timeout'));
      expect(d.pdfData['evidence'], contains(e.hash));
      expect(d.pdfData['evidence'], isNot(contains('PRIVATE LOCAL CONTENT')));
    },
  );
}
