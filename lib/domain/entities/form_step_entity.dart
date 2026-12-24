import 'form_field_entity.dart';

/// Domain entity representing one logical step in a multi-step form wizard.
class FormStepEntity {
  const FormStepEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.fields,
  });

  final String id;
  final String title;
  final String description;
  final List<FormFieldEntity> fields;
}
