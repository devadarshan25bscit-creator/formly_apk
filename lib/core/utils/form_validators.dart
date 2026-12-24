import '../../domain/entities/form_field_entity.dart';

/// Pure validation logic for dynamic form fields.
class FormValidators {
  FormValidators._();

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  static final RegExp _phoneRegex = RegExp(
    r'^[+]?[0-9\s\-()]{7,18}$',
  );

  /// Validates a single [field] against its current [value].
  /// Returns an error message when invalid, or `null` when valid.
  static String? validateField(FormFieldEntity field, dynamic value) {
    switch (field.type) {
      case FormFieldType.text:
      case FormFieldType.multiline:
        final text = (value as String?)?.trim() ?? '';
        if (field.required && text.isEmpty) {
          return '${field.label} is required';
        }
        if (text.isNotEmpty &&
            field.minLength != null &&
            text.length < field.minLength!) {
          return 'Enter at least ${field.minLength} characters';
        }
        if (text.isNotEmpty &&
            field.maxLength != null &&
            text.length > field.maxLength!) {
          return 'Keep under ${field.maxLength} characters';
        }
        return null;

      case FormFieldType.email:
        final email = (value as String?)?.trim() ?? '';
        if (field.required && email.isEmpty) {
          return '${field.label} is required';
        }
        if (email.isNotEmpty && !_emailRegex.hasMatch(email)) {
          return 'Enter a valid email address';
        }
        return null;

      case FormFieldType.phone:
        final phone = (value as String?)?.trim() ?? '';
        if (field.required && phone.isEmpty) {
          return '${field.label} is required';
        }
        if (phone.isNotEmpty && !_phoneRegex.hasMatch(phone)) {
          return 'Enter a valid phone number';
        }
        return null;

      case FormFieldType.dropdown:
      case FormFieldType.radio:
        final selected = (value as String?)?.trim() ?? '';
        if (field.required && selected.isEmpty) {
          return 'Please select ${field.label.toLowerCase()}';
        }
        return null;

      case FormFieldType.checkboxGroup:
        final selectedList = value is List ? value : const [];
        final minCount = field.minSelections ?? (field.required ? 1 : 0);
        if (minCount > 0 && selectedList.length < minCount) {
          return minCount == 1
              ? 'Select at least 1 option'
              : 'Select at least $minCount options';
        }
        return null;

      case FormFieldType.rating:
        final rating = value is int ? value : 0;
        if (field.required && rating <= 0) {
          return 'Please provide a rating';
        }
        return null;

      case FormFieldType.date:
        final dateStr = (value as String?)?.trim() ?? '';
        if (field.required && dateStr.isEmpty) {
          return 'Please choose a date';
        }
        return null;

      case FormFieldType.slider:
      case FormFieldType.toggle:
        return null;
    }
  }
}
