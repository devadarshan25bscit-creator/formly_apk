import 'package:flutter_test/flutter_test.dart';
import 'package:formly/core/utils/form_validators.dart';
import 'package:formly/domain/entities/form_field_entity.dart';

void main() {
  group('FormValidators', () {
    test('validates required text and minimum length', () {
      const field = FormFieldEntity(
        id: 'name',
        label: 'Full Name',
        type: FormFieldType.text,
        required: true,
        minLength: 3,
      );

      expect(FormValidators.validateField(field, ''), 'Full Name is required');
      expect(
        FormValidators.validateField(field, 'Jo'),
        'Enter at least 3 characters',
      );
      expect(FormValidators.validateField(field, 'Jordan'), isNull);
    });

    test('validates email format and optional blank email', () {
      const requiredEmail = FormFieldEntity(
        id: 'email',
        label: 'Email Address',
        type: FormFieldType.email,
        required: true,
      );
      const optionalEmail = FormFieldEntity(
        id: 'followup',
        label: 'Contact Email',
        type: FormFieldType.email,
      );

      expect(
        FormValidators.validateField(requiredEmail, ''),
        'Email Address is required',
      );
      expect(
        FormValidators.validateField(requiredEmail, 'invalid-email'),
        'Enter a valid email address',
      );
      expect(
        FormValidators.validateField(requiredEmail, 'alex@formly.app'),
        isNull,
      );
      expect(FormValidators.validateField(optionalEmail, ''), isNull);
      expect(
        FormValidators.validateField(optionalEmail, 'bad'),
        'Enter a valid email address',
      );
    });

    test('validates phone numbers only when provided or required', () {
      const field = FormFieldEntity(
        id: 'phone',
        label: 'Phone',
        type: FormFieldType.phone,
      );

      expect(FormValidators.validateField(field, ''), isNull);
      expect(
        FormValidators.validateField(field, 'abc'),
        'Enter a valid phone number',
      );
      expect(FormValidators.validateField(field, '+1 555 234 5678'), isNull);
    });

    test('validates checkbox group minimum selections', () {
      const field = FormFieldEntity(
        id: 'topics',
        label: 'Topics',
        type: FormFieldType.checkboxGroup,
        required: true,
        minSelections: 2,
        options: ['A', 'B', 'C'],
      );

      expect(
        FormValidators.validateField(field, ['A']),
        'Select at least 2 options',
      );
      expect(FormValidators.validateField(field, ['A', 'C']), isNull);
    });

    test('validates required rating', () {
      const field = FormFieldEntity(
        id: 'rating',
        label: 'Rating',
        type: FormFieldType.rating,
        required: true,
      );

      expect(
        FormValidators.validateField(field, 0),
        'Please provide a rating',
      );
      expect(FormValidators.validateField(field, 5), isNull);
    });
  });
}
