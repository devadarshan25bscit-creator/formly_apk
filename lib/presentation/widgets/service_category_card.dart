import 'package:flutter/material.dart';

import '../../core/animations/interactive_animations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/status_badge.dart';
import '../../domain/entities/service_category_entity.dart';

/// Rounded premium category card with tinted icon badge, subtitle, and count.
class ServiceCategoryCard extends StatelessWidget {
  const ServiceCategoryCard({
    super.key,
    required this.category,
    required this.onTap,
    this.selected = false,
  });

  final ServiceCategoryEntity category;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final accent = category.accentColor;
    final iconColor = isDark
        ? Color.lerp(accent, Colors.white, 0.62)!
        : accent;

    final cardColor = selected
        ? (isDark ? const Color(0xFF1E3A6D) : AppColors.navyPrimary)
        : (isDark ? AppColors.darkCard : AppColors.white);
    final titleColor = selected ? AppColors.white : colorScheme.onSurface;
    final subtitleColor = selected
        ? AppColors.white.withValues(alpha: 0.8)
        : colorScheme.onSurfaceVariant;
    final borderColor = selected
        ? colorScheme.primary
        : (isDark ? AppColors.darkBorder : AppColors.lightBorder);

    return PressableScale(
      pressedScale: 0.96,
      enableHaptics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: borderColor),
          boxShadow: [
            if (selected)
              const BoxShadow(
                color: Color(0x220F2547),
                blurRadius: 12,
                offset: Offset(0, 4),
              )
            else if (!isDark)
              const BoxShadow(
                color: Color(0x0F0F2547),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          gradient: selected
                              ? null
                              : LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    accent.withValues(
                                        alpha: isDark ? 0.30 : 0.14),
                                    accent.withValues(
                                        alpha: isDark ? 0.16 : 0.06),
                                  ],
                                ),
                          color: selected
                              ? AppColors.white.withValues(alpha: 0.18)
                              : null,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusMd),
                          border: Border.all(
                            color: selected
                                ? AppColors.white.withValues(alpha: 0.22)
                                : accent.withValues(
                                    alpha: isDark ? 0.26 : 0.12),
                          ),
                        ),
                        child: Icon(
                          category.icon,
                          color: selected ? AppColors.white : iconColor,
                          size: 23,
                        ),
                      ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        transitionBuilder: (child, animation) =>
                            ScaleTransition(scale: animation, child: child),
                        child: Icon(
                          selected
                              ? Icons.check_circle_rounded
                              : Icons.arrow_outward_rounded,
                          key: ValueKey(selected),
                          size: 18,
                          color: selected
                              ? AppColors.white
                              : colorScheme.onSurfaceVariant
                                  .withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm + 2),
                  Text(
                    category.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: titleColor,
                      fontSize: 15,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    category.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: subtitleColor,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.white.withValues(alpha: 0.16)
                          : accent.withValues(alpha: isDark ? 0.22 : 0.09),
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusPill),
                    ),
                    child: Text(
                      '${category.formCount} forms',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: selected ? AppColors.white : iconColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet displaying common forms and required documents for a category.
Future<void> showServiceCategorySheet({
  required BuildContext context,
  required ServiceCategoryEntity category,
  VoidCallback? onStartRelatedWizard,
}) {
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;
  final isDark = theme.brightness == Brightness.dark;
  final iconColor = isDark
      ? Color.lerp(category.accentColor, Colors.white, 0.62)!
      : category.accentColor;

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
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: category.accentColor
                            .withValues(alpha: isDark ? 0.26 : 0.12),
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusMd),
                      ),
                      child: Icon(
                        category.icon,
                        color: iconColor,
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm + 2),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            category.title,
                            style: theme.textTheme.headlineSmall,
                          ),
                          Text(
                            category.subtitle,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Popular Forms', style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs + 2),
                for (final form in category.commonForms)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Icon(
                          Icons.description_outlined,
                          size: 18,
                          color: iconColor,
                        ),
                        const SizedBox(width: AppSpacing.xs + 2),
                        Expanded(
                          child: Text(form, style: theme.textTheme.bodyMedium),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
                Text('Key Documents Needed', style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs + 2),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: category.requiredDocuments.map((doc) {
                    return StatusBadge(
                      label: doc,
                      color: category.accentColor,
                      icon: Icons.check_circle_outline_rounded,
                    );
                  }).toList(),
                ),
                if (onStartRelatedWizard != null) ...[
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        onStartRelatedWizard();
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
