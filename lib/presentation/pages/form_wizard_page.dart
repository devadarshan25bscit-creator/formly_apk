import 'package:flutter/material.dart';

import '../../core/animations/app_page_transitions.dart';
import '../../core/animations/interactive_animations.dart';
import '../../core/animations/loading_effects.dart';
import '../../core/animations/success_animations.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_spacing.dart';
import '../../domain/entities/form_submission_entity.dart';
import '../../domain/entities/form_template_entity.dart';
import '../controllers/form_wizard_controller.dart';
import '../widgets/category_style.dart';
import '../widgets/dynamic_field_input.dart';
import '../widgets/step_progress_header.dart';
import '../widgets/wizard_review_step.dart';

/// Interactive multi-step form wizard with validation and review step.
class FormWizardPage extends StatefulWidget {
  const FormWizardPage({
    super.key,
    required this.template,
    required this.onSubmit,
  });

  final FormTemplateEntity template;
  final Future<void> Function(FormSubmissionEntity submission) onSubmit;

  @override
  State<FormWizardPage> createState() => _FormWizardPageState();
}

class _FormWizardPageState extends State<FormWizardPage> {
  late final FormWizardController _controller;
  bool _isForward = true;

  @override
  void initState() {
    super.initState();
    _controller = FormWizardController(template: widget.template);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<bool> _confirmDiscard() async {
    if (!_controller.hasUnsavedChanges) return true;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard draft?'),
        content: const Text(
          'You have unsaved responses in this wizard. Leaving now will clear them.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _handleSubmit() async {
    final submission = _controller.buildSubmission();
    if (submission == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete all required fields before submitting.'),
        ),
      );
      return;
    }

    _controller.setSubmitting(true);
    try {
      await widget.onSubmit(submission);
      if (!mounted) return;
      await showSuccessDialog(
        context: context,
        badgeLabel: 'SUBMITTED',
        title: 'Form Saved Successfully!',
        message:
            'Your "${submission.templateTitle}" response is safely stored in History.',
        buttonLabel: 'View History',
      );
      if (!mounted) return;
      Navigator.of(context).pop(submission);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save submission: $error')),
      );
    } finally {
      _controller.setSubmitting(false);
    }
  }

  void _handleContinue() {
    setState(() => _isForward = true);
    final moved = _controller.nextStep();
    if (!moved && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fix the highlighted fields to continue.'),
        ),
      );
    }
  }

  void _handleBack() {
    setState(() => _isForward = false);
    _controller.previousStep();
  }

  @override
  Widget build(BuildContext context) {
    final baseAccent = CategoryStyle.colorFor(widget.template.category);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? Theme.of(context).colorScheme.primary : baseAccent;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final discard = await _confirmDiscard();
        if (discard && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final stepTitles = [
            ...widget.template.steps.map((step) => step.title),
            'Review',
          ];

          return Scaffold(
            appBar: AppBar(
              title: Text(widget.template.title),
              leading: IconButton(
                tooltip: 'Close wizard',
                icon: const Icon(Icons.close_rounded),
                onPressed: () async {
                  final discard = await _confirmDiscard();
                  if (discard && context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
              ),
            ),
            body: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: Theme.of(context)
                            .colorScheme
                            .outlineVariant
                            .withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppConstants.maxWizardWidth,
                      ),
                      child: StepProgressHeader(
                        stepTitles: stepTitles,
                        currentIndex: _controller.currentStepIndex,
                        accentColor: accent,
                        allowJumpAhead: _controller.isReviewStep,
                        onStepTap: _controller.jumpToStep,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.xl,
                      AppSpacing.lg,
                      AppSpacing.xl + AppSpacing.xxs,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppConstants.maxWizardWidth,
                        ),
                        child: DirectionalStepSwitcher(
                          isForward: _isForward,
                          child: _controller.isReviewStep
                              ? KeyedSubtree(
                                  key: const ValueKey('review_step'),
                                  child: WizardReviewStep(
                                    template: widget.template,
                                    answers: _controller.answers,
                                    accentColor: accent,
                                    onEditStep: (index) {
                                      setState(() {
                                        _isForward =
                                            index >= _controller.currentStepIndex;
                                      });
                                      _controller.jumpToStep(index);
                                    },
                                  ),
                                )
                              : _StepFormContent(
                                  key: ValueKey(
                                    'step_${_controller.currentStepIndex}',
                                  ),
                                  controller: _controller,
                                  accentColor: accent,
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
                _WizardBottomBar(
                  isFirstStep: _controller.isFirstStep,
                  isReviewStep: _controller.isReviewStep,
                  isSubmitting: _controller.isSubmitting,
                  accentColor: accent,
                  onBack: _handleBack,
                  onContinue: _handleContinue,
                  onSubmit: _handleSubmit,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StepFormContent extends StatelessWidget {
  const _StepFormContent({
    super.key,
    required this.controller,
    required this.accentColor,
  });

  final FormWizardController controller;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final step = controller.currentStep!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(step.title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text(
              step.description,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            for (var i = 0; i < step.fields.length; i++) ...[
              DynamicFieldInput(
                field: step.fields[i],
                value: controller.valueFor(step.fields[i].id),
                errorText: controller.errorFor(step.fields[i].id),
                accentColor: accentColor,
                onChanged: (value) =>
                    controller.updateAnswer(step.fields[i], value),
                onToggleOption: (option) =>
                    controller.toggleCheckboxOption(step.fields[i], option),
              ),
              if (i < step.fields.length - 1) const SizedBox(height: 22),
            ],
          ],
        ),
      ),
    );
  }
}

class _WizardBottomBar extends StatelessWidget {
  const _WizardBottomBar({
    required this.isFirstStep,
    required this.isReviewStep,
    required this.isSubmitting,
    required this.accentColor,
    required this.onBack,
    required this.onContinue,
    required this.onSubmit,
  });

  final bool isFirstStep;
  final bool isReviewStep;
  final bool isSubmitting;
  final Color accentColor;
  final VoidCallback onBack;
  final VoidCallback onContinue;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.65),
          ),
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
                if (!isFirstStep) ...[
                  OutlinedButton.icon(
                    onPressed: isSubmitting ? null : onBack,
                    icon: const Icon(Icons.arrow_back_rounded, size: 18),
                    label: const Text('Back'),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: PressableScale(
                    pressedScale: 0.96,
                    enableHaptics: true,
                    enabled: !isSubmitting,
                    child: FilledButton.icon(
                      onPressed: isSubmitting
                          ? null
                          : (isReviewStep ? onSubmit : onContinue),
                      style: Theme.of(context).brightness == Brightness.dark
                          ? FilledButton.styleFrom(
                              backgroundColor: colorScheme.primary,
                              foregroundColor: colorScheme.onPrimary,
                            )
                          : FilledButton.styleFrom(
                              backgroundColor: accentColor,
                              foregroundColor: Colors.white,
                            ),
                      icon: isSubmitting
                          ? const FormlyButtonSpinner()
                          : Icon(
                              isReviewStep
                                  ? Icons.check_circle_outline_rounded
                                  : Icons.arrow_forward_rounded,
                              size: 18,
                            ),
                      label: Text(
                        isSubmitting
                            ? 'Saving...'
                            : (isReviewStep ? 'Submit Form' : 'Continue'),
                      ),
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
