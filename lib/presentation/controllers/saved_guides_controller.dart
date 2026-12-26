import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';

/// Persists bookmarked directory forms and their custom collection folders.
class SavedGuidesController extends ChangeNotifier {
  SavedGuidesController({this._prefs});

  static const List<String> defaultCollections = [
    'To Apply',
    'Priority',
    'In Progress',
    'Completed',
  ];

  final SharedPreferences? _prefs;
  final Map<String, String> _savedFormToCollection = {};
  final List<String> _customCollections = [];

  Future<SharedPreferences> get _instance async =>
      _prefs ?? await SharedPreferences.getInstance();

  List<String> get allCollections => List.unmodifiable([
        ...defaultCollections,
        ..._customCollections,
      ]);

  List<String> get savedFormIds =>
      List.unmodifiable(_savedFormToCollection.keys.toList());

  int get savedCount => _savedFormToCollection.length;

  bool isSaved(String formId) => _savedFormToCollection.containsKey(formId);

  String collectionFor(String formId) =>
      _savedFormToCollection[formId] ?? defaultCollections.first;

  int countInCollection(String collection) => _savedFormToCollection.values
      .where((value) => value == collection)
      .length;

  Future<void> load() async {
    final prefs = await _instance;
    final raw = prefs.getString(AppConstants.savedGuidesStorageKey);
    if (raw == null || raw.trim().isEmpty) return;

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _savedFormToCollection.clear();
      _customCollections.clear();

      final savedMap = decoded['saved'] as Map<String, dynamic>? ?? const {};
      savedMap.forEach((formId, folder) {
        _savedFormToCollection[formId] = folder.toString();
      });

      final customList = decoded['collections'] as List<dynamic>? ?? const [];
      for (final item in customList) {
        final name = item.toString().trim();
        if (name.isNotEmpty &&
            !defaultCollections.contains(name) &&
            !_customCollections.contains(name)) {
          _customCollections.add(name);
        }
      }
    } catch (_) {
      _savedFormToCollection.clear();
      _customCollections.clear();
    }
    notifyListeners();
  }

  /// Toggles bookmark state for [formId] and returns `true` when now saved.
  Future<bool> toggleSave(String formId, {String? collection}) async {
    if (_savedFormToCollection.containsKey(formId)) {
      _savedFormToCollection.remove(formId);
      notifyListeners();
      await _save();
      return false;
    }

    _savedFormToCollection[formId] = collection ?? defaultCollections.first;
    notifyListeners();
    await _save();
    return true;
  }

  Future<void> saveForm(String formId, {String? collection}) async {
    _savedFormToCollection[formId] = collection ?? defaultCollections.first;
    notifyListeners();
    await _save();
  }

  Future<void> remove(String formId) async {
    if (_savedFormToCollection.remove(formId) != null) {
      notifyListeners();
      await _save();
    }
  }

  Future<void> moveToCollection(String formId, String collection) async {
    final target = collection.trim();
    if (target.isEmpty) return;
    if (!defaultCollections.contains(target) &&
        !_customCollections.contains(target)) {
      _customCollections.add(target);
    }
    _savedFormToCollection[formId] = target;
    notifyListeners();
    await _save();
  }

  /// Creates a new custom collection folder. Returns `false` if blank or duplicate.
  Future<bool> createCollection(String name) async {
    final cleaned = name.trim();
    if (cleaned.isEmpty) return false;
    final lower = cleaned.toLowerCase();
    final exists = allCollections.any((c) => c.toLowerCase() == lower);
    if (exists) return false;

    _customCollections.add(cleaned);
    notifyListeners();
    await _save();
    return true;
  }

  Future<void> clearAll() async {
    if (_savedFormToCollection.isEmpty) return;
    _savedFormToCollection.clear();
    notifyListeners();
    await _save();
  }

  Map<String, String> exportSavedMap() =>
      Map<String, String>.from(_savedFormToCollection);

  List<String> exportCustomCollections() =>
      List<String>.from(_customCollections);

  Future<void> _save() async {
    final prefs = await _instance;
    final payload = {
      'saved': _savedFormToCollection,
      'collections': _customCollections,
    };
    await prefs.setString(
      AppConstants.savedGuidesStorageKey,
      jsonEncode(payload),
    );
  }
}
