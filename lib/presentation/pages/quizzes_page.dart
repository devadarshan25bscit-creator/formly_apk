import 'package:flutter/material.dart';

import '../../core/animations/interactive_animations.dart';
import '../../core/animations/success_animations.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/datasources/quiz_seed.dart';
import '../../domain/entities/quiz_entity.dart';
import '../controllers/quiz_score_controller.dart';

/// Hub displaying Formly practice MCQ quizzes and persisted score summary.
class QuizzesPage extends StatelessWidget {
  const QuizzesPage({
    super.key,
    required this.scoreController,
  });

  final QuizScoreController scoreController;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ListenableBuilder(
      listenable: scoreController,
      builder: (context, _) {
        const quizzes = QuizSeed.quizzes;
        final passed = scoreController.quizzesPassedCount;
        final attempts = scoreController.totalAttempts;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Practice Quizzes'),
          ),
          body: SingleChildScrollView(
            padding: AppSpacing.screenPadding,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppConstants.maxContentWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Summary banner
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isDark
                              ? const [Color(0xFF0F213B), Color(0xFF1A365D)]
                              : const [AppColors.navyDeep, AppColors.navyMedium],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusXl),
                        border: Border.all(
                          color: isDark
                              ? AppColors.darkBorder
                              : Colors.transparent,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.white.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusMd,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.quiz_outlined,
                                  color: AppColors.white,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  'Test Your Form Readiness',
                                  style:
                                      theme.textTheme.headlineSmall?.copyWith(
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Quick MCQs with instant feedback, clear explanations, and saved best scores.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.white.withValues(alpha: 0.86),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            children: [
                              _SummaryPill(
                                value: '${quizzes.length}',
                                label: 'Quizzes',
                              ),
                              _SummaryPill(
                                value: '$passed / ${quizzes.length}',
                                label: 'Passed',
                              ),
                              _SummaryPill(
                                value: '$attempts',
                                label: 'Attempts',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    for (var i = 0; i < quizzes.length; i++) ...[
                      _QuizCard(
                        quiz: quizzes[i],
                        record: scoreController.recordFor(quizzes[i].id),
                        onStart: () {
                          Navigator.of(context).push<void>(
                            MaterialPageRoute(
                              builder: (_) => QuizPlayerPage(
                                quiz: quizzes[i],
                                scoreController: scoreController,
                              ),
                            ),
                          );
                        },
                      ),
                      if (i < quizzes.length - 1)
                        const SizedBox(height: AppSpacing.sm + 2),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Text(
        '$value $label',
        style: const TextStyle(
          color: AppColors.white,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _QuizCard extends StatelessWidget {
  const _QuizCard({
    required this.quiz,
    required this.record,
    required this.onStart,
  });

  final QuizEntity quiz;
  final QuizRecord? record;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final accent = isDark
        ? Color.lerp(quiz.accentColor, Colors.white, 0.62)!
        : quiz.accentColor;

    return Card(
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
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: quiz.accentColor
                          .withValues(alpha: isDark ? 0.28 : 0.1),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Icon(quiz.icon, color: accent, size: 22),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            StatusBadge(
                              label: quiz.categoryLabel,
                              color: quiz.accentColor,
                            ),
                            if (record != null)
                              StatusBadge(
                                label:
                                    'Best: ${record!.bestScore}/${record!.totalQuestions}',
                                color: record!.bestPercent >= 60
                                    ? AppColors.success
                                    : AppColors.warning,
                                icon: Icons.emoji_events_outlined,
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(quiz.title, style: theme.textTheme.titleMedium),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs + 2),
              Text(
                quiz.subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '${quiz.totalQuestions} questions · ~${quiz.estimatedMinutes} min${record != null ? ' · ${record!.attempts} attempt${record!.attempts == 1 ? '' : 's'}' : ''}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: onStart,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                      ),
                      icon: Icon(
                        record == null
                            ? Icons.play_arrow_rounded
                            : Icons.replay_rounded,
                        size: 18,
                      ),
                      label: Text(record == null ? 'Start Quiz' : 'Retry Quiz'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Interactive MCQ player with instant feedback, explanations, score summary, and retry.
class QuizPlayerPage extends StatefulWidget {
  const QuizPlayerPage({
    super.key,
    required this.quiz,
    required this.scoreController,
  });

  final QuizEntity quiz;
  final QuizScoreController scoreController;

  @override
  State<QuizPlayerPage> createState() => _QuizPlayerPageState();
}

class _QuizPlayerPageState extends State<QuizPlayerPage> {
  int _currentIndex = 0;
  int _score = 0;
  int? _selectedOption;
  final Map<int, int> _chosenAnswers = {};
  bool _finished = false;
  bool _isNewBest = false;

  QuizQuestionEntity get _question => widget.quiz.questions[_currentIndex];
  bool get _hasAnswered => _selectedOption != null;
  bool get _isLastQuestion => _currentIndex == widget.quiz.totalQuestions - 1;

  void _selectOption(int index) {
    if (_hasAnswered) return;
    setState(() {
      _selectedOption = index;
      _chosenAnswers[_currentIndex] = index;
      if (index == _question.correctIndex) {
        _score++;
      }
    });
  }

  Future<void> _next() async {
    if (!_isLastQuestion) {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
      });
      return;
    }

    final isBest = await widget.scoreController.saveAttempt(
      quizId: widget.quiz.id,
      score: _score,
      totalQuestions: widget.quiz.totalQuestions,
    );
    if (!mounted) return;
    setState(() {
      _finished = true;
      _isNewBest = isBest;
    });
  }

  void _retry() {
    setState(() {
      _currentIndex = 0;
      _score = 0;
      _selectedOption = null;
      _chosenAnswers.clear();
      _finished = false;
      _isNewBest = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final total = widget.quiz.totalQuestions;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.quiz.title),
      ),
      body: _finished
          ? _buildResults(theme, colorScheme)
          : _buildQuestionView(theme, colorScheme, total),
    );
  }

  Widget _buildQuestionView(
    ThemeData theme,
    ColorScheme colorScheme,
    int total,
  ) {
    final isDark = theme.brightness == Brightness.dark;
    final progress = (_currentIndex + (_hasAnswered ? 1 : 0)) / total;
    final isCorrect = _selectedOption == _question.correctIndex;
    const letters = ['A', 'B', 'C', 'D'];

    return Column(
      children: [
        // Sticky progress header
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
                        'Question ${_currentIndex + 1} of $total',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colorScheme.primary,
                        ),
                      ),
                      StatusBadge(
                        label: 'Score: $_score',
                        color: AppColors.success,
                        icon: Icons.star_rounded,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: progress),
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) => LinearProgressIndicator(
                        value: value,
                        minHeight: 7,
                        backgroundColor: colorScheme.surfaceContainerHighest,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(colorScheme.primary),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Question & options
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
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Text(
                          _question.question,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontSize: 18,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    for (var i = 0; i < _question.options.length; i++) ...[
                      _OptionTile(
                        letter: letters[i],
                        label: _question.options[i],
                        state: !_hasAnswered
                            ? _OptionState.neutral
                            : i == _question.correctIndex
                                ? _OptionState.correct
                                : i == _selectedOption
                                    ? _OptionState.wrong
                                    : _OptionState.dimmed,
                        onTap: () => _selectOption(i),
                      ),
                      if (i < _question.options.length - 1)
                        const SizedBox(height: AppSpacing.xs + 2),
                    ],

                    // Instant feedback & explanation box
                    AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      child: _hasAnswered
                          ? Padding(
                              padding:
                                  const EdgeInsets.only(top: AppSpacing.md),
                              child: Container(
                                padding: AppSpacing.compactCardPadding,
                                decoration: BoxDecoration(
                                  color: (isCorrect
                                          ? AppColors.success
                                          : AppColors.error)
                                      .withValues(alpha: isDark ? 0.2 : 0.09),
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusLg,
                                  ),
                                  border: Border.all(
                                    color: (isCorrect
                                            ? AppColors.success
                                            : AppColors.error)
                                        .withValues(alpha: 0.35),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      isCorrect
                                          ? Icons.check_circle_rounded
                                          : Icons.info_outline_rounded,
                                      color: isCorrect
                                          ? AppColors.success
                                          : AppColors.error,
                                      size: 22,
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            isCorrect
                                                ? 'Correct!'
                                                : 'Not quite — check the explanation',
                                            style: theme.textTheme.labelLarge
                                                ?.copyWith(
                                              color: isCorrect
                                                  ? AppColors.success
                                                  : AppColors.error,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            _question.explanation,
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                              color: colorScheme.onSurface,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Bottom CTA
        if (_hasAnswered)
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
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _next,
                      icon: Icon(
                        _isLastQuestion
                            ? Icons.emoji_events_outlined
                            : Icons.arrow_forward_rounded,
                        size: 18,
                      ),
                      label: Text(
                        _isLastQuestion ? 'View Results' : 'Next Question',
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildResults(ThemeData theme, ColorScheme colorScheme) {
    final total = widget.quiz.totalQuestions;
    final percent = ((_score / total) * 100).round();
    final passed = percent >= 60;
    final record = widget.scoreController.recordFor(widget.quiz.id);

    final message = switch (percent) {
      100 => 'Perfect Score — Form Master!',
      >= 80 => 'Great job! You are ready to apply.',
      >= 60 => 'Solid score! Review the tips below.',
      _ => 'Keep practicing — try again to boost your score.',
    };

    return SingleChildScrollView(
      padding: AppSpacing.screenPadding,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppConstants.maxWizardWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.navyDeep, AppColors.navyMedium],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                ),
                child: Column(
                  children: [
                    AnimatedSuccessBadge(
                      size: 86,
                      color: passed ? AppColors.success : AppColors.warning,
                      icon: passed
                          ? Icons.emoji_events_rounded
                          : Icons.school_rounded,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    if (_isNewBest) ...[
                      const StatusBadge(
                        label: 'NEW BEST SCORE',
                        color: Color(0xFFFBBF24),
                        icon: Icons.emoji_events_rounded,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    AnimatedCounterText(
                      value: _score,
                      suffix: ' / $total',
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$percent% accuracy · ${passed ? 'Passed' : 'Needs Review'}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: passed
                            ? const Color(0xFF4ADE80)
                            : const Color(0xFFFBBF24),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.white.withValues(alpha: 0.86),
                      ),
                    ),
                    if (record != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Best: ${record.bestScore}/$total · Attempts: ${record.attempts}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.white.withValues(alpha: 0.78),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_rounded, size: 18),
                      label: const Text('All Quizzes'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _retry,
                      icon: const Icon(Icons.replay_rounded, size: 18),
                      label: const Text('Retry Quiz'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              Text('Answer Review', style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              for (var i = 0; i < total; i++) ...[
                _ReviewCard(
                  index: i + 1,
                  question: widget.quiz.questions[i],
                  chosenIndex: _chosenAnswers[i],
                ),
                if (i < total - 1) const SizedBox(height: AppSpacing.sm),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

enum _OptionState { neutral, correct, wrong, dimmed }

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.letter,
    required this.label,
    required this.state,
    required this.onTap,
  });

  final String letter;
  final String label;
  final _OptionState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final (bg, border, badgeBg, badgeFg, trailingIcon) = switch (state) {
      _OptionState.neutral => (
          theme.cardTheme.color ?? colorScheme.surface,
          colorScheme.outlineVariant,
          colorScheme.primaryContainer,
          colorScheme.primary,
          null,
        ),
      _OptionState.correct => (
          AppColors.success.withValues(alpha: isDark ? 0.22 : 0.1),
          AppColors.success,
          AppColors.success,
          AppColors.white,
          Icons.check_circle_rounded,
        ),
      _OptionState.wrong => (
          AppColors.error.withValues(alpha: isDark ? 0.22 : 0.1),
          AppColors.error,
          AppColors.error,
          AppColors.white,
          Icons.cancel_rounded,
        ),
      _OptionState.dimmed => (
          (theme.cardTheme.color ?? colorScheme.surface)
              .withValues(alpha: 0.65),
          colorScheme.outlineVariant.withValues(alpha: 0.5),
          colorScheme.surfaceContainer,
          colorScheme.onSurfaceVariant,
          null,
        ),
    };

    return PressableScale(
      pressedScale: 0.98,
      enableHaptics: true,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 14,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(
              color: border,
              width: (state == _OptionState.correct ||
                      state == _OptionState.wrong)
                  ? 1.6
                  : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: badgeBg,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  letter,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: badgeFg,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: state == _OptionState.dimmed
                        ? colorScheme.onSurfaceVariant
                        : colorScheme.onSurface,
                  ),
                ),
              ),
              if (trailingIcon != null)
                Icon(
                  trailingIcon,
                  color: state == _OptionState.correct
                      ? AppColors.success
                      : AppColors.error,
                  size: 21,
                ),
            ],
          ),
        ),
      ),
    ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.index,
    required this.question,
    required this.chosenIndex,
  });

  final int index;
  final QuizQuestionEntity question;
  final int? chosenIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCorrect = chosenIndex == question.correctIndex;

    return Card(
      child: Padding(
        padding: AppSpacing.compactCardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
                  color: isCorrect ? AppColors.success : AppColors.error,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    '$index. ${question.question}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Answer: ${question.options[question.correctIndex]}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.success,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              question.explanation,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
