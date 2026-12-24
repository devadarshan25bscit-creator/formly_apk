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

  static final RegExp _upperCaseRegex = RegExp(r'[A-Z]');
  static final RegExp _digitRegex = RegExp(r'[0-9]');
  static final RegExp _specialRegex = RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-]');

  /// Validates a person's full name for account screens.
  static String? validateFullName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Full name is required';
    if (trimmed.length < 2) return 'Enter at least 2 characters';
    return null;
  }

  /// Validates an email address for authentication flows.
  static String? validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Email address is required';
    if (!_emailRegex.hasMatch(email)) return 'Enter a valid email address';
    return null;
  }

  /// Validates a password. When [requireStrong] is true (Sign Up),
  /// enforces length >= 8 plus at least one uppercase letter and digit.
  static String? validatePassword(
    String? value, {
    bool requireStrong = false,
  }) {
    final password = value ?? '';
    if (password.isEmpty) return 'Password is required';
    if (requireStrong) {
      if (password.length < 8) return 'Use at least 8 characters';
      if (!_upperCaseRegex.hasMatch(password)) {
        return 'Include at least 1 uppercase letter';
      }
      if (!_digitRegex.hasMatch(password)) {
        return 'Include at least 1 number';
      }
    } else if (password.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  /// Validates that confirmation password matches [password].
  static String? validateConfirmPassword(String? value, String password) {
    if ((value ?? '').isEmpty) return 'Please confirm your password';
    if (value != password) return 'Passwords do not match';
    return null;
  }

  /// Returns a password strength score from 0 (empty) to 4 (strong).
  static int passwordStrength(String value) {
    if (value.isEmpty) return 0;
    var score = 0;
    if (value.length >= 8) score++;
    if (_upperCaseRegex.hasMatch(value)) score++;
    if (_digitRegex.hasMatch(value)) score++;
    if (_specialRegex.hasMatch(value) || value.length >= 12) score++;
    return score;
  }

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
