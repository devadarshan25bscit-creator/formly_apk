import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/quiz_entity.dart';

/// Persists best scores, latest scores, and attempt counts for MCQ quizzes.
class QuizScoreController extends ChangeNotifier {
  QuizScoreController({this._prefs});

  final SharedPreferences? _prefs;
  final Map<String, QuizRecord> _records = {};

  Future<SharedPreferences> get _instance async =>
      _prefs ?? await SharedPreferences.getInstance();

  Future<void> load() async {
    final prefs = await _instance;
    final raw = prefs.getString(AppConstants.quizScoresStorageKey);
    if (raw == null || raw.trim().isEmpty) return;

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _records.clear();
      decoded.forEach((quizId, value) {
        if (value is Map<String, dynamic>) {
          _records[quizId] = QuizRecord.fromJson(value);
        } else if (value is Map) {
          _records[quizId] =
              QuizRecord.fromJson(Map<String, dynamic>.from(value));
        }
      });
    } catch (_) {
      _records.clear();
    }
    notifyListeners();
  }

  QuizRecord? recordFor(String quizId) => _records[quizId];

  int get totalAttempts =>
      _records.values.fold(0, (sum, record) => sum + record.attempts);

  int get quizzesPassedCount =>
      _records.values.where((r) => r.bestPercent >= 60).length;

  /// Records a completed attempt and returns `true` when it sets a new best score.
  Future<bool> saveAttempt({
    required String quizId,
    required int score,
    required int totalQuestions,
  }) async {
    final existing = _records[quizId];
    final isNewBest = existing == null || score > existing.bestScore;
    final bestScore =
        existing == null ? score : (score > existing.bestScore ? score : existing.bestScore);

    _records[quizId] = QuizRecord(
      bestScore: bestScore,
      latestScore: score,
      totalQuestions: totalQuestions,
      attempts: (existing?.attempts ?? 0) + 1,
    );
    notifyListeners();
    await _save();
    return isNewBest;
  }

  Future<void> resetAll() async {
    _records.clear();
    notifyListeners();
    final prefs = await _instance;
    await prefs.remove(AppConstants.quizScoresStorageKey);
  }

  Map<String, Map<String, dynamic>> exportMap() => _records.map(
        (key, value) => MapEntry(key, value.toJson()),
      );

  Future<void> _save() async {
    final prefs = await _instance;
    final payload = _records.map(
      (key, value) => MapEntry(key, value.toJson()),
    );
    await prefs.setString(
      AppConstants.quizScoresStorageKey,
      jsonEncode(payload),
    );
  }
}
