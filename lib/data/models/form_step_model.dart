import '../../domain/entities/form_step_entity.dart';
import 'form_field_model.dart';

/// Data model representing a serializable [FormStepEntity].
class FormStepModel extends FormStepEntity {
  const FormStepModel({
    required super.id,
    required super.title,
    required super.description,
    required List<FormFieldModel> super.fields,
  });

  factory FormStepModel.fromJson(Map<String, dynamic> json) {
    final fieldsJson = json['fields'] as List<dynamic>? ?? const [];
    return FormStepModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      fields: fieldsJson
          .map((item) => FormFieldModel.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'fields': fields
            .map((field) => (field as FormFieldModel).toJson())
            .toList(),
      };
}
