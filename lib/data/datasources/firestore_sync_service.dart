import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/config/firebase_bootstrap.dart';
import '../../domain/repositories/cloud_sync_repository.dart';

/// Real Cloud Firestore implementation of [CloudSyncRepository].
/// Falls back cleanly to no-op when [FirebaseBootstrap.isInitialized] is false.
class FirestoreSyncService implements CloudSyncRepository {
  FirestoreSyncService({this._firestore});

  final FirebaseFirestore? _firestore;

  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  @override
  bool get isCloudAvailable => FirebaseBootstrap.isInitialized;

  @override
  Future<void> upsertUserProfile({
    required String uid,
    required String fullName,
    required String email,
    required bool isGuest,
  }) async {
    if (!isCloudAvailable) return;
    await _db.collection('users').doc(uid).set(
      {
        'fullName': fullName,
        'email': email,
        'isGuest': isGuest,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  @override
  Future<void> pushSnapshot({
    required String uid,
    required CloudSyncSnapshot snapshot,
  }) async {
    if (!isCloudAvailable) return;
    await _db
        .collection('users')
        .doc(uid)
        .collection('sync')
        .doc('progress')
        .set(
      {
        'savedGuides': snapshot.savedGuides,
        'customCollections': snapshot.customCollections,
        'checklists': snapshot.checklists,
        'guideProgress': snapshot.guideProgress,
        'quizScores': snapshot.quizScores,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  @override
  Future<CloudSyncSnapshot?> pullSnapshot(String uid) async {
    if (!isCloudAvailable) return null;
    final doc = await _db
        .collection('users')
        .doc(uid)
        .collection('sync')
        .doc('progress')
        .get();
    final data = doc.data();
    if (!doc.exists || data == null) return null;

    Map<String, List<int>> decodeIntMap(dynamic raw) {
      if (raw is! Map) return const {};
      final result = <String, List<int>>{};
      raw.forEach((key, value) {
        if (value is List) {
          result[key.toString()] =
              value.map((item) => (item as num).toInt()).toList();
        }
      });
      return result;
    }

    final savedRaw = data['savedGuides'] as Map<String, dynamic>? ?? const {};
    final savedGuides = savedRaw.map(
      (key, value) => MapEntry(key, value.toString()),
    );

    final collections = (data['customCollections'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList();

    final quizRaw = data['quizScores'] as Map<String, dynamic>? ?? const {};
    final quizScores = quizRaw.map(
      (key, value) => MapEntry(key, Map<String, dynamic>.from(value as Map)),
    );

    final ts = data['updatedAt'];
    final updatedAt = ts is Timestamp ? ts.toDate() : null;

    return CloudSyncSnapshot(
      savedGuides: savedGuides,
      customCollections: collections,
      checklists: decodeIntMap(data['checklists']),
      guideProgress: decodeIntMap(data['guideProgress']),
      quizScores: quizScores,
      updatedAt: updatedAt,
    );
  }
}
