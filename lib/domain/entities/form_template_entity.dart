import 'form_step_entity.dart';

/// Categories of multi-step forms available in Formly.
enum FormCategory {
  profile,
  feedback,
  survey,
}

extension FormCategoryLabel on FormCategory {
  String get displayName => switch (this) {
        FormCategory.profile => 'Profile',
        FormCategory.feedback => 'Feedback',
        FormCategory.survey => 'Survey',
      };
}

/// Domain entity representing a complete multi-step form template.
class FormTemplateEntity {
  const FormTemplateEntity({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.estimatedMinutes,
    required this.steps,
  });

  final String id;
  final String title;
  final String subtitle;
  final FormCategory category;
  final int estimatedMinutes;
  final List<FormStepEntity> steps;

  int get totalFields =>
      steps.fold(0, (count, step) => count + step.fields.length);
}
