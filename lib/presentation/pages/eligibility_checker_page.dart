import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/datasources/directory_form_seed.dart';
import '../../domain/entities/directory_form_entity.dart';
import '../../domain/entities/eligibility_entity.dart';
import '../../domain/usecases/evaluate_eligibility.dart';
import '../controllers/document_checklist_controller.dart';
import '../controllers/guide_progress_controller.dart';
import 'form_detail_page.dart';

/// Interactive preliminary eligibility checker based on age, income, and residence.
class EligibilityCheckerPage extends StatefulWidget {
  const EligibilityCheckerPage({
    super.key,
    this.guideProgressController,
    this.checklistController,
    this.onStartTemplateId,
  });

  final GuideProgressController? guideProgressController;
  final DocumentChecklistController? checklistController;
  final ValueChanged<String>? onStartTemplateId;

  @override
  State<EligibilityCheckerPage> createState() => _EligibilityCheckerPageState();
}

class _EligibilityCheckerPageState extends State<EligibilityCheckerPage> {
  static const _evaluator = EvaluateEligibility();

  double _age = 22;
  IncomeBracket _income = IncomeBracket.from1LTo25L;
  ResidenceType _residence = ResidenceType.urban;
  bool _isLocalResident = true;
  bool _isStudent = true;

  List<EligibilityResultItem>? _results;

  void _runCheck() {
    final input = EligibilityInput(
      age: _age.round(),
      incomeBracket: _income,
      residenceType: _residence,
      isLocalResident: _isLocalResident,
      isStudent: _isStudent,
    );
    setState(() {
      _results = _evaluator(input);
    });
  }

  void _editAnswers() {
    setState(() => _results = null);
  }

