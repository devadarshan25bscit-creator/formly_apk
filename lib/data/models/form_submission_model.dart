import '../../domain/entities/form_submission_entity.dart';
import '../../domain/entities/form_template_entity.dart';

/// Data model handling JSON conversion for [FormSubmissionEntity].
class FormSubmissionModel extends FormSubmissionEntity {
  const FormSubmissionModel({
    required super.id,
    required super.templateId,
    required super.templateTitle,
    required super.category,
    required super.submittedAt,
    required super.answers,
  });

  factory FormSubmissionModel.fromEntity(FormSubmissionEntity entity) {
    return FormSubmissionModel(
      id: entity.id,
      templateId: entity.templateId,
      templateTitle: entity.templateTitle,
      category: entity.category,
      submittedAt: entity.submittedAt,
      answers: Map<String, dynamic>.from(entity.answers),
    );
  }

  factory FormSubmissionModel.fromJson(Map<String, dynamic> json) {
    final categoryName = json['category'] as String? ?? 'survey';
    final category = FormCategory.values.firstWhere(
      (item) => item.name == categoryName,
      orElse: () => FormCategory.survey,
    );

    final rawAnswers = json['answers'] as Map<String, dynamic>? ?? const {};
    final answers = <String, dynamic>{};
    rawAnswers.forEach((key, value) {
      if (value is List) {
        answers[key] = value.map((e) => e.toString()).toList();
      } else {
        answers[key] = value;
      }
    });

    return FormSubmissionModel(
      id: json['id'] as String,
      templateId: json['templateId'] as String,
      templateTitle: json['templateTitle'] as String,
      category: category,
      submittedAt: DateTime.parse(json['submittedAt'] as String),
      answers: answers,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'templateId': templateId,
        'templateTitle': templateTitle,
        'category': category.name,
        'submittedAt': submittedAt.toIso8601String(),
        'answers': answers,
      };
}
