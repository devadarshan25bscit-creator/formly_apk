import 'package:flutter/foundation.dart';

import '../../data/datasources/directory_form_seed.dart';
import '../../data/datasources/service_category_seed.dart';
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

enum SearchSuggestionType {
  form,
  category,
  keyword,
}

/// Suggestion item shown while the user interacts with smart search.
class SearchSuggestion {
  const SearchSuggestion({
    required this.label,
    required this.type,
    this.subtitle,
    this.categoryId,
  });

  final String label;
  final SearchSuggestionType type;
  final String? subtitle;
  final String? categoryId;
}

/// Manages smart multi-field search, suggestions, category filters, and sorting.
class DirectoryController extends ChangeNotifier {
  DirectoryController({List<DirectoryFormEntity>? forms})
      : _allForms = forms ?? DirectoryFormSeed.forms;

  static const List<String> popularKeywords = [
    'kyc',
    'certificate',
    'scholarship',
    'address',
    'tax',
    'job',
    'insurance',
    'feedback',
  ];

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

  /// Computes a weighted relevance score for [form] against tokenized [query].
  /// Returns `0` when the query does not match.
  int matchScore(DirectoryFormEntity form, String rawQuery) {
    final trimmed = rawQuery.trim().toLowerCase();
    if (trimmed.isEmpty) return 1;

    final tokens = trimmed
        .split(RegExp(r'\s+'))
        .where((token) => token.isNotEmpty)
        .toList();

    final title = form.title.toLowerCase();
    final category = form.categoryLabel.toLowerCase();
    final description = form.description.toLowerCase();
    final tags = form.tags.map((t) => t.toLowerCase()).toList();
    final docs = form.requiredDocuments.map((d) => d.toLowerCase()).toList();

    var totalScore = 0;

    for (final token in tokens) {
      var tokenScore = 0;
      if (title.startsWith(token)) {
        tokenScore += 120;
      } else if (title.contains(token)) {
        tokenScore += 90;
      }
      if (category.contains(token)) tokenScore += 70;
      if (tags.any((t) => t == token)) {
        tokenScore += 65;
      } else if (tags.any((t) => t.contains(token))) {
        tokenScore += 45;
      }
      if (docs.any((d) => d.contains(token))) tokenScore += 35;
      if (description.contains(token)) tokenScore += 20;

      // Every token in a multi-word query must match somewhere.
      if (tokenScore == 0) return 0;
      totalScore += tokenScore;
    }

    if (title.contains(trimmed)) totalScore += 60;
    return totalScore;
  }

  List<DirectoryFormEntity> get visibleForms {
    final query = _searchQuery.trim();

    final scored = <(DirectoryFormEntity, int)>[];
    for (final form in _allForms) {
      if (_selectedCategoryId != null &&
          form.categoryId != _selectedCategoryId) {
        continue;
      }
      final score = matchScore(form, query);
      if (score > 0) {
        scored.add((form, score));
      }
    }

    switch (_sortOption) {
      case DirectorySortOption.popular:
        scored.sort((a, b) {
          if (query.isNotEmpty && b.$2 != a.$2) {
            return b.$2.compareTo(a.$2);
          }
          return b.$1.popularityScore.compareTo(a.$1.popularityScore);
        });
      case DirectorySortOption.nameAsc:
        scored.sort((a, b) => a.$1.title.compareTo(b.$1.title));
      case DirectorySortOption.nameDesc:
        scored.sort((a, b) => b.$1.title.compareTo(a.$1.title));
      case DirectorySortOption.shortestTime:
        scored.sort(
          (a, b) => a.$1.estimatedMinutes.compareTo(b.$1.estimatedMinutes),
        );
      case DirectorySortOption.fewestDocs:
        scored.sort(
          (a, b) => a.$1.requiredDocuments.length
              .compareTo(b.$1.requiredDocuments.length),
        );
    }

    return scored.map((entry) => entry.$1).toList();
  }

  /// Generates live autocomplete suggestions across categories, forms, and keywords.
  List<SearchSuggestion> getSuggestions(String rawQuery, {int limit = 6}) {
    final query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) return const [];

    final suggestions = <SearchSuggestion>[];
    final seen = <String>{};

    // 1. Category matches
    for (final category in ServiceCategorySeed.categories) {
      if (category.title.toLowerCase().contains(query) ||
          category.subtitle.toLowerCase().contains(query)) {
        final key = 'cat:${category.id}';
        if (seen.add(key)) {
          suggestions.add(
            SearchSuggestion(
              label: category.title,
              subtitle: 'Category · ${countForCategory(category.id)} forms',
              type: SearchSuggestionType.category,
              categoryId: category.id,
            ),
          );
        }
      }
    }

    // 2. Form title & keyword matches
    final matchingForms = _allForms
        .map((form) => (form, matchScore(form, query)))
        .where((entry) => entry.$2 > 0)
        .toList()
      ..sort((a, b) => b.$2.compareTo(a.$2));

    for (final entry in matchingForms) {
      final form = entry.$1;
      final key = 'form:${form.title.toLowerCase()}';
      if (seen.add(key)) {
        suggestions.add(
          SearchSuggestion(
            label: form.title,
            subtitle: form.categoryLabel,
            type: SearchSuggestionType.form,
          ),
        );
      }
      if (suggestions.length >= limit) return suggestions;
    }

    // 3. Tag / keyword suggestions
    final allTags = <String>{
      ...popularKeywords,
      for (final form in _allForms) ...form.tags,
    };
    for (final tag in allTags) {
      if (tag.toLowerCase().contains(query)) {
        final key = 'kw:${tag.toLowerCase()}';
        if (seen.add(key)) {
          suggestions.add(
            SearchSuggestion(
              label: tag,
              subtitle: 'Keyword',
              type: SearchSuggestionType.keyword,
            ),
          );
        }
        if (suggestions.length >= limit) break;
      }
    }

    return suggestions.take(limit).toList();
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
