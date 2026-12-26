import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/widgets/status_badge.dart';
import '../../domain/entities/form_submission_entity.dart';
import '../../domain/entities/form_template_entity.dart';
import '../widgets/category_style.dart';
import '../widgets/wizard_review_step.dart';

/// Displays all answers from a saved [FormSubmissionEntity] grouped by step.
class SubmissionDetailPage extends StatelessWidget {
  const SubmissionDetailPage({
    super.key,
    required this.submission,
    required this.template,
    required this.onDelete,
  });

  final FormSubmissionEntity submission;
  final FormTemplateEntity? template;
  final Future<void> Function() onDelete;

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete submission?'),
        content: const Text('This action removes the response permanently.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await onDelete();
      if (context.mounted) {
        Navigator.of(context).pop(true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseAccent = CategoryStyle.colorFor(submission.category);
    final accent = isDark ? colorScheme.primary : baseAccent;

    return Scaffold(
      appBar: AppBar(
        title: Text(submission.templateTitle),
        actions: [
          IconButton(
            tooltip: 'Delete submission',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.maxWizardWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            StatusBadge(
                              label: submission.category.displayName,
                              color: accent,
                              icon: CategoryStyle.iconFor(submission.category),
                            ),
                            StatusBadge(
                              label: '${submission.answers.length} answers',
                              color: colorScheme.primary,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          submission.templateTitle,
                          style: theme.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.schedule_rounded,
                              size: 16,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Submitted ${DateFormatter.formatDateTime(submission.submittedAt)}',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (template != null)
                  for (var i = 0; i < template!.steps.length; i++) ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${i + 1}. ${template!.steps[i].title}',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: accent,
                              ),
                            ),
                            const Divider(height: 22),
                            ...template!.steps[i].fields.map((field) {
                              final formatted = formatFieldAnswer(
                                field,
                                submission.answers[field.id],
                              );
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      field.label,
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      formatted,
                                      style:
                                          theme.textTheme.bodyLarge?.copyWith(
                                        fontWeight: formatted == 'Not provided'
                                            ? FontWeight.w400
                                            : FontWeight.w500,
                                        color: formatted == 'Not provided'
                                            ? colorScheme.onSurfaceVariant
                                            : colorScheme.onSurface,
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
                    if (i < template!.steps.length - 1)
                      const SizedBox(height: 14),
                  ]
                else
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: submission.answers.entries.map((entry) {
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(entry.key),
                            subtitle: Text(entry.value.toString()),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
