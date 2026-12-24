import 'package:flutter_test/flutter_test.dart';
import 'package:formly/presentation/controllers/guide_progress_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('GuideProgressController', () {
    test('tracks completed steps, calculates progress, persists, and resets',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = GuideProgressController(prefs: prefs);
      await controller.load();

      expect(controller.completedCount('guide_1', 4), 0);
      expect(controller.progressFor('guide_1', 4), 0.0);
      expect(controller.isGuideCompleted('guide_1', 4), isFalse);

      await controller.markStepCompleted('guide_1', 0);
      await controller.toggleStep('guide_1', 2);
      expect(controller.completedCount('guide_1', 4), 2);
      expect(controller.progressFor('guide_1', 4), 0.5);
      expect(controller.isStepCompleted('guide_1', 0), isTrue);
      expect(controller.isStepCompleted('guide_1', 2), isTrue);

      // Reload from SharedPreferences to verify persistence
      final reloaded = GuideProgressController(prefs: prefs);
      await reloaded.load();
      expect(reloaded.completedCount('guide_1', 4), 2);

      await reloaded.markStepCompleted('guide_1', 1);
      await reloaded.markStepCompleted('guide_1', 3);
      expect(reloaded.isGuideCompleted('guide_1', 4), isTrue);

      await reloaded.resetGuide('guide_1');
      expect(reloaded.completedCount('guide_1', 4), 0);
      expect(reloaded.isGuideCompleted('guide_1', 4), isFalse);
    });
  });
}
