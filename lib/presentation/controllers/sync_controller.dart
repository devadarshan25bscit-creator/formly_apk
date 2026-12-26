import 'package:flutter/foundation.dart';

import '../../domain/repositories/cloud_sync_repository.dart';
import 'auth_controller.dart';
import 'document_checklist_controller.dart';
import 'guide_progress_controller.dart';
import 'quiz_score_controller.dart';
import 'saved_guides_controller.dart';

/// Coordinates bidirectional synchronization between local Formly controllers
/// and Cloud Firestore when Firebase is configured and a user is signed in.
class SyncController extends ChangeNotifier {
  SyncController({
    required this._cloudRepository,
    required this._authController,
    required this._savedGuidesController,
    required this._checklistController,
    required this._guideProgressController,
    required this._quizScoreController,
  });

  final CloudSyncRepository _cloudRepository;
  final AuthController _authController;
  final SavedGuidesController _savedGuidesController;
  final DocumentChecklistController _checklistController;
  final GuideProgressController _guideProgressController;
  final QuizScoreController _quizScoreController;

  bool _isSyncing = false;
  DateTime? _lastSyncedAt;
  String? _statusMessage;

  bool get isCloudConnected => _cloudRepository.isCloudAvailable;
  bool get isSyncing => _isSyncing;
  DateTime? get lastSyncedAt => _lastSyncedAt;
  String get statusMessage =>
      _statusMessage ??
      (isCloudConnected
          ? 'Cloud Firestore ready to sync.'
          : 'Local offline mode — connect Firebase to sync across devices.');

  /// Pushes local bookmarks, checklists, guide progress, and quiz scores to Firestore.
  Future<bool> syncNow() async {
    final user = _authController.currentUser;
    if (user == null) {
      _statusMessage = 'Sign in to sync your progress to the cloud.';
      notifyListeners();
      return false;
    }

    if (!_cloudRepository.isCloudAvailable) {
      _statusMessage =
          'Saved locally on device. Run `flutterfire configure` to enable Cloud Firestore.';
      notifyListeners();
      return false;
    }

    _isSyncing = true;
    _statusMessage = 'Syncing with Cloud Firestore...';
    notifyListeners();

    try {
      await _cloudRepository.upsertUserProfile(
        uid: user.id,
        fullName: user.fullName,
        email: user.email,
        isGuest: user.isGuest,
      );

      final snapshot = CloudSyncSnapshot(
        savedGuides: _savedGuidesController.exportSavedMap(),
        customCollections: _savedGuidesController.exportCustomCollections(),
        checklists: _checklistController.exportMap(),
        guideProgress: _guideProgressController.exportMap(),
        quizScores: _quizScoreController.exportMap(),
      );

      await _cloudRepository.pushSnapshot(uid: user.id, snapshot: snapshot);
      _lastSyncedAt = DateTime.now();
      _statusMessage = 'All bookmarks & progress synced to Cloud Firestore.';
      return true;
    } catch (error) {
      _statusMessage = 'Sync failed: $error';
      return false;
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }
}
