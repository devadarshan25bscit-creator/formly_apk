import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

/// Supported application languages for Formly.
enum AppLanguage {
  english,
  tamil,
  hindi,
}

extension AppLanguageInfo on AppLanguage {
  String get code => switch (this) {
        AppLanguage.english => 'en',
        AppLanguage.tamil => 'ta',
        AppLanguage.hindi => 'hi',
      };

  String get nativeName => switch (this) {
        AppLanguage.english => 'English',
        AppLanguage.tamil => 'தமிழ்',
        AppLanguage.hindi => 'हिन्दी',
      };

  String get englishName => switch (this) {
        AppLanguage.english => 'English',
        AppLanguage.tamil => 'Tamil',
        AppLanguage.hindi => 'Hindi',
      };

  String get shortLabel => switch (this) {
        AppLanguage.english => 'EN',
        AppLanguage.tamil => 'தமிழ்',
        AppLanguage.hindi => 'हिन्दी',
      };

  Locale get locale => Locale(code);

  static AppLanguage fromCode(String? code) => switch (code) {
        'ta' => AppLanguage.tamil,
        'hi' => AppLanguage.hindi,
        _ => AppLanguage.english,
      };
}

/// Persists and broadcasts the user's preferred app language.
class LanguageController extends ChangeNotifier {
  LanguageController({this._prefs});

  final SharedPreferences? _prefs;
  AppLanguage _language = AppLanguage.english;

  AppLanguage get language => _language;
  Locale get locale => _language.locale;

  Future<SharedPreferences> get _instance async =>
      _prefs ?? await SharedPreferences.getInstance();

  Future<void> load() async {
    final prefs = await _instance;
    final saved = prefs.getString(AppConstants.appLanguageStorageKey);
    _language = AppLanguageInfo.fromCode(saved);
    notifyListeners();
  }

  Future<void> setLanguage(AppLanguage language) async {
    if (_language == language) return;
    _language = language;
    notifyListeners();

    final prefs = await _instance;
    await prefs.setString(AppConstants.appLanguageStorageKey, language.code);
  }
}
