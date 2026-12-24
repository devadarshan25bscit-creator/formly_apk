import 'package:flutter_test/flutter_test.dart';
import 'package:formly/data/datasources/form_template_seed.dart';
import 'package:formly/presentation/controllers/form_wizard_controller.dart';

void main() {
  group('FormWizardController', () {
    test('blocks step advance when required fields are empty', () {
      final template = FormTemplateSeed.templates.first; // Profile Setup
      final controller = FormWizardController(template: template);

      expect(controller.currentStepIndex, 0);
      expect(controller.nextStep(), isFalse);
      expect(controller.currentStepIndex, 0);
      expect(controller.errorFor('full_name'), isNotNull);
      expect(controller.errorFor('email'), isNotNull);
    });

    test('clears errors once valid values are entered and completes wizard', () {
      final template = FormTemplateSeed.templates.first; // Profile Setup
      final controller = FormWizardController(template: template);

      final nameField = template.steps[0].fields[0];
      final emailField = template.steps[0].fields[1];
      controller.nextStep();
      expect(controller.errorFor('full_name'), isNotNull);

      controller.updateAnswer(nameField, 'Jordan Patel');
      controller.updateAnswer(emailField, 'jordan@example.com');
      expect(controller.errorFor('full_name'), isNull);
      expect(controller.errorFor('email'), isNull);

      expect(controller.nextStep(), isTrue);
      expect(controller.currentStepIndex, 1);

      // Step 2: Role & Experience
      controller.updateAnswer(template.steps[1].fields[0], 'Software Developer');
      controller.updateAnswer(template.steps[1].fields[1], 'Senior');
      expect(controller.nextStep(), isTrue);
      expect(controller.currentStepIndex, 2);

      // Step 3: Preferences
      controller.toggleCheckboxOption(
        template.steps[2].fields[0],
        'Mobile Development',
      );
      expect(controller.nextStep(), isTrue);
      expect(controller.isReviewStep, isTrue);

      final submission = controller.buildSubmission();
      expect(submission, isNotNull);
      expect(submission!.templateId, 'profile_setup');
      expect(submission.answers['full_name'], 'Jordan Patel');
      expect(submission.answers['interests'], ['Mobile Development']);
    });
  });
}
