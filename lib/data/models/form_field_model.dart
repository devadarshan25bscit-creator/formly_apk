import '../../domain/entities/form_field_entity.dart';

/// Data model representing a serializable [FormFieldEntity].
class FormFieldModel extends FormFieldEntity {
  const FormFieldModel({
    required super.id,
    required super.label,
    required super.type,
    super.hint,
    super.helperText,
    super.required,
    super.options,
    super.minLength,
    super.maxLength,
    super.minSelections,
    super.minValue,
    super.maxValue,
    super.divisions,
    super.unit,
    super.defaultValue,
  });

  factory FormFieldModel.fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String? ?? 'text';
    final type = FormFieldType.values.firstWhere(
      (item) => item.name == typeName,
      orElse: () => FormFieldType.text,
    );

    return FormFieldModel(
      id: json['id'] as String,
      label: json['label'] as String,
      type: type,
      hint: json['hint'] as String?,
      helperText: json['helperText'] as String?,
      required: json['required'] as bool? ?? false,
      options: (json['options'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      minLength: json['minLength'] as int?,
      maxLength: json['maxLength'] as int?,
      minSelections: json['minSelections'] as int?,
      minValue: (json['minValue'] as num?)?.toDouble(),
      maxValue: (json['maxValue'] as num?)?.toDouble(),
      divisions: json['divisions'] as int?,
      unit: json['unit'] as String?,
      defaultValue: json['defaultValue'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'type': type.name,
        if (hint != null) 'hint': hint,
        if (helperText != null) 'helperText': helperText,
        'required': required,
        if (options.isNotEmpty) 'options': options,
        if (minLength != null) 'minLength': minLength,
        if (maxLength != null) 'maxLength': maxLength,
        if (minSelections != null) 'minSelections': minSelections,
        if (minValue != null) 'minValue': minValue,
        if (maxValue != null) 'maxValue': maxValue,
        if (divisions != null) 'divisions': divisions,
        if (unit != null) 'unit': unit,
        if (defaultValue != null) 'defaultValue': defaultValue,
      };
}
