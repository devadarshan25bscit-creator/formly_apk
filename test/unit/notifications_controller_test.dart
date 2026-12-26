import 'package:flutter_test/flutter_test.dart';
import 'package:formly/domain/entities/notification_entity.dart';
import 'package:formly/presentation/controllers/document_checklist_controller.dart';
import 'package:formly/presentation/controllers/notifications_controller.dart';
import 'package:formly/presentation/controllers/saved_guides_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('NotificationsController', () {
    test('builds live alerts for checklists, saved guides, announcements, and reminders',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final checklists = DocumentChecklistController(prefs: prefs);
      final savedGuides = SavedGuidesController(prefs: prefs);
      final notifications = NotificationsController(prefs: prefs);

      await checklists.toggleDocument('dir_aadhaar_update', 0); // 1 of 3
      await savedGuides.saveForm('dir_pan_application', collection: 'Priority');
      await notifications.addReminder(
        title: 'Upload electricity bill',
        note: 'PDF under 2MB',
        dueDate: DateTime(2026, 12, 30),
      );

      final feed = notifications.buildFeed(
        checklistController: checklists,
        savedGuidesController: savedGuides,
      );

      expect(
        feed.any((item) => item.type == NotificationType.checklist),
        isTrue,
      );
      expect(
        feed.any((item) => item.type == NotificationType.savedGuide),
        isTrue,
      );
      expect(
        feed.any((item) => item.type == NotificationType.announcement && item.isVerified),
        isTrue,
      );
      expect(
        feed.any((item) => item.type == NotificationType.customReminder),
        isTrue,
      );

      final initialUnread = notifications.unreadCount(
        checklistController: checklists,
        savedGuidesController: savedGuides,
      );
      expect(initialUnread, greaterThanOrEqualTo(6));

      await notifications.markAllRead(feed.map((e) => e.id));
      expect(
        notifications.unreadCount(
          checklistController: checklists,
          savedGuidesController: savedGuides,
        ),
        0,
      );

      await notifications.dismiss(feed.first.id);
      final afterDismiss = notifications.buildFeed(
        checklistController: checklists,
        savedGuidesController: savedGuides,
      );
      expect(afterDismiss.length, feed.length - 1);

      // Preference toggle hides checklist alerts
      await notifications.setChecklistAlertsEnabled(false);
      final withoutChecklist = notifications.buildFeed(
        checklistController: checklists,
        savedGuidesController: savedGuides,
      );
      expect(
        withoutChecklist.any((i) => i.type == NotificationType.checklist),
        isFalse,
      );
    });
  });
}
