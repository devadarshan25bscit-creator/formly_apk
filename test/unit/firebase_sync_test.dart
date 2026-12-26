import 'package:flutter_test/flutter_test.dart';
import 'package:formly/core/config/firebase_bootstrap.dart';
import 'package:formly/domain/repositories/cloud_sync_repository.dart';
import 'package:formly/presentation/controllers/auth_controller.dart';
import 'package:formly/presentation/controllers/document_checklist_controller.dart';
import 'package:formly/presentation/controllers/guide_progress_controller.dart';
import 'package:formly/presentation/controllers/quiz_score_controller.dart';
import 'package:formly/presentation/controllers/saved_guides_controller.dart';
import 'package:formly/presentation/controllers/sync_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeCloudSyncRepository implements CloudSyncRepository {
  _FakeCloudSyncRepository({required this.isCloudAvailable});

  @override
  final bool isCloudAvailable;

  String? lastUid;
  CloudSyncSnapshot? lastSnapshot;

  @override
  Future<void> upsertUserProfile({
    required String uid,
    required String fullName,
    required String email,
    required bool isGuest,
  }) async {
    lastUid = uid;
  }

  @override
  Future<void> pushSnapshot({
    required String uid,
    required CloudSyncSnapshot snapshot,
  }) async {
    lastUid = uid;
    lastSnapshot = snapshot;
  }

  @override
  Future<CloudSyncSnapshot?> pullSnapshot(String uid) async => lastSnapshot;
}

void main() {
  group('FirebaseBootstrap & SyncController', () {
    test('falls back safely when Firebase is not configured', () async {
      FirebaseBootstrap.resetForTesting();
      final ready = await FirebaseBootstrap.initialize();
      expect(ready, isFalse);
      expect(FirebaseBootstrap.isInitialized, isFalse);
    });

    test('pushes user profile, bookmarks, checklists, guides, and quiz scores',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final auth = AuthController(prefs: prefs);
      final saved = SavedGuidesController(prefs: prefs);
      final checklists = DocumentChecklistController(prefs: prefs);
      final guides = GuideProgressController(prefs: prefs);
      final quizzes = QuizScoreController(prefs: prefs);
      final fakeCloud = _FakeCloudSyncRepository(isCloudAvailable: true);

      await auth.continueAsGuest(displayName: 'Jordan');
      await saved.saveForm('dir_pan_application', collection: 'Priority');
      await checklists.toggleDocument('dir_aadhaar_update', 0);
      await guides.markStepCompleted('dir_aadhaar_update', 1);
      await quizzes.saveAttempt(
        quizId: 'quiz_identity_kyc',
        score: 4,
        totalQuestions: 5,
      );

      final sync = SyncController(
        cloudRepository: fakeCloud,
        authController: auth,
        savedGuidesController: saved,
        checklistController: checklists,
        guideProgressController: guides,
        quizScoreController: quizzes,
      );

      final ok = await sync.syncNow();
      expect(ok, isTrue);
      expect(fakeCloud.lastUid, auth.currentUser?.id);
      expect(
        fakeCloud.lastSnapshot?.savedGuides['dir_pan_application'],
        'Priority',
      );
      expect(
        fakeCloud.lastSnapshot?.checklists['dir_aadhaar_update'],
        [0],
      );
      expect(
        fakeCloud.lastSnapshot?.guideProgress['dir_aadhaar_update'],
        [1],
      );
      expect(
        fakeCloud.lastSnapshot?.quizScores['quiz_identity_kyc']?['bestScore'],
        4,
      );
      expect(sync.lastSyncedAt, isNotNull);
    });
  });
}
