import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/failures.dart';
import '../models/form_submission_model.dart';

/// Offline-first local data source backed by [SharedPreferences].
abstract interface class SubmissionLocalDataSource {
  Future<List<FormSubmissionModel>> loadSubmissions();
  Future<void> saveAllSubmissions(List<FormSubmissionModel> submissions);
  Future<void> clearAll();
}

class SharedPrefsSubmissionLocalDataSource
    implements SubmissionLocalDataSource {
  SharedPrefsSubmissionLocalDataSource({this._prefs});

  final SharedPreferences? _prefs;

  Future<SharedPreferences> get _instance async =>
      _prefs ?? await SharedPreferences.getInstance();

  @override
  Future<List<FormSubmissionModel>> loadSubmissions() async {
    try {
      final prefs = await _instance;
      final raw = prefs.getString(AppConstants.submissionsStorageKey);
      if (raw == null || raw.trim().isEmpty) return [];

      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map(
            (item) => FormSubmissionModel.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList();
    } catch (error) {
      throw StorageFailure('Failed to read saved submissions: $error');
    }
  }

  @override
  Future<void> saveAllSubmissions(List<FormSubmissionModel> submissions) async {
    try {
      final prefs = await _instance;
      final encoded = jsonEncode(
        submissions.map((item) => item.toJson()).toList(),
      );
      await prefs.setString(AppConstants.submissionsStorageKey, encoded);
    } catch (error) {
      throw StorageFailure('Failed to save submissions locally: $error');
    }
  }

  @override
  Future<void> clearAll() async {
    try {
      final prefs = await _instance;
      await prefs.remove(AppConstants.submissionsStorageKey);
    } catch (error) {
      throw StorageFailure('Failed to clear local submissions: $error');
    }
  }
}
