import 'package:flutter/material.dart';

import '../../core/utils/date_formatter.dart';
import '../../domain/entities/form_field_entity.dart';
import '../../domain/entities/form_template_entity.dart';

/// Displays all answers grouped by step before final submission.
class WizardReviewStep extends StatelessWidget {
  const WizardReviewStep({
    super.key,
    required this.template,
    required this.answers,
    required this.accentColor,
    required this.onEditStep,
  });

  final FormTemplateEntity template;
  final Map<String, dynamic> answers;
  final Color accentColor;
  final ValueChanged<int> onEditStep;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Review & Submit',
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        Text(
          'Check your responses below. Tap Edit on any section to make changes.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        for (var i = 0; i < template.steps.length; i++) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${i + 1}. ${template.steps[i].title}',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => onEditStep(i),
                        icon: const Icon(Icons.edit_outlined, size: 16),
                        label: const Text('Edit'),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  ...template.steps[i].fields.map((field) {
                    final formatted = formatFieldAnswer(field, answers[field.id]);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 2,
                            child: Text(
                              field.label,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 3,
                            child: Text(
                              formatted,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: formatted == 'Not provided'
                                    ? FontWeight.w400
                                    : FontWeight.w600,
                                color: formatted == 'Not provided'
                                    ? colorScheme.onSurfaceVariant
                                    : colorScheme.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          if (i < template.steps.length - 1) const SizedBox(height: 14),
        ],
      ],
    );
  }
}

/// Converts a raw dynamic field answer into human-readable display text.
String formatFieldAnswer(FormFieldEntity field, dynamic value) {
  if (value == null) return 'Not provided';

  switch (field.type) {
    case FormFieldType.checkboxGroup:
      if (value is List && value.isNotEmpty) {
        return value.map((e) => e.toString()).join(', ');
      }
      return 'Not provided';

    case FormFieldType.toggle:
      return value == true ? 'Yes' : 'No';

    case FormFieldType.rating:
      final score = value is int ? value : 0;
      return score > 0 ? '$score / 5 stars' : 'Not provided';

    case FormFieldType.slider:
      final number = value is num ? value.toDouble() : 0.0;
      final text = number == number.roundToDouble()
          ? number.round().toString()
          : number.toStringAsFixed(1);
      return field.unit != null ? '$text ${field.unit}' : text;

    case FormFieldType.date:
      final str = value.toString().trim();
      final parsed = DateTime.tryParse(str);
      return parsed != null ? DateFormatter.formatDate(parsed) : 'Not provided';

    case FormFieldType.text:
    case FormFieldType.email:
    case FormFieldType.phone:
    case FormFieldType.multiline:
    case FormFieldType.dropdown:
    case FormFieldType.radio:
      final text = value.toString().trim();
      return text.isEmpty ? 'Not provided' : text;
  }
}
