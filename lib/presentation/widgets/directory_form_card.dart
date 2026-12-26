import 'package:flutter/material.dart';

import '../../core/animations/interactive_animations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/status_badge.dart';
import '../../domain/entities/directory_form_entity.dart';

/// Clean rounded card representing one form inside the searchable Form Directory.
class DirectoryFormCard extends StatelessWidget {
  const DirectoryFormCard({
    super.key,
    required this.form,
    required this.onTap,
    this.isSaved = false,
    this.onToggleSave,
  });

  final DirectoryFormEntity form;
  final VoidCallback onTap;
  final bool isSaved;
  final VoidCallback? onToggleSave;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final iconColor = isDark
        ? Color.lerp(form.accentColor, Colors.white, 0.62)!
        : form.accentColor;

    return PressableScale(
      pressedScale: 0.985,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
          padding: AppSpacing.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: form.accentColor
                          .withValues(alpha: isDark ? 0.28 : 0.10),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      border: Border.all(
                        color: form.accentColor
                            .withValues(alpha: isDark ? 0.25 : 0.12),
                      ),
                    ),
                    child: Icon(form.icon, color: iconColor, size: 22),
                  ),
                  const SizedBox(width: AppSpacing.sm + 2),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            StatusBadge(
                              label: form.categoryLabel,
                              color: form.accentColor,
                            ),
                            if (form.isPopular)
                              const StatusBadge(
                                label: 'Popular',
                                color: AppColors.warning,
                                icon: Icons.star_rounded,
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          form.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontSize: 16,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onToggleSave != null)
                    IconButton(
                      tooltip: isSaved ? 'Remove bookmark' : 'Save guide',
                      onPressed: onToggleSave,
                      icon: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        transitionBuilder: (child, animation) =>
                            ScaleTransition(scale: animation, child: child),
                        child: Icon(
                          isSaved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          key: ValueKey(isSaved),
                          color: isSaved
                              ? colorScheme.primary
                              : colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                form.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: 14,
                runSpacing: 6,
                children: [
                  _DirMeta(
                    icon: Icons.schedule_rounded,
                    label: '~${form.estimatedMinutes} min',
                  ),
                  _DirMeta(
                    icon: Icons.layers_outlined,
                    label: '${form.stepCount} steps',
                  ),
                  _DirMeta(
                    icon: Icons.description_outlined,
                    label:
                        '${form.requiredDocuments.length} doc${form.requiredDocuments.length == 1 ? '' : 's'}',
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.xs,
                  runSpacing: 4,
                  children: [
                    Text(
                      form.difficulty.displayName,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            'View details',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: colorScheme.primary,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: colorScheme.primary,
                        ),
                      ],
                    ),
                  ],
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

class _DirMeta extends StatelessWidget {
  const _DirMeta({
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
        Icon(icon, size: 14.5, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Modal bottom sheet showing full description, documents checklist, and wizard launch.
Future<void> showDirectoryFormSheet({
  required BuildContext context,
  required DirectoryFormEntity form,
  VoidCallback? onStartWizard,
}) {
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;
  final isDark = theme.brightness == Brightness.dark;
  final iconColor = isDark
      ? Color.lerp(form.accentColor, Colors.white, 0.62)!
      : form.accentColor;

  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: theme.cardTheme.color ?? colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSpacing.radiusXl),
      ),
    ),
    builder: (context) {
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xs,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: form.accentColor
                            .withValues(alpha: isDark ? 0.28 : 0.12),
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusMd),
                      ),
                      child: Icon(form.icon, color: iconColor, size: 24),
                    ),
                    const SizedBox(width: AppSpacing.sm + 2),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StatusBadge(
                            label: form.categoryLabel,
                            color: form.accentColor,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            form.title,
                            style: theme.textTheme.headlineSmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  form.description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    StatusBadge(
                      label: '~${form.estimatedMinutes} min',
                      color: colorScheme.primary,
                      icon: Icons.schedule_rounded,
                    ),
                    StatusBadge(
                      label: '${form.stepCount} steps',
                      color: colorScheme.secondary,
                      icon: Icons.layers_outlined,
                    ),
                    StatusBadge(
                      label: form.difficulty.displayName,
                      color: form.accentColor,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Required Documents', style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs + 2),
                for (final doc in form.requiredDocuments)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 18,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: AppSpacing.xs + 2),
                        Expanded(
                          child: Text(doc, style: theme.textTheme.bodyMedium),
                        ),
                      ],
                    ),
                  ),
                if (onStartWizard != null) ...[
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        onStartWizard();
                      },
                      icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                      label: const Text('Start Guided Wizard'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}
