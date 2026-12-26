import 'package:flutter_test/flutter_test.dart';
import 'package:formly/presentation/controllers/saved_guides_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('SavedGuidesController', () {
    test('bookmarks, organizes into collections, persists, and removes forms',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = SavedGuidesController(prefs: prefs);
      await controller.load();

      expect(controller.savedCount, 0);
      expect(controller.isSaved('dir_pan_application'), isFalse);

      final savedNow = await controller.toggleSave('dir_pan_application');
      expect(savedNow, isTrue);
      expect(controller.isSaved('dir_pan_application'), isTrue);
      expect(controller.collectionFor('dir_pan_application'), 'To Apply');

      final created = await controller.createCollection('College Docs');
      expect(created, isTrue);
      expect(await controller.createCollection('college docs'), isFalse);

      await controller.moveToCollection('dir_pan_application', 'College Docs');
      expect(controller.collectionFor('dir_pan_application'), 'College Docs');
      expect(controller.countInCollection('College Docs'), 1);

      // Reload from SharedPreferences to verify persistence
      final reloaded = SavedGuidesController(prefs: prefs);
      await reloaded.load();
      expect(reloaded.isSaved('dir_pan_application'), isTrue);
      expect(reloaded.collectionFor('dir_pan_application'), 'College Docs');
      expect(reloaded.allCollections, contains('College Docs'));

      await reloaded.remove('dir_pan_application');
      expect(reloaded.savedCount, 0);
    });
  });
}
