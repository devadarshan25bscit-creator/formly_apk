import 'form_template_entity.dart';

/// Domain entity representing a concise form preparation guide on the dashboard.
class FormGuideEntity {
  const FormGuideEntity({
    required this.id,
    required this.title,
    required this.summary,
    required this.category,
    required this.readMinutes,
    required this.updatedLabel,
    required this.linkedTemplateId,
    required this.checklist,
  });

  final String id;
  final String title;
  final String summary;
  final FormCategory category;
  final int readMinutes;
  final String updatedLabel;
  final String linkedTemplateId;
  final List<String> checklist;
}
