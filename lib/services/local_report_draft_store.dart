import 'dart:async';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../models/local_report_draft.dart';
import 'legacy_report_preferences_native.dart'
    if (dart.library.js_interop) 'legacy_report_preferences_web.dart';

typedef LegacyDraftRecovery = ({List<LocalReportDraft> drafts, bool skipped});

/// Session-only storage. Legacy SharedPreferences data is intentionally untouched.
class LocalReportDraftStore {
  LocalReportDraftStore({required String ownerScope})
    : _key =
          'cyber_uday.session_reports.${sha256.convert(utf8.encode(ownerScope))}',
      _legacyKey =
          'cyber_uday.local_reports.v1.${sha256.convert(utf8.encode(ownerScope))}' {
    if (ownerScope.trim().isEmpty) throw ArgumentError('Owner scope required');
  }
  static const maxStorageBytes = 3 * 1024 * 1024, maxDrafts = 5;
  static final _sessions = <String, List<LocalReportDraft>>{};
  static final _locks = <String, Future<void>>{};
  final String _key;
  final String _legacyKey;
  static void clearSession() => _sessions.clear();
  Future<T> _exclusive<T>(Future<T> Function() action) async {
    final prior = _locks[_key] ?? Future.value();
    final done = Completer<void>();
    _locks[_key] = done.future;
    try {
      await prior;
      return await action();
    } finally {
      done.complete();
      if (identical(_locks[_key], done.future)) _locks.remove(_key);
    }
  }

  Future<List<LocalReportDraft>> list() async {
    final rows = List<LocalReportDraft>.of(_sessions[_key] ?? const []);
    return rows..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  /// Explicit recovery only. Never writes, deletes, or migrates the legacy value.
  Future<LegacyDraftRecovery> readLegacyForRecovery() async {
    try {
      final raw = await readLegacyReportPreference(_legacyKey);
      if (raw == null) {
        return (drafts: const <LocalReportDraft>[], skipped: false);
      }
      if (raw.length > maxStorageBytes ||
          utf8.encode(raw).length > maxStorageBytes) {
        throw const LocalDraftException('legacy');
      }
      final rows = jsonDecode(raw) as List;
      if (rows.length > maxDrafts) throw const LocalDraftException('legacy');
      final drafts = <LocalReportDraft>[];
      final ids = <String>{};
      var skipped = false;
      for (final row in rows) {
        try {
          final draft = LocalReportDraft.fromMap(row as Map<String, dynamic>);
          draft.validate();
          if (!ids.add(draft.id)) throw const LocalDraftException('legacy');
          drafts.add(draft);
        } catch (_) {
          skipped = true;
        }
      }
      drafts.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return (
        drafts: List<LocalReportDraft>.unmodifiable(drafts),
        skipped: skipped,
      );
    } on LocalDraftException {
      rethrow;
    } catch (_) {
      throw const LocalDraftException('legacy');
    }
  }

  Future<void> save(LocalReportDraft draft) => _exclusive(() async {
    draft.validate();
    final drafts = await list();
    drafts.removeWhere((d) => d.id == draft.id);
    drafts.insert(0, draft);
    if (drafts.length > maxDrafts) throw const LocalDraftException('storage');
    final size = utf8
        .encode(jsonEncode(drafts.map((d) => d.toMap()).toList()))
        .length;
    if (size > maxStorageBytes) {
      throw const LocalDraftException('storage');
    }
    _sessions[_key] = drafts;
  });
  Future<void> delete(String id) => _exclusive(() async {
    final drafts = await list();
    drafts.removeWhere((d) => d.id == id);
    _sessions[_key] = drafts;
  });
}
