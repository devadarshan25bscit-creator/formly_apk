import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

enum OnboardingVisualType {
  discovery,
  requirements,
  guidance,
}

/// Crisp, vector-like Flutter UI mockups used on the 3 onboarding slides.
class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({
    super.key,
    required this.type,
  });

  final OnboardingVisualType type;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgGradient = isDark
        ? const [Color(0xFF10203A), Color(0xFF1A3156)]
        : const [AppColors.navyTint, Color(0xFFE4ECF7)];

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 264),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: bgGradient,
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : const Color(0xFFD6E1F0),
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft ambient circular backdrop
          Positioned(
            top: -18,
            right: -12,
            child: Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (isDark ? AppColors.navyBright : AppColors.navyPrimary)
                    .withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            bottom: -24,
            left: -18,
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (isDark ? AppColors.navyBright : AppColors.navyMedium)
                    .withValues(alpha: 0.07),
              ),
            ),
          ),
          switch (type) {
            OnboardingVisualType.discovery => const _DiscoveryMockup(),
            OnboardingVisualType.requirements => const _RequirementsMockup(),
            OnboardingVisualType.guidance => const _GuidanceMockup(),
          },
        ],
      ),
    );
  }
}

class _DiscoveryMockup extends StatelessWidget {
  const _DiscoveryMockup();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.darkCard : AppColors.white;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Mini search bar
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.search_rounded,
                  size: 17,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Search forms & wizards...',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          // Featured navy discovery card
          _MiniTemplateRow(
            icon: Icons.person_outline_rounded,
            title: 'Profile Setup',
            meta: '3 steps · 3 min',
            accent: AppColors.navyPrimary,
            highlighted: true,
          ),
          const SizedBox(height: 8),
          _MiniTemplateRow(
            icon: Icons.rate_review_outlined,
            title: 'Product Feedback',
            meta: '3 steps · 2 min',
            accent: AppColors.feedbackAccent,
            highlighted: false,
          ),
          const SizedBox(height: 8),
          _MiniTemplateRow(
            icon: Icons.poll_outlined,
            title: 'Community Survey',
            meta: '3 steps · 2 min',
            accent: AppColors.surveyAccent,
            highlighted: false,
          ),
        ],
      ),
    );
  }
}

class _MiniTemplateRow extends StatelessWidget {
  const _MiniTemplateRow({
    required this.icon,
    required this.title,
    required this.meta,
    required this.accent,
    required this.highlighted,
  });

  final IconData icon;
  final String title;
  final String meta;
  final Color accent;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bg = highlighted
        ? (isDark ? const Color(0xFF1E3A6D) : AppColors.navyPrimary)
        : (isDark ? AppColors.darkCard : AppColors.white);
    final fg = highlighted
        ? AppColors.white
        : theme.colorScheme.onSurface;
    final subFg = highlighted
        ? AppColors.white.withValues(alpha: 0.78)
        : theme.colorScheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: highlighted
            ? null
            : Border.all(color: theme.colorScheme.outlineVariant),
        boxShadow: highlighted
            ? const [
                BoxShadow(
                  color: Color(0x220F2547),
                  blurRadius: 14,
                  offset: Offset(0, 6),
                ),
              ]
            : const [],
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: highlighted
                  ? AppColors.white.withValues(alpha: 0.16)
                  : accent.withValues(alpha: isDark ? 0.25 : 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 17,
              color: highlighted
                  ? AppColors.white
                  : (isDark ? AppColors.navyBright : accent),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                ),
                Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10.5, color: subFg),
                ),
              ],
            ),
          ),
          Icon(
            Icons.arrow_forward_rounded,
            size: 16,
            color: highlighted
                ? AppColors.white
                : theme.colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

class _RequirementsMockup extends StatelessWidget {
  const _RequirementsMockup();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.darkCard : AppColors.white;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: colorScheme.outlineVariant),
          boxShadow: const [
            BoxShadow(
              color: Color(0x140F2547),
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(
                    Icons.assignment_turned_in_outlined,
                    size: 17,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Required Details',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const _RequirementRow(
              label: 'Full Name & Email',
              tag: 'Required',
              done: true,
            ),
            const SizedBox(height: 10),
            const _RequirementRow(
              label: 'Role & Experience',
              tag: 'Required',
              done: true,
            ),
            const SizedBox(height: 10),
            const _RequirementRow(
              label: 'Date of Birth',
              tag: 'Optional',
              done: false,
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.verified_outlined,
                    size: 15,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'All checks validated automatically',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequirementRow extends StatelessWidget {
  const _RequirementRow({
    required this.label,
    required this.tag,
    required this.done,
  });

  final String label;
  final String tag;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done
                ? colorScheme.primary
                : colorScheme.surfaceContainerHighest,
          ),
          child: Icon(
            done ? Icons.check_rounded : Icons.remove_rounded,
            size: 14,
            color: done ? colorScheme.onPrimary : colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: colorScheme.onSurface,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: done
                ? (isDark
                    ? const Color(0xFF1F3861)
                    : AppColors.navyTint)
                : colorScheme.surfaceContainer,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            tag,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: done ? colorScheme.primary : colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _GuidanceMockup extends StatelessWidget {
  const _GuidanceMockup();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.darkCard : AppColors.white;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: colorScheme.outlineVariant),
          boxShadow: const [
            BoxShadow(
              color: Color(0x140F2547),
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Step 2 of 3',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.primary,
                  ),
                ),
                Text(
                  '67% complete',
                  style: TextStyle(
                    fontSize: 11,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: 0.67,
                minHeight: 6,
                backgroundColor: colorScheme.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
              ),
            ),
            const SizedBox(height: 16),
            const _StepTimelineRow(
              number: '1',
              title: 'Personal Info',
              subtitle: 'Completed',
              state: _StepState.done,
              isLast: false,
            ),
            const _StepTimelineRow(
              number: '2',
              title: 'Preferences',
              subtitle: 'In progress — guided prompts',
              state: _StepState.active,
              isLast: false,
            ),
            const _StepTimelineRow(
              number: '3',
              title: 'Review & Submit',
              subtitle: 'Save offline to history',
              state: _StepState.upcoming,
              isLast: true,
            ),
          ],
        ),
      ),
    );
  }
}

enum _StepState { done, active, upcoming }

class _StepTimelineRow extends StatelessWidget {
  const _StepTimelineRow({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.state,
    required this.isLast,
  });

  final String number;
  final String title;
  final String subtitle;
  final _StepState state;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final circleColor = switch (state) {
      _StepState.done => AppColors.success,
      _StepState.active => colorScheme.primary,
      _StepState.upcoming => colorScheme.surfaceContainerHighest,
    };
    final circleFg = switch (state) {
      _StepState.done => AppColors.white,
      _StepState.active => colorScheme.onPrimary,
      _StepState.upcoming => colorScheme.onSurfaceVariant,
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: circleColor,
              ),
              child: Center(
                child: state == _StepState.done
                    ? Icon(Icons.check_rounded, size: 15, color: circleFg)
                    : Text(
                        number,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: circleFg,
                        ),
                      ),
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 22,
                color: state == _StepState.done
                    ? AppColors.success.withValues(alpha: 0.45)
                    : colorScheme.outlineVariant,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: state == _StepState.active
                        ? FontWeight.w700
                        : FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: state == _StepState.active
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
