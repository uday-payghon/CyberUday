import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'citizen_firebase_boundary.dart';

class FirebaseService {
  FirebaseService._();
  static final FirebaseService instance = FirebaseService._();

  FirebaseFirestore get _db => FirebaseFirestore.instance;
  FirebaseAuth get _auth => FirebaseAuth.instance;

  // Legacy Admin is decommissioned in every build. Do not authorize it from a
  // client session/flag; future privileged operations belong to the trusted API.
  Stream<T> _legacyAdminDenied<T>() =>
      Stream<T>.error(const LegacyAdminAccessDisabled());

  // --- Reports ---
  Future<String> submitReport(Map<String, dynamic> reportData) async {
    CitizenFirebaseBoundary.requireLegacyDataAccess();
    final user = _auth.currentUser;
    DocumentReference ref = await _db.collection('reports').add({
      ...reportData,
      'userId': user?.uid,
      'userEmail': user?.email,
      'status': 'Pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Stream<int> getReportsCount() => _legacyAdminDenied();

  Stream<List<int>> getMonthlyReportStats() => _legacyAdminDenied();

  // --- Threat Scanner ---
  Future<void> submitThreat(Map<String, dynamic> threatData) async {
    CitizenFirebaseBoundary.requireLegacyDataAccess();
    final user = _auth.currentUser;
    await _db.collection('threats').add({
      ...threatData,
      'userId': user?.uid,
      'userEmail': user?.email,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<int> getThreatsCount() => _legacyAdminDenied();

  // --- Emergency Actions ---
  Future<void> logEmergencyAction(
    String actionType,
    Map<String, dynamic> details,
  ) async {
    CitizenFirebaseBoundary.requireLegacyDataAccess();
    final user = _auth.currentUser;
    await _db.collection('emergency_actions').add({
      'userId': user?.uid,
      'userEmail': user?.email,
      'action': actionType,
      'details': details,
      'status': 'Critical',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> connectBankPermission(Map<String, dynamic> details) async {
    CitizenFirebaseBoundary.requireLegacyDataAccess();
    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'unauthenticated',
        message: 'Please sign in before connecting bank permission.',
      );
    }

    await _db.collection('bank_connections').doc(user.uid).set({
      'userId': user.uid,
      'userEmail': user.email,
      'status': 'Permission Connected',
      'details': details,
      'connectedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> getUserBankPermission() {
    try {
      CitizenFirebaseBoundary.requireLegacyDataAccess();
    } on CitizenFirebaseUnavailable catch (error) {
      return Stream.error(error);
    }
    final user = _auth.currentUser;
    if (user == null) {
      return Stream.error(
        FirebaseException(
          plugin: 'cloud_firestore',
          code: 'unauthenticated',
          message: 'Please sign in before viewing bank permission.',
        ),
      );
    }
    return _db.collection('bank_connections').doc(user.uid).snapshots();
  }

  Stream<int> getEmergencyActionsCount() => _legacyAdminDenied();

  // --- Cyber News ---
  Future<void> submitNews(Map<String, dynamic> newsData) async {
    CitizenFirebaseBoundary.requireLegacyDataAccess();
    final user = _auth.currentUser;
    await _db.collection('cyber_news').add({
      ...newsData,
      'userId': user?.uid,
      'author': user?.email ?? 'Anonymous',
      'status': 'Pending',
      'publishedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Map<String, dynamic>>> getCyberNews() {
    try {
      CitizenFirebaseBoundary.requireLegacyDataAccess();
    } on CitizenFirebaseUnavailable catch (error) {
      return Stream.error(error);
    }
    // Simplified query to avoid index requirements and show all items with status 'Published'
    return _db
        .collection('cyber_news')
        .where('status', isEqualTo: 'Published')
        .snapshots()
        .map((snapshot) {
          final docs = snapshot.docs
              .map((doc) => {'id': doc.id, ...doc.data()})
              .toList();
          // Client-side sorting as a fallback
          docs.sort((a, b) {
            final aTime = a['publishedAt'] as Timestamp?;
            final bTime = b['publishedAt'] as Timestamp?;
            if (aTime == null || bTime == null) return 0;
            return bTime.compareTo(aTime);
          });
          return docs;
        });
  }

  // --- Admin Methods ---
  Stream<List<Map<String, dynamic>>> getAllReports() => _legacyAdminDenied();

  Stream<List<Map<String, dynamic>>> getAllThreats() => _legacyAdminDenied();

  Stream<List<Map<String, dynamic>>> getAllEmergencyActions() =>
      _legacyAdminDenied();

  Stream<List<Map<String, dynamic>>> getAllNewsForAdmin() =>
      _legacyAdminDenied();

  Future<void> publishNews(String newsId) =>
      Future<void>.error(const LegacyAdminAccessDisabled());

  Future<void> deleteNews(String newsId) =>
      Future<void>.error(const LegacyAdminAccessDisabled());

  Stream<int> getConnectedBanksCount() => _legacyAdminDenied();

  Stream<int> getUserConnectedBanksCount() {
    try {
      CitizenFirebaseBoundary.requireLegacyDataAccess();
    } on CitizenFirebaseUnavailable catch (error) {
      return Stream.error(error);
    }
    final user = _auth.currentUser;
    if (user == null) {
      return Stream<int>.value(0);
    }

    return _db
        .collection('bank_connections')
        .where('userId', isEqualTo: user.uid)
        .snapshots()
        .map((snapshot) => snapshot.size);
  }

  Stream<DocumentSnapshot> getUserData() {
    try {
      CitizenFirebaseBoundary.requireLegacyDataAccess();
    } on CitizenFirebaseUnavailable catch (error) {
      return Stream.error(error);
    }
    return _db.collection('users').doc(_auth.currentUser?.uid).snapshots();
  }
}

class LegacyAdminAccessDisabled implements Exception {
  const LegacyAdminAccessDisabled();

  @override
  String toString() => 'Legacy Admin operations are unavailable.';
}
