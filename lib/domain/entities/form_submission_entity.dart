import 'form_template_entity.dart';

/// Domain entity storing a completed form submission and its answers.
class FormSubmissionEntity {
  const FormSubmissionEntity({
    required this.id,
    required this.templateId,
    required this.templateTitle,
    required this.category,
    required this.submittedAt,
    required this.answers,
  });

  final String id;
  final String templateId;
  final String templateTitle;
  final FormCategory category;
  final DateTime submittedAt;

  /// Map of field ID -> primitive JSON-serializable answer value.
  final Map<String, dynamic> answers;

  /// Returns a concise summary value for list cards.
  String get previewText {
    final candidates = ['full_name', 'overall_rating', 'age_group', 'region'];
    for (final key in candidates) {
      final value = answers[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        if (key == 'overall_rating') {
          return 'Rated $value / 5';
        }
        return value.toString();
      }
    }
    return '${answers.length} answers recorded';
  }
}
