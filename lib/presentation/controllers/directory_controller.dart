import 'package:flutter/foundation.dart';

import '../../data/datasources/directory_form_seed.dart';
import '../../domain/entities/directory_form_entity.dart';

/// Available sort modes for the searchable Form Directory.
enum DirectorySortOption {
  popular,
  nameAsc,
  nameDesc,
  shortestTime,
  fewestDocs,
}

extension DirectorySortLabel on DirectorySortOption {
  String get displayName => switch (this) {
        DirectorySortOption.popular => 'Most Popular',
        DirectorySortOption.nameAsc => 'Name (A–Z)',
        DirectorySortOption.nameDesc => 'Name (Z–A)',
        DirectorySortOption.shortestTime => 'Fastest First',
        DirectorySortOption.fewestDocs => 'Fewest Docs',
      };
}

/// Manages search query, category filter, and sorting for the Form Directory.
class DirectoryController extends ChangeNotifier {
  DirectoryController({List<DirectoryFormEntity>? forms})
      : _allForms = forms ?? DirectoryFormSeed.forms;

  final List<DirectoryFormEntity> _allForms;

  String _searchQuery = '';
  String? _selectedCategoryId;
  DirectorySortOption _sortOption = DirectorySortOption.popular;

  int get totalCount => _allForms.length;
  String get searchQuery => _searchQuery;
  String? get selectedCategoryId => _selectedCategoryId;
  DirectorySortOption get sortOption => _sortOption;

  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _selectedCategoryId != null ||
      _sortOption != DirectorySortOption.popular;

  List<DirectoryFormEntity> get visibleForms {
    final query = _searchQuery.trim().toLowerCase();

    final filtered = _allForms.where((form) {
      if (_selectedCategoryId != null &&
          form.categoryId != _selectedCategoryId) {
        return false;
      }
      if (query.isEmpty) return true;
      return form.title.toLowerCase().contains(query) ||
          form.description.toLowerCase().contains(query) ||
          form.categoryLabel.toLowerCase().contains(query) ||
          form.tags.any((tag) => tag.toLowerCase().contains(query)) ||
          form.requiredDocuments
              .any((doc) => doc.toLowerCase().contains(query));
    }).toList();

    switch (_sortOption) {
      case DirectorySortOption.popular:
        filtered.sort((a, b) => b.popularityScore.compareTo(a.popularityScore));
      case DirectorySortOption.nameAsc:
        filtered.sort((a, b) => a.title.compareTo(b.title));
      case DirectorySortOption.nameDesc:
        filtered.sort((a, b) => b.title.compareTo(a.title));
      case DirectorySortOption.shortestTime:
        filtered.sort((a, b) => a.estimatedMinutes.compareTo(b.estimatedMinutes));
      case DirectorySortOption.fewestDocs:
        filtered.sort(
          (a, b) =>
              a.requiredDocuments.length.compareTo(b.requiredDocuments.length),
        );
    }

    return filtered;
  }

  int countForCategory(String categoryId) =>
      _allForms.where((form) => form.categoryId == categoryId).length;

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setCategory(String? categoryId) {
    if (_selectedCategoryId == categoryId) return;
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void setSortOption(DirectorySortOption option) {
    if (_sortOption == option) return;
    _sortOption = option;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedCategoryId = null;
    _sortOption = DirectorySortOption.popular;
    notifyListeners();
  }
}
