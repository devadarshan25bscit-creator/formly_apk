/// Snapshot of a user's synchronized Formly progress and bookmarks.
class CloudSyncSnapshot {
  const CloudSyncSnapshot({
    this.savedGuides = const {},
    this.customCollections = const [],
    this.checklists = const {},
    this.guideProgress = const {},
    this.quizScores = const {},
    this.updatedAt,
  });

  final Map<String, String> savedGuides;
  final List<String> customCollections;
  final Map<String, List<int>> checklists;
  final Map<String, List<int>> guideProgress;
  final Map<String, Map<String, dynamic>> quizScores;
  final DateTime? updatedAt;
}

/// Domain contract for synchronizing Formly user data with Cloud Firestore.
abstract interface class CloudSyncRepository {
  bool get isCloudAvailable;

  Future<void> upsertUserProfile({
    required String uid,
    required String fullName,
    required String email,
    required bool isGuest,
  });

  Future<void> pushSnapshot({
    required String uid,
    required CloudSyncSnapshot snapshot,
  });

  Future<CloudSyncSnapshot?> pullSnapshot(String uid);
}
