import 'package:flutter_test/flutter_test.dart';
import 'package:formly/domain/entities/help_center_entity.dart';
import 'package:formly/presentation/controllers/help_center_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('HelpCenterController', () {
    test('submits, persists, and deletes support, feedback, and report tickets',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = HelpCenterController(prefs: prefs);
      await controller.load();

      expect(controller.tickets, isEmpty);

      final sup = await controller.submitTicket(
        type: HelpTicketType.support,
        subject: 'Sync help',
        message: 'How do I enable Firestore sync?',
      );
      expect(sup.id.startsWith('SUP-'), isTrue);

      final fdb = await controller.submitTicket(
        type: HelpTicketType.feedback,
        subject: 'Design',
        message: 'Love the navy theme!',
        tag: 'Design',
        rating: 5,
      );
      expect(fdb.id.startsWith('FDB-'), isTrue);

      final rpt = await controller.submitTicket(
        type: HelpTicketType.reportInfo,
        subject: 'PAN Card Application',
        message: 'Fee link moved to a new URL.',
        tag: 'Broken Link',
      );
      expect(rpt.id.startsWith('RPT-'), isTrue);

      // Verify persistence
      final reloaded = HelpCenterController(prefs: prefs);
      await reloaded.load();
      expect(reloaded.tickets.length, 3);
      expect(reloaded.tickets.first.id, rpt.id);

      await reloaded.deleteTicket(sup.id);
      expect(reloaded.tickets.length, 2);
    });
  });
}
