/// Supported input types for dynamic form steps.
enum FormFieldType {
  text,
  email,
  phone,
  multiline,
  dropdown,
  radio,
  checkboxGroup,
  toggle,
  rating,
  slider,
  date,
}

/// Domain entity describing one configurable field inside a form step.
class FormFieldEntity {
  const FormFieldEntity({
    required this.id,
    required this.label,
    required this.type,
    this.hint,
    this.helperText,
    this.required = false,
    this.options = const [],
    this.minLength,
    this.maxLength,
    this.minSelections,
    this.minValue,
    this.maxValue,
    this.divisions,
    this.unit,
    this.defaultValue,
  });

  final String id;
  final String label;
  final FormFieldType type;
  final String? hint;
  final String? helperText;
  final bool required;
  final List<String> options;
  final int? minLength;
  final int? maxLength;
  final int? minSelections;
  final double? minValue;
  final double? maxValue;
  final int? divisions;
  final String? unit;
  final dynamic defaultValue;
}
