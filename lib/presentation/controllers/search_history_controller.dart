import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';

/// Offline-first controller persisting recent smart search queries locally.
class SearchHistoryController extends ChangeNotifier {
  SearchHistoryController({this._prefs});

  static const int maxEntries = 8;

  final SharedPreferences? _prefs;
  List<String> _recentQueries = [];

  List<String> get recentQueries => List.unmodifiable(_recentQueries);

  Future<SharedPreferences> get _instance async =>
      _prefs ?? await SharedPreferences.getInstance();

  Future<void> load() async {
    final prefs = await _instance;
    _recentQueries =
        prefs.getStringList(AppConstants.recentSearchesStorageKey) ?? [];
    notifyListeners();
  }

  Future<void> addQuery(String query) async {
    final cleaned = query.trim();
    if (cleaned.length < 2) return;

    final lower = cleaned.toLowerCase();
    _recentQueries = [
      cleaned,
      ..._recentQueries.where((item) => item.toLowerCase() != lower),
    ].take(maxEntries).toList();
    notifyListeners();

    final prefs = await _instance;
    await prefs.setStringList(
      AppConstants.recentSearchesStorageKey,
      _recentQueries,
    );
  }

  Future<void> removeQuery(String query) async {
    _recentQueries = _recentQueries.where((item) => item != query).toList();
    notifyListeners();

    final prefs = await _instance;
    await prefs.setStringList(
      AppConstants.recentSearchesStorageKey,
      _recentQueries,
    );
  }

  Future<void> clearAll() async {
    if (_recentQueries.isEmpty) return;
    _recentQueries = [];
    notifyListeners();

    final prefs = await _instance;
    await prefs.remove(AppConstants.recentSearchesStorageKey);
  }
}
