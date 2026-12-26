import 'package:flutter/material.dart';

/// Displays animated linear progress and clickable step pills for a wizard.
class StepProgressHeader extends StatelessWidget {
  const StepProgressHeader({
    super.key,
    required this.stepTitles,
    required this.currentIndex,
    required this.accentColor,
    required this.onStepTap,
    required this.allowJumpAhead,
  });

  final List<String> stepTitles;
  final int currentIndex;
  final Color accentColor;
  final ValueChanged<int> onStepTap;
  final bool allowJumpAhead;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final total = stepTitles.length;
    final progress = (currentIndex + 1) / total;
    final percent = (progress * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 2,
            children: [
              Text(
                'Step ${currentIndex + 1} of $total',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: accentColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '$percent% complete',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: progress),
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return LinearProgressIndicator(
                value: value,
                minHeight: 7,
                backgroundColor: colorScheme.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(accentColor),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(total, (index) {
              final isActive = index == currentIndex;
              final isCompleted = index < currentIndex;
              final canTap = isCompleted || allowJumpAhead;

              return Padding(
                padding: EdgeInsets.only(right: index == total - 1 ? 0 : 8),
                child: InkWell(
                  onTap: canTap ? () => onStepTap(index) : null,
                  borderRadius: BorderRadius.circular(999),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 40),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                    decoration: BoxDecoration(
                      color: isActive
                          ? accentColor
                          : isCompleted
                              ? accentColor.withValues(alpha: 0.14)
                              : colorScheme.surfaceContainerHighest
                                  .withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isCompleted)
                          Icon(
                            Icons.check_rounded,
                            size: 14,
                            color: accentColor,
                          )
                        else
                          Text(
                            '${index + 1}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isActive
                                  ? colorScheme.onPrimary
                                  : colorScheme.onSurfaceVariant,
                            ),
                          ),
                        const SizedBox(width: 6),
                        Text(
                          stepTitles[index],
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: isActive
                                ? colorScheme.onPrimary
                                : isCompleted
                                    ? accentColor
                                    : colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}