  DirectoryFormEntity? _findForm(String id) {
    for (final form in DirectoryFormSeed.forms) {
      if (form.id == id) return form;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Eligibility Checker'),
        actions: [
          if (_results != null)
            TextButton(
              onPressed: _editAnswers,
              child: const Text('Edit'),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.screenPadding,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.maxWizardWidth,
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              child: _results == null
                  ? _buildQuestionnaire(theme, colorScheme)
                  : _buildResults(theme, colorScheme, _results!),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionnaire(ThemeData theme, ColorScheme colorScheme) {
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      key: const ValueKey('eligibility_form'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header banner
        Container(
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? const [Color(0xFF0F213B), Color(0xFF1A365D)]
                  : const [AppColors.navyDeep, AppColors.navyMedium],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : Colors.transparent,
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
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: const Icon(
                      Icons.verified_outlined,
                      color: AppColors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Quick Eligibility Check',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Answer 3 quick questions about age, income, and residence for instant preliminary matches.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.white.withValues(alpha: 0.86),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // 1. Age
        Card(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('1. What is your age?',
                        style: theme.textTheme.titleMedium),
                    StatusBadge(
                      label: '${_age.round()} yrs',
                      color: colorScheme.primary,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Slider(
                  min: 10,
                  max: 85,
                  divisions: 75,
                  value: _age,
                  label: '${_age.round()} yrs',
                  onChanged: (value) => setState(() => _age = value),
                ),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final preset in const [
                      ('Under 18', 16.0),
                      ('18–25', 22.0),
                      ('26–40', 32.0),
                      ('41–59', 48.0),
                      ('60+', 64.0),
                    ])
                      ChoiceChip(
                        label: Text(preset.$1),
                        selected: _age.round() == preset.$2.round(),
                        onSelected: (_) => setState(() => _age = preset.$2),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // 2. Annual Family Income
        Card(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '2. Annual family income',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Select the bracket that best matches your household.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: IncomeBracket.values.map((bracket) {
                    return ChoiceChip(
                      label: Text(bracket.displayName),
                      selected: _income == bracket,
                      onSelected: (_) => setState(() => _income = bracket),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // 3. Residence & Quick Context
        Card(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '3. Residence details',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<ResidenceType>(
                    segments: ResidenceType.values
                        .map(
                          (type) => ButtonSegment(
                            value: type,
                            label: Text(type.displayName),
                          ),
                        )
                        .toList(),
                    selected: {_residence},
                    onSelectionChanged: (selection) {
                      setState(() => _residence = selection.first);
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Local resident (3+ years)'),
                  subtitle: const Text('Helps match domicile & state certificates'),
                  value: _isLocalResident,
                  onChanged: (value) =>
                      setState(() => _isLocalResident = value),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Currently enrolled student'),
                  subtitle: const Text('Checks scholarship & education forms'),
                  value: _isStudent,
                  onChanged: (value) => setState(() => _isStudent = value),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        FilledButton.icon(
          onPressed: _runCheck,
          icon: const Icon(Icons.auto_awesome_rounded, size: 19),
          label: const Text('Check Eligibility'),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Preliminary guidance only — always confirm official criteria before applying.',
          textAlign: TextAlign.center,
          style: theme.textTheme.labelSmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildResults(
    ThemeData theme,
    ColorScheme colorScheme,
    List<EligibilityResultItem> results,
  ) {
    final isDark = theme.brightness == Brightness.dark;
    final eligibleCount = results
        .where((r) => r.status == EligibilityMatchStatus.eligible)
        .length;
    final likelyCount = results
        .where((r) => r.status == EligibilityMatchStatus.likely)
        .length;

    return Column(
      key: const ValueKey('eligibility_results'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Preliminary Summary Banner
        Container(
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? const [Color(0xFF0F213B), Color(0xFF1A365D)]
                  : const [AppColors.navyDeep, AppColors.navyMedium],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : Colors.transparent,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Preliminary Results',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: AppColors.white,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Age ${_age.round()} · ${_income.displayName} · ${_residence.displayName}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.white.withValues(alpha: 0.85),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  _ResultStat(
                    value: '$eligibleCount',
                    label: 'Eligible',
                    color: const Color(0xFF4ADE80),
                  ),
                  _ResultStat(
                    value: '$likelyCount',
                    label: 'Check Criteria',
                    color: const Color(0xFFFBBF24),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Card(
          color: colorScheme.primaryContainer.withValues(alpha: 0.5),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    'These are preliminary results based on your answers. Verify exact rules on the official portal link inside each form.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        for (var i = 0; i < results.length; i++) ...[
          _ResultCard(
            item: results[i],
            onTap: () {
              final form = _findForm(results[i].directoryFormId);
              if (form == null) return;
              Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => FormDetailPage(
                    form: form,
                    guideProgressController: widget.guideProgressController,
                    checklistController: widget.checklistController,
                    onStartWizard: widget.onStartTemplateId != null
                        ? () => widget.onStartTemplateId!(form.linkedTemplateId)
                        : null,
                  ),
                ),
              );
            },
          ),
          if (i < results.length - 1) const SizedBox(height: AppSpacing.sm),
        ],
        const SizedBox(height: AppSpacing.lg),
        OutlinedButton.icon(
          onPressed: _editAnswers,
          icon: const Icon(Icons.replay_rounded, size: 18),
          label: const Text('Update Answers & Recheck'),
        ),
      ],
    );
  }
}

class _ResultStat extends StatelessWidget {
  const _ResultStat({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 7),
          Text(
            '$value $label',
            style: const TextStyle(
              color: AppColors.white,
              fontWeight: FontWeight.w600,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.item,
    required this.onTap,
  });

  final EligibilityResultItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final (badgeColor, icon) = switch (item.status) {
      EligibilityMatchStatus.eligible => (
          AppColors.success,
          Icons.check_circle_rounded,
        ),
      EligibilityMatchStatus.likely => (
          AppColors.warning,
          Icons.help_outline_rounded,
        ),
      EligibilityMatchStatus.notMatched => (
          colorScheme.outline,
          Icons.remove_circle_outline_rounded,
        ),
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: AppSpacing.compactCardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.title,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  StatusBadge(
                    label: item.status.displayName,
                    color: badgeColor,
                    icon: icon,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                item.categoryLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                item.reason,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'View form details',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 15,
                    color: colorScheme.primary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
