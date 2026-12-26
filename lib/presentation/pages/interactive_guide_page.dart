import 'package:flutter/material.dart';

import '../../core/animations/success_animations.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/status_badge.dart';
import '../controllers/guide_progress_controller.dart';

/// Interactive step-by-step application guide with live progress indicator,
/// Next/Back controls, and persisted step-completion tracking.
class InteractiveGuidePage extends StatefulWidget {
  const InteractiveGuidePage({
    super.key,
    required this.guideId,
    required this.title,
    required this.categoryLabel,
    required this.steps,
    required this.progressController,
    this.tips = const [],
    this.accentColor = AppColors.navyPrimary,
    this.onStartWizard,
  });

  final String guideId;
  final String title;
  final String categoryLabel;
  final List<String> steps;
  final List<String> tips;
  final Color accentColor;
  final GuideProgressController progressController;
  final VoidCallback? onStartWizard;

  @override
  State<InteractiveGuidePage> createState() => _InteractiveGuidePageState();
}

class _InteractiveGuidePageState extends State<InteractiveGuidePage> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Jump automatically to the first incomplete step when resuming.
    final firstPending = _findFirstIncompleteStep();
    if (firstPending != null) {
      _currentIndex = firstPending;
    }
  }

  int? _findFirstIncompleteStep() {
    for (var i = 0; i < widget.steps.length; i++) {
      if (!widget.progressController.isStepCompleted(widget.guideId, i)) {
        return i;
      }
    }
    return null;
  }

  bool get _isLastStep => _currentIndex == widget.steps.length - 1;

  Future<void> _markAndNext() async {
    await widget.progressController
        .markStepCompleted(widget.guideId, _currentIndex);
    if (!mounted) return;

    if (!_isLastStep) {
      setState(() => _currentIndex++);
    } else {
      await showSuccessDialog(
        context: context,
        badgeLabel: 'GUIDE COMPLETE',
        title: 'All Steps Completed!',
        message:
            'You finished every step for "${widget.title}". You are ready to apply.',
        buttonLabel: 'Awesome!',
      );
    }
  }

  void _previous() {
    if (_currentIndex == 0) return;
    setState(() => _currentIndex--);
  }

  Future<void> _confirmReset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset guide progress?'),
        content: const Text(
          'This will clear all completed checkmarks for this guide.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await widget.progressController.resetGuide(widget.guideId);
      if (mounted) setState(() => _currentIndex = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final total = widget.steps.length;

    return ListenableBuilder(
      listenable: widget.progressController,
      builder: (context, _) {
        final doneCount =
            widget.progressController.completedCount(widget.guideId, total);
        final progress =
            widget.progressController.progressFor(widget.guideId, total);
        final percent = (progress * 100).round();
        final allComplete =
            widget.progressController.isGuideCompleted(widget.guideId, total);
        final isCurrentDone = widget.progressController
            .isStepCompleted(widget.guideId, _currentIndex);

        return Scaffold(
          appBar: AppBar(
            title: Text(widget.title),
            actions: [
              if (doneCount > 0)
                IconButton(
                  tooltip: 'Reset progress',
                  icon: const Icon(Icons.restart_alt_rounded),
                  onPressed: _confirmReset,
                ),
            ],
          ),
          body: Column(
            children: [
              // Sticky top progress tracker header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.xs,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: theme.cardTheme.color ?? colorScheme.surface,
                  border: Border(
                    bottom: BorderSide(color: colorScheme.outlineVariant),
                  ),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppConstants.maxWizardWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Step ${_currentIndex + 1} of $total',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: colorScheme.primary,
                              ),
                            ),
                            StatusBadge(
                              label: '$doneCount / $total done · $percent%',
                              color: allComplete
                                  ? AppColors.success
                                  : widget.accentColor,
                              icon: allComplete
                                  ? Icons.check_circle_rounded
                                  : Icons.track_changes_rounded,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        ClipRRect(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusPill),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0, end: progress),
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, _) =>
                                LinearProgressIndicator(
                              value: value,
                              minHeight: 7,
                              backgroundColor:
                                  colorScheme.surfaceContainerHighest,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                allComplete
                                    ? AppColors.success
                                    : colorScheme.primary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: List.generate(total, (index) {
                              final active = index == _currentIndex;
                              final done = widget.progressController
                                  .isStepCompleted(widget.guideId, index);
                              final bg = active
                                  ? colorScheme.primary
                                  : done
                                      ? AppColors.success
                                          .withValues(alpha: 0.16)
                                      : colorScheme.surfaceContainer;
                              final fg = active
                                  ? colorScheme.onPrimary
                                  : done
                                      ? AppColors.success
                                      : colorScheme.onSurfaceVariant;

                              return Padding(
                                padding: EdgeInsets.only(
                                  right: index == total - 1 ? 0 : 8,
                                ),
                                child: InkWell(
                                  onTap: () =>
                                      setState(() => _currentIndex = index),
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusPill,
                                  ),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: bg,
                                      borderRadius: BorderRadius.circular(
                                        AppSpacing.radiusPill,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (done)
                                          Icon(
                                            Icons.check_rounded,
                                            size: 14,
                                            color: fg,
                                          )
                                        else
                                          Text(
                                            '${index + 1}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: fg,
                                            ),
                                          ),
                                        const SizedBox(width: 5),
                                        Text(
                                          'Step ${index + 1}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: fg,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Main scrollable active step + full step tracker
              Expanded(
                child: SingleChildScrollView(
                  padding: AppSpacing.screenPadding,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppConstants.maxWizardWidth,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (allComplete) ...[
                            Container(
                              padding: AppSpacing.compactCardPadding,
                              decoration: BoxDecoration(
                                color: AppColors.success
                                    .withValues(alpha: isDark ? 0.22 : 0.12),
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusLg,
                                ),
                                border: Border.all(
                                  color: AppColors.success
                                      .withValues(alpha: 0.35),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.celebration_rounded,
                                    color: AppColors.success,
                                    size: 26,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Guide Completed!',
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                            color: AppColors.success,
                                          ),
                                        ),
                                        Text(
                                          'Every step is tracked complete. You are ready to submit.',
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                          ],

                          // Active Step Card
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            child: Card(
                              key: ValueKey('guide_step_$_currentIndex'),
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.xl),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 38,
                                          height: 38,
                                          decoration: BoxDecoration(
                                            color: isCurrentDone
                                                ? AppColors.success
                                                : colorScheme.primary,
                                            shape: BoxShape.circle,
                                          ),
                                          alignment: Alignment.center,
                                          child: isCurrentDone
                                              ? const Icon(
                                                  Icons.check_rounded,
                                                  color: AppColors.white,
                                                  size: 20,
                                                )
                                              : Text(
                                                  '${_currentIndex + 1}',
                                                  style: TextStyle(
                                                    color:
                                                        colorScheme.onPrimary,
                                                    fontWeight: FontWeight.w700,
                                                    fontSize: 16,
                                                  ),
                                                ),
                                        ),
                                        const SizedBox(width: AppSpacing.sm),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              StatusBadge(
                                                label: widget.categoryLabel,
                                                color: widget.accentColor,
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'Step ${_currentIndex + 1}',
                                                style: theme
                                                    .textTheme.titleLarge,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.lg),
                                    Text(
                                      widget.steps[_currentIndex],
                                      style:
                                          theme.textTheme.bodyLarge?.copyWith(
                                        fontSize: 16,
                                        height: 1.55,
                                      ),
                                    ),
                                    if (_currentIndex < widget.tips.length) ...[
                                      const SizedBox(height: AppSpacing.md),
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(
                                          AppSpacing.sm,
                                        ),
                                        decoration: BoxDecoration(
                                          color: colorScheme.primaryContainer
                                              .withValues(alpha: 0.55),
                                          borderRadius: BorderRadius.circular(
                                            AppSpacing.radiusMd,
                                          ),
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Icon(
                                              Icons.lightbulb_outline_rounded,
                                              size: 18,
                                              color: colorScheme.primary,
                                            ),
                                            const SizedBox(
                                              width: AppSpacing.xs,
                                            ),
                                            Expanded(
                                              child: Text(
                                                widget.tips[_currentIndex],
                                                style: theme.textTheme.bodySmall
                                                    ?.copyWith(
                                                  color: colorScheme.onSurface,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: AppSpacing.lg),
                                    InkWell(
                                      onTap: () {
                                        widget.progressController.toggleStep(
                                          widget.guideId,
                                          _currentIndex,
                                        );
                                      },
                                      borderRadius: BorderRadius.circular(
                                        AppSpacing.radiusMd,
                                      ),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.sm,
                                          vertical: AppSpacing.xs + 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isCurrentDone
                                              ? AppColors.success
                                                  .withValues(alpha: 0.12)
                                              : colorScheme.surfaceContainerLow,
                                          borderRadius: BorderRadius.circular(
                                            AppSpacing.radiusMd,
                                          ),
                                          border: Border.all(
                                            color: isCurrentDone
                                                ? AppColors.success
                                                : colorScheme.outlineVariant,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              isCurrentDone
                                                  ? Icons.check_box_rounded
                                                  : Icons
                                                      .check_box_outline_blank_rounded,
                                              color: isCurrentDone
                                                  ? AppColors.success
                                                  : colorScheme
                                                      .onSurfaceVariant,
                                            ),
                                            const SizedBox(
                                              width: AppSpacing.xs,
                                            ),
                                            Expanded(
                                              child: Text(
                                                isCurrentDone
                                                    ? 'Step marked complete'
                                                    : 'Mark this step as completed',
                                                style: theme
                                                    .textTheme.labelLarge
                                                    ?.copyWith(
                                                  color: isCurrentDone
                                                      ? AppColors.success
                                                      : colorScheme.onSurface,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),

                          // Complete Step Tracking Overview
                          Card(
                            child: Padding(
                              padding: AppSpacing.cardPadding,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'All Steps Tracker',
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  const Divider(height: 20),
                                  for (var i = 0; i < total; i++) ...[
                                    _TrackerRow(
                                      index: i,
                                      text: widget.steps[i],
                                      isActive: i == _currentIndex,
                                      isDone: widget.progressController
                                          .isStepCompleted(widget.guideId, i),
                                      onTap: () =>
                                          setState(() => _currentIndex = i),
                                      onToggle: () => widget.progressController
                                          .toggleStep(widget.guideId, i),
                                    ),
                                    if (i < total - 1)
                                      const SizedBox(height: AppSpacing.xs),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Sticky Bottom Navigation Bar
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: theme.cardTheme.color ?? colorScheme.surface,
                  border: Border(
                    top: BorderSide(color: colorScheme.outlineVariant),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppConstants.maxWizardWidth,
                      ),
                      child: Row(
                        children: [
                          if (_currentIndex > 0) ...[
                            OutlinedButton.icon(
                              onPressed: _previous,
                              icon: const Icon(
                                Icons.arrow_back_rounded,
                                size: 18,
                              ),
                              label: const Text('Back'),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                          ],
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: _isLastStep && allComplete
                                  ? (widget.onStartWizard ??
                                      () => Navigator.of(context).pop())
                                  : _markAndNext,
                              icon: Icon(
                                _isLastStep
                                    ? Icons.check_circle_outline_rounded
                                    : Icons.arrow_forward_rounded,
                                size: 18,
                              ),
                              label: Text(
                                _isLastStep
                                    ? (allComplete
                                        ? (widget.onStartWizard != null
                                            ? 'Start Guided Wizard'
                                            : 'Done')
                                        : 'Complete Guide')
                                    : 'Complete & Next',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TrackerRow extends StatelessWidget {
  const _TrackerRow({
    required this.index,
    required this.text,
    required this.isActive,
    required this.isDone,
    required this.onTap,
    required this.onToggle,
  });

  final int index;
  final String text;
  final bool isActive;
  final bool isDone;
  final VoidCallback onTap;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: isActive
              ? colorScheme.primaryContainer.withValues(alpha: 0.45)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        child: Row(
          children: [
            IconButton(
              tooltip: isDone ? 'Mark incomplete' : 'Mark complete',
              visualDensity: VisualDensity.compact,
              onPressed: onToggle,
              icon: Icon(
                isDone
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 21,
                color: isDone ? AppColors.success : colorScheme.outline,
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                '${index + 1}. $text',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  decoration: isDone ? TextDecoration.lineThrough : null,
                  color: isDone
                      ? colorScheme.onSurfaceVariant
                      : colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
