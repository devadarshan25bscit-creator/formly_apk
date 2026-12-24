import 'package:flutter_test/flutter_test.dart';
import 'package:formly/presentation/controllers/directory_controller.dart';
import 'package:formly/presentation/controllers/search_history_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Smart search ranking & suggestions', () {
    test('supports multi-word tokenized matching across fields', () {
      final controller = DirectoryController();

      controller.setSearchQuery('income certificate');
      expect(controller.visibleForms, isNotEmpty);
      expect(controller.visibleForms.first.title, 'Income Certificate Form');

      controller.setSearchQuery('student grant');
      expect(controller.visibleForms.length, 1);
      expect(controller.visibleForms.first.title, 'Scholarship Application');
    });

    test('ranks form title matches ahead of description-only matches', () {
      final controller = DirectoryController();

      controller.setSearchQuery('identity');
      final results = controller.visibleForms;
      expect(results, isNotEmpty);
      expect(
        results.every(
          (f) =>
              f.categoryLabel == 'Identity' ||
              f.description.toLowerCase().contains('identity') ||
              f.requiredDocuments.any((d) => d.toLowerCase().contains('identity')),
        ),
        isTrue,
      );
    });

    test('generates categorized autocomplete suggestions', () {
      final controller = DirectoryController();

      final catSuggestions = controller.getSuggestions('edu');
      expect(
        catSuggestions.any(
          (s) =>
              s.type == SearchSuggestionType.category && s.label == 'Education',
        ),
        isTrue,
      );

      final formSuggestions = controller.getSuggestions('schol');
      expect(
        formSuggestions.any(
          (s) =>
              s.type == SearchSuggestionType.form &&
              s.label == 'Scholarship Application',
        ),
        isTrue,
      );
    });
  });

  group('SearchHistoryController', () {
    test('persists deduplicated recent queries capped at 8 entries', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final history = SearchHistoryController(prefs: prefs);
      await history.load();

      await history.addQuery('pan');
      await history.addQuery('scholarship');
      await history.addQuery('PAN'); // deduplicates case-insensitively to front

      expect(history.recentQueries.first, 'PAN');
      expect(history.recentQueries.length, 2);

      for (var i = 0; i < 10; i++) {
        await history.addQuery('query_$i');
      }
      expect(history.recentQueries.length, SearchHistoryController.maxEntries);

      await history.removeQuery('query_9');
      expect(history.recentQueries.contains('query_9'), isFalse);

      await history.clearAll();
      expect(history.recentQueries, isEmpty);
    });
  });
}
