import '../../domain/entities/form_template_entity.dart';
import 'form_step_model.dart';

/// Data model representing a serializable [FormTemplateEntity].
class FormTemplateModel extends FormTemplateEntity {
  const FormTemplateModel({
    required super.id,
    required super.title,
    required super.subtitle,
    required super.category,
    required super.estimatedMinutes,
    required List<FormStepModel> super.steps,
  });

  factory FormTemplateModel.fromJson(Map<String, dynamic> json) {
    final categoryName = json['category'] as String? ?? 'survey';
    final category = FormCategory.values.firstWhere(
      (item) => item.name == categoryName,
      orElse: () => FormCategory.survey,
    );
    final stepsJson = json['steps'] as List<dynamic>? ?? const [];

    return FormTemplateModel(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      category: category,
      estimatedMinutes: json['estimatedMinutes'] as int? ?? 2,
      steps: stepsJson
          .map((item) => FormStepModel.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'category': category.name,
        'estimatedMinutes': estimatedMinutes,
        'steps':
            steps.map((step) => (step as FormStepModel).toJson()).toList(),
      };
}
