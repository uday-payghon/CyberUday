import 'package:flutter/foundation.dart';

import '../../models/incoming_share_payload.dart';
import '../../models/threat_analysis.dart';
import '../../services/citizen_reward_wallet.dart';

enum CitizenActivityKind { link, message, file, report, emergency, lesson }

enum SafetyHabit { passwords, twoFactor, updates, lock, recovery, phishing }

enum SafetyLesson { phishing, otp, qr }

typedef CitizenActivity = ({
  CitizenActivityKind kind,
  DateTime time,
  ThreatResultStatus? status,
  ThreatVerdict? verdict,
});

/// Per-citizen, in-memory UI activity. Never stores scan inputs or evidence.
class CitizenSafetySession extends ChangeNotifier {
  CitizenSafetySession({String? ownerUid})
    : rewardWallet = CitizenRewardWallet(ownerUid);

  final CitizenRewardWallet rewardWallet;
  final _active = ValueNotifier(true);
  ValueListenable<bool> get active => _active;
  final _events = <CitizenActivity>[];
  final _counts = <CitizenActivityKind, int>{};
  final _habits = <SafetyHabit>{};
  final _lessons = <SafetyLesson>{};
  final _draftsKept = <String>{};

  List<CitizenActivity> get recent => List.unmodifiable(_events);
  int count(CitizenActivityKind kind) => _counts[kind] ?? 0;
  int get completedHabits => _habits.length;
  int get lessonsCompleted => _lessons.length;
  int get learningPoints => lessonsCompleted * 10;
  bool hasHabit(SafetyHabit habit) => _habits.contains(habit);
  bool hasLesson(SafetyLesson lesson) => _lessons.contains(lesson);

  void setHabit(SafetyHabit habit, bool complete) {
    if (complete ? _habits.add(habit) : _habits.remove(habit)) {
      notifyListeners();
    }
  }

  void recordScan(ThreatAnalysisResult result) {
    final kind = switch (result.inputType ?? result.detectedType) {
      IncomingShareContentType.link => CitizenActivityKind.link,
      IncomingShareContentType.message => CitizenActivityKind.message,
      null => null,
      _ => CitizenActivityKind.file,
    };
    if (kind == null) return;
    _record(
      kind,
      time: result.analyzedAt,
      status: result.status,
      verdict: result.verdict,
      count:
          result.status == ThreatResultStatus.complete ||
          result.status == ThreatResultStatus.partial,
    );
  }

  void keepDraft(String id) {
    if (_draftsKept.add(id)) _record(CitizenActivityKind.report);
  }

  void openEmergency() => _record(CitizenActivityKind.emergency);

  void completeLesson(SafetyLesson lesson) {
    if (_lessons.add(lesson)) _record(CitizenActivityKind.lesson);
  }

  @override
  void dispose() {
    _active.value = false;
    _active.dispose();
    super.dispose();
  }

  void _record(
    CitizenActivityKind kind, {
    DateTime? time,
    ThreatResultStatus? status,
    ThreatVerdict? verdict,
    bool count = true,
  }) {
    if (count) _counts.update(kind, (n) => n + 1, ifAbsent: () => 1);
    _events.insert(0, (
      kind: kind,
      time: time ?? DateTime.now(),
      status: status,
      verdict: verdict,
    ));
    if (_events.length > 12) _events.removeLast();
    notifyListeners();
  }
}
