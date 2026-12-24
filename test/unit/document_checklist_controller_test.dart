import 'package:flutter_test/flutter_test.dart';
import 'package:formly/presentation/controllers/document_checklist_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('DocumentChecklistController', () {
    test('toggles, persists, marks all, and resets document checklists',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = DocumentChecklistController(prefs: prefs);
      await controller.load();

      expect(controller.checkedCount('dir_pan', 4), 0);
      expect(controller.progressFor('dir_pan', 4), 0.0);

      await controller.toggleDocument('dir_pan', 0);
      await controller.toggleDocument('dir_pan', 2);
      expect(controller.checkedCount('dir_pan', 4), 2);
      expect(controller.progressFor('dir_pan', 4), 0.5);
      expect(controller.isAllReady('dir_pan', 4), isFalse);

      // Verify saved progress reloads cleanly
      final reloaded = DocumentChecklistController(prefs: prefs);
      await reloaded.load();
      expect(reloaded.isChecked('dir_pan', 0), isTrue);
      expect(reloaded.isChecked('dir_pan', 2), isTrue);
      expect(reloaded.checkedCount('dir_pan', 4), 2);

      await reloaded.markAll('dir_pan', 4);
      expect(reloaded.isAllReady('dir_pan', 4), isTrue);
      expect(reloaded.totalCheckedCount, 4);

      await reloaded.resetChecklist('dir_pan');
      expect(reloaded.checkedCount('dir_pan', 4), 0);
      expect(reloaded.isAllReady('dir_pan', 4), isFalse);
    });
  });
}
