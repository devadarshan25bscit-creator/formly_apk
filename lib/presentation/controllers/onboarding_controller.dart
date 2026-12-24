import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';

/// Persists whether the user has completed the initial onboarding flow.
class OnboardingController extends ChangeNotifier {
  OnboardingController({this._prefs});

  final SharedPreferences? _prefs;
  bool _hasCompleted = false;

  bool get hasCompleted => _hasCompleted;

  Future<void> load() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    _hasCompleted =
        prefs.getBool(AppConstants.onboardingCompletedStorageKey) ?? false;
    notifyListeners();
  }

  Future<void> complete() async {
    if (!_hasCompleted) {
      _hasCompleted = true;
      notifyListeners();
    }
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.onboardingCompletedStorageKey, true);
  }

  Future<void> reset() async {
    _hasCompleted = false;
    notifyListeners();
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.onboardingCompletedStorageKey, false);
  }
}
