import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';

/// Persists checked required-document indices per form using [SharedPreferences].
class DocumentChecklistController extends ChangeNotifier {
  DocumentChecklistController({this._prefs});

  final SharedPreferences? _prefs;
  final Map<String, Set<int>> _checkedByForm = {};

  Future<SharedPreferences> get _instance async =>
      _prefs ?? await SharedPreferences.getInstance();

  Future<void> load() async {
    final prefs = await _instance;
    final raw = prefs.getString(AppConstants.documentChecklistStorageKey);
    if (raw == null || raw.trim().isEmpty) return;

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _checkedByForm.clear();
      decoded.forEach((formId, value) {
        if (value is List) {
          _checkedByForm[formId] =
              value.map((e) => (e as num).toInt()).toSet();
        }
      });
    } catch (_) {
      _checkedByForm.clear();
    }
    notifyListeners();
  }

  bool isChecked(String formId, int docIndex) =>
      _checkedByForm[formId]?.contains(docIndex) ?? false;

  int checkedCount(String formId, int totalDocs) {
    final set = _checkedByForm[formId];
    if (set == null) return 0;
    return set.where((index) => index >= 0 && index < totalDocs).length;
  }

  double progressFor(String formId, int totalDocs) {
    if (totalDocs <= 0) return 0;
    return (checkedCount(formId, totalDocs) / totalDocs).clamp(0.0, 1.0);
  }

  bool isAllReady(String formId, int totalDocs) =>
      totalDocs > 0 && checkedCount(formId, totalDocs) >= totalDocs;

  int get totalCheckedCount =>
      _checkedByForm.values.fold(0, (sum, set) => sum + set.length);

  Future<void> toggleDocument(String formId, int docIndex) async {
    final set = _checkedByForm.putIfAbsent(formId, () => <int>{});
    if (set.contains(docIndex)) {
      set.remove(docIndex);
    } else {
      set.add(docIndex);
    }
    notifyListeners();
    await _save();
  }

  Future<void> markAll(String formId, int totalDocs) async {
    _checkedByForm[formId] = {for (var i = 0; i < totalDocs; i++) i};
    notifyListeners();
    await _save();
  }

  Future<void> resetChecklist(String formId) async {
    if (_checkedByForm.remove(formId) != null) {
      notifyListeners();
      await _save();
    }
  }

  Map<String, List<int>> exportMap() => _checkedByForm.map(
        (key, value) => MapEntry(key, value.toList()..sort()),
      );

  Future<void> _save() async {
    final prefs = await _instance;
    final payload = _checkedByForm.map(
      (key, value) => MapEntry(key, value.toList()..sort()),
    );
    await prefs.setString(
      AppConstants.documentChecklistStorageKey,
      jsonEncode(payload),
    );
  }
}
