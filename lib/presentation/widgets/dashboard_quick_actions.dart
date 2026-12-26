import 'package:flutter/material.dart';

import '../../core/animations/interactive_animations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/responsive_layout.dart';

class QuickActionItem {
  const QuickActionItem({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
}

/// Compact 4-tile quick action strip for jumping straight into key workflows.
class DashboardQuickActions extends StatelessWidget {
  const DashboardQuickActions({
    super.key,
    required this.actions,
  });

  final List<QuickActionItem> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = ResponsiveLayout.textScaleOf(context);
        final isWide = constraints.maxWidth >= 560 && textScale < 1.5;
        final crossAxisCount = isWide
            ? actions.length
            : (constraints.maxWidth < 300 ||
                    (textScale >= 1.75 && constraints.maxWidth < 400))
                ? 1
                : 2;
        final totalSpacing = AppSpacing.sm * (crossAxisCount - 1);
        final itemWidth = (constraints.maxWidth - totalSpacing) / crossAxisCount;

        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: List.generate(actions.length, (index) {
            final action = actions[index];
            return SizedBox(
              width: itemWidth,
              child: AnimatedCardEntrance(
                index: index,
                slideOffset: 0.06,
                child: PressableScale(
                  pressedScale: 0.94,
                  enableHaptics: true,
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: action.onTap,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.md,
                        ),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 74),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? colorScheme.primaryContainer
                                      : AppColors.navyTint,
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusMd,
                                  ),
                                ),
                                child: Icon(
                                  action.icon,
                                  color: colorScheme.primary,
                                  size: 21,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs + 2),
                              Text(
                                action.label,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
