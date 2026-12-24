import 'package:flutter_test/flutter_test.dart';
import 'package:formly/presentation/controllers/directory_controller.dart';

void main() {
  group('DirectoryController', () {
    test('filters by search query and category', () {
      final controller = DirectoryController();
      expect(controller.totalCount, 12);

      controller.setCategory('identity');
      expect(controller.visibleForms.length, 2);
      expect(
        controller.visibleForms.every((f) => f.categoryId == 'identity'),
        isTrue,
      );

      controller.setSearchQuery('PAN');
      expect(controller.visibleForms.length, 1);
      expect(controller.visibleForms.first.title, 'PAN Card Application');

      controller.resetFilters();
      expect(controller.visibleForms.length, 12);
      expect(controller.hasActiveFilters, isFalse);
    });

    test('sorts by name, duration, and document count', () {
      final controller = DirectoryController();

      controller.setSortOption(DirectorySortOption.nameAsc);
      expect(
        controller.visibleForms.first.title.compareTo(
              controller.visibleForms.last.title,
            ) <
            0,
        isTrue,
      );

      controller.setSortOption(DirectorySortOption.shortestTime);
      expect(
        controller.visibleForms.first.estimatedMinutes <=
            controller.visibleForms.last.estimatedMinutes,
        isTrue,
      );

      controller.setSortOption(DirectorySortOption.fewestDocs);
      expect(
        controller.visibleForms.first.requiredDocuments.length <=
            controller.visibleForms.last.requiredDocuments.length,
        isTrue,
      );
    });
  });
}
