import 'package:flutter/material.dart';

import '../../core/animations/interactive_animations.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/status_badge.dart';
import '../../domain/entities/form_template_entity.dart';
import 'category_style.dart';

/// Material 3 card presenting a multi-step form template on the Explore tab.
class FormTemplateCard extends StatelessWidget {
  const FormTemplateCard({
    super.key,
    required this.template,
    required this.completedCount,
    required this.onStart,
  });

  final FormTemplateEntity template;
  final int completedCount;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = CategoryStyle.colorFor(template.category);
    final icon = CategoryStyle.iconFor(template.category);
    final isDark = theme.brightness == Brightness.dark;

    return PressableScale(
      pressedScale: 0.985,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onStart,
          child: Padding(
          padding: AppSpacing.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: isDark ? 0.24 : 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      icon,
                      color: isDark
                          ? Color.lerp(accent, Colors.white, 0.62)
                          : accent,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            StatusBadge(
                              label: template.category.displayName,
                              color: accent,
                            ),
                            if (completedCount > 0) ...[
                              const SizedBox(width: 8),
                              StatusBadge(
                                label: '$completedCount saved',
                                color: colorScheme.secondary,
                                icon: Icons.check_circle_outline_rounded,
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          template.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                template.subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 14,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _MetaChip(
                    icon: Icons.layers_outlined,
                    label: '${template.steps.length} steps',
                  ),
                  _MetaChip(
                    icon: Icons.tune_rounded,
                    label: '${template.totalFields} fields',
                  ),
                  _MetaChip(
                    icon: Icons.schedule_rounded,
                    label: '~${template.estimatedMinutes} min',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: PressableScale(
                      pressedScale: 0.96,
                      enableHaptics: true,
                      child: FilledButton.icon(
                        onPressed: onStart,
                        style: isDark
                            ? FilledButton.styleFrom(
                                backgroundColor: colorScheme.primary,
                                foregroundColor: colorScheme.onPrimary,
                              )
                            : FilledButton.styleFrom(
                                backgroundColor: accent,
                                foregroundColor: Colors.white,
                              ),
                        icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                        label: const Text('Start Wizard'),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
