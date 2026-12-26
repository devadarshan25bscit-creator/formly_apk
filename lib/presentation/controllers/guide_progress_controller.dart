import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';

/// Persists completed step indices for every interactive application guide.
class GuideProgressController extends ChangeNotifier {
  GuideProgressController({this._prefs});

  final SharedPreferences? _prefs;
  final Map<String, Set<int>> _completedByGuide = {};

  Future<SharedPreferences> get _instance async =>
      _prefs ?? await SharedPreferences.getInstance();

  Future<void> load() async {
    final prefs = await _instance;
    final raw = prefs.getString(AppConstants.guideProgressStorageKey);
    if (raw == null || raw.trim().isEmpty) return;

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _completedByGuide.clear();
      decoded.forEach((guideId, value) {
        if (value is List) {
          _completedByGuide[guideId] =
              value.map((e) => (e as num).toInt()).toSet();
        }
      });
    } catch (_) {
      _completedByGuide.clear();
    }
    notifyListeners();
  }

  Set<int> completedStepsFor(String guideId) =>
      Set.unmodifiable(_completedByGuide[guideId] ?? const <int>{});

  bool isStepCompleted(String guideId, int stepIndex) =>
      _completedByGuide[guideId]?.contains(stepIndex) ?? false;

  int completedCount(String guideId, int totalSteps) {
    final steps = _completedByGuide[guideId];
    if (steps == null) return 0;
    return steps.where((index) => index >= 0 && index < totalSteps).length;
  }

  double progressFor(String guideId, int totalSteps) {
    if (totalSteps <= 0) return 0;
    return (completedCount(guideId, totalSteps) / totalSteps).clamp(0.0, 1.0);
  }

  bool isGuideCompleted(String guideId, int totalSteps) =>
      totalSteps > 0 && completedCount(guideId, totalSteps) >= totalSteps;

  Future<void> toggleStep(String guideId, int stepIndex) async {
    final set = _completedByGuide.putIfAbsent(guideId, () => <int>{});
    if (set.contains(stepIndex)) {
      set.remove(stepIndex);
    } else {
      set.add(stepIndex);
    }
    notifyListeners();
    await _save();
  }

  Future<void> markStepCompleted(String guideId, int stepIndex) async {
    final set = _completedByGuide.putIfAbsent(guideId, () => <int>{});
    if (set.add(stepIndex)) {
      notifyListeners();
      await _save();
    }
  }

  Future<void> resetGuide(String guideId) async {
    if (_completedByGuide.remove(guideId) != null) {
      notifyListeners();
      await _save();
    }
  }

  Map<String, List<int>> exportMap() => _completedByGuide.map(
        (key, value) => MapEntry(key, value.toList()..sort()),
      );

  Future<void> _save() async {
    final prefs = await _instance;
    final payload = _completedByGuide.map(
      (key, value) => MapEntry(key, (value.toList()..sort())),
    );
    await prefs.setString(
      AppConstants.guideProgressStorageKey,
      jsonEncode(payload),
    );
  }
}
