import 'package:flutter/foundation.dart';

import '../../core/utils/form_validators.dart';
import '../../domain/entities/form_field_entity.dart';
import '../../domain/entities/form_step_entity.dart';
import '../../domain/entities/form_submission_entity.dart';
import '../../domain/entities/form_template_entity.dart';

/// Manages multi-step wizard navigation, draft answers, and validation.
class FormWizardController extends ChangeNotifier {
  FormWizardController({required this.template}) {
    _seedDefaultValues();
  }

  final FormTemplateEntity template;

  final Map<String, dynamic> _answers = {};
  final Map<String, String> _errors = {};
  final Set<String> _userTouchedFields = {};
  int _currentStepIndex = 0;
  bool _isSubmitting = false;

  /// Total wizard pages including the final Review & Submit step.
  int get totalPages => template.steps.length + 1;

  int get currentStepIndex => _currentStepIndex;

  bool get isReviewStep => _currentStepIndex == template.steps.length;

  bool get isFirstStep => _currentStepIndex == 0;

  bool get isSubmitting => _isSubmitting;

  bool get hasUnsavedChanges => _userTouchedFields.isNotEmpty;

  FormStepEntity? get currentStep =>
      isReviewStep ? null : template.steps[_currentStepIndex];

  double get progress => (_currentStepIndex + 1) / totalPages;

  Map<String, dynamic> get answers => Map.unmodifiable(_answers);

  dynamic valueFor(String fieldId) => _answers[fieldId];

  String? errorFor(String fieldId) => _errors[fieldId];

  void _seedDefaultValues() {
    for (final step in template.steps) {
      for (final field in step.fields) {
        if (field.defaultValue != null) {
          _answers[field.id] = field.defaultValue;
        } else if (field.type == FormFieldType.checkboxGroup) {
          _answers[field.id] = <String>[];
        } else if (field.type == FormFieldType.toggle) {
          _answers[field.id] = false;
        } else if (field.type == FormFieldType.rating) {
          _answers[field.id] = 0;
        } else if (field.type == FormFieldType.slider) {
          _answers[field.id] = field.minValue ?? 0.0;
        }
      }
    }
  }

  void updateAnswer(FormFieldEntity field, dynamic value) {
    _answers[field.id] = value;
    _userTouchedFields.add(field.id);

    if (_errors.containsKey(field.id)) {
      final error = FormValidators.validateField(field, value);
      if (error == null) {
        _errors.remove(field.id);
      } else {
        _errors[field.id] = error;
      }
    }
    notifyListeners();
  }

  void toggleCheckboxOption(FormFieldEntity field, String option) {
    final current = List<String>.from(
      (_answers[field.id] as List<dynamic>? ?? const [])
          .map((e) => e.toString()),
    );
    if (current.contains(option)) {
      current.remove(option);
    } else {
      current.add(option);
    }
    updateAnswer(field, current);
  }

  /// Validates every field on the active step. Returns `true` when valid.
  bool validateCurrentStep() {
    final step = currentStep;
    if (step == null) return true;

    var isValid = true;
    for (final field in step.fields) {
      final error = FormValidators.validateField(field, _answers[field.id]);
      if (error != null) {
        _errors[field.id] = error;
        isValid = false;
      } else {
        _errors.remove(field.id);
      }
    }
    notifyListeners();
    return isValid;
  }

  /// Validates the current step and advances if valid.
  bool nextStep() {
    if (isReviewStep) return true;
    if (!validateCurrentStep()) return false;

    _currentStepIndex++;
    notifyListeners();
    return true;
  }

  void previousStep() {
    if (_currentStepIndex == 0) return;
    _currentStepIndex--;
    notifyListeners();
  }

  /// Jumps directly to an earlier step (or any step from the Review screen).
  void jumpToStep(int index) {
    if (index < 0 || index >= totalPages) return;
    if (index <= _currentStepIndex || isReviewStep) {
      _currentStepIndex = index;
      notifyListeners();
    }
  }

  /// Builds the final [FormSubmissionEntity] if all steps pass validation.
  FormSubmissionEntity? buildSubmission() {
    for (var i = 0; i < template.steps.length; i++) {
      final step = template.steps[i];
      for (final field in step.fields) {
        final error = FormValidators.validateField(field, _answers[field.id]);
        if (error != null) {
          _errors[field.id] = error;
          _currentStepIndex = i;
          notifyListeners();
          return null;
        }
      }
    }

    final cleanedAnswers = <String, dynamic>{};
    for (final step in template.steps) {
      for (final field in step.fields) {
        final value = _answers[field.id];
        if (value == null) continue;
        if (value is String) {
          final trimmed = value.trim();
          if (trimmed.isNotEmpty) {
            cleanedAnswers[field.id] = trimmed;
          }
        } else if (value is List) {
          if (value.isNotEmpty) {
            cleanedAnswers[field.id] = value.map((e) => e.toString()).toList();
          }
        } else {
          cleanedAnswers[field.id] = value;
        }
      }
    }

    final now = DateTime.now();
    return FormSubmissionEntity(
      id: '${template.id}_${now.microsecondsSinceEpoch}',
      templateId: template.id,
      templateTitle: template.title,
      category: template.category,
      submittedAt: now,
      answers: cleanedAnswers,
    );
  }

  void setSubmitting(bool value) {
    if (_isSubmitting == value) return;
    _isSubmitting = value;
    notifyListeners();
  }
}
