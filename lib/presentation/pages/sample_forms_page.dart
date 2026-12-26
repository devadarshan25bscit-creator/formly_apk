import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/datasources/sample_form_seed.dart';
import '../../domain/entities/sample_form_entity.dart';

/// Hub displaying annotated sample application forms filterable by category.
class SampleFormsPage extends StatefulWidget {
  const SampleFormsPage({super.key});

  @override
  State<SampleFormsPage> createState() => _SampleFormsPageState();
}

class _SampleFormsPageState extends State<SampleFormsPage> {
  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final categories = <String>{
      'All',
      for (final s in SampleFormSeed.samples) s.categoryLabel,
    }.toList();

    final visible = _selectedCategory == 'All'
        ? SampleFormSeed.samples
        : SampleFormSeed.samples
            .where((s) => s.categoryLabel == _selectedCategory)
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sample Forms'),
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
                const SectionHeader(
                  title: 'Annotated Sample Forms',
                  subtitle:
                      'Learn each field with plain explanations, valid examples, and mistakes to avoid.',
                ),
                const SizedBox(height: AppSpacing.md),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: categories.map((category) {
                      return Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.xs),
                        child: FilterChip(
                          label: Text(category),
                          selected: _selectedCategory == category,
                          onSelected: (_) {
                            setState(() => _selectedCategory = category);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 680;
                    if (!isWide) {
                      return Column(
                        children: [
                          for (var i = 0; i < visible.length; i++) ...[
                            _SampleSummaryCard(
                              sample: visible[i],
                              onTap: () => _openDetail(visible[i]),
                            ),
                            if (i < visible.length - 1)
                              const SizedBox(height: AppSpacing.sm + 2),
                          ],
                        ],
                      );
                    }

                    final cardWidth =
                        (constraints.maxWidth - AppSpacing.md) / 2;
                    return Wrap(
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.md,
                      children: visible.map((sample) {
                        return SizedBox(
                          width: cardWidth,
                          child: _SampleSummaryCard(
                            sample: sample,
                            onTap: () => _openDetail(sample),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                Center(
                  child: Text(
                    'All values shown are fictional examples for guidance only.',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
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

  void _openDetail(SampleFormEntity sample) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => SampleFormDetailPage(sample: sample),
      ),
    );
  }
}

class _SampleSummaryCard extends StatelessWidget {
  const _SampleSummaryCard({
    required this.sample,
    required this.onTap,
  });

  final SampleFormEntity sample;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final accent = isDark
        ? Color.lerp(sample.accentColor, Colors.white, 0.62)!
        : sample.accentColor;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: sample.accentColor
                          .withValues(alpha: isDark ? 0.28 : 0.1),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Icon(sample.icon, color: accent, size: 22),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StatusBadge(
                          label: sample.categoryLabel,
                          color: sample.accentColor,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          sample.title,
                          style: theme.textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                sample.summary,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusBadge(
                      label: '${sample.fieldCount} sample fields',
                      color: colorScheme.primary,
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'View sample',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colorScheme.primary,
                            fontSize: 13,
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
    );
  }
}

/// Detailed view rendering every field of a sample form with explanation,
/// correct example, and common mistake warnings.
class SampleFormDetailPage extends StatefulWidget {
  const SampleFormDetailPage({
    super.key,
    required this.sample,
  });

  final SampleFormEntity sample;

  @override
  State<SampleFormDetailPage> createState() => _SampleFormDetailPageState();
}

class _SampleFormDetailPageState extends State<SampleFormDetailPage> {
  bool _mistakesOnly = false;

  @override
  Widget build(BuildContext context) {
    final sample = widget.sample;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(sample.title),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.screenPadding,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.maxWizardWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header banner
                Container(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDark
                          ? const [Color(0xFF0F213B), Color(0xFF1A365D)]
                          : [AppColors.navyDeep, sample.accentColor],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StatusBadge(
                        label: 'SAMPLE FORM · ${sample.categoryLabel.toUpperCase()}',
                        color: AppColors.white,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        sample.title,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        sample.summary,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.white.withValues(alpha: 0.86),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // View toggle: Full Guide vs Mistakes Only
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(
                      value: false,
                      label: Text('Full Sample'),
                      icon: Icon(Icons.description_outlined, size: 17),
                    ),
                    ButtonSegment(
                      value: true,
                      label: Text('Mistakes Only'),
                      icon: Icon(Icons.warning_amber_rounded, size: 17),
                    ),
                  ],
                  selected: {_mistakesOnly},
                  onSelectionChanged: (selection) {
                    setState(() => _mistakesOnly = selection.first);
                  },
                ),
                const SizedBox(height: AppSpacing.md),

                for (var i = 0; i < sample.fields.length; i++) ...[
                  _SampleFieldCard(
                    index: i + 1,
                    field: sample.fields[i],
                    mistakesOnly: _mistakesOnly,
                  ),
                  if (i < sample.fields.length - 1)
                    const SizedBox(height: AppSpacing.sm + 2),
                ],
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Tip: Compare your filled form side by side against the green examples before submitting.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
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

class _SampleFieldCard extends StatelessWidget {
  const _SampleFieldCard({
    required this.index,
    required this.field,
    required this.mistakesOnly,
  });

  final int index;
  final SampleFieldEntity field;
  final bool mistakesOnly;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$index',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs + 2),
                Expanded(
                  child: Text(
                    field.label,
                    style: theme.textTheme.titleMedium?.copyWith(fontSize: 15),
                  ),
                ),
                StatusBadge(
                  label: field.isRequired ? 'Required' : 'Optional',
                  color: field.isRequired
                      ? AppColors.navyPrimary
                      : colorScheme.outline,
                ),
              ],
            ),
            if (!mistakesOnly) ...[
              const SizedBox(height: AppSpacing.sm),
              // Realistic filled sample input box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(color: colorScheme.outlineVariant),
                ),
                child: Text(
                  field.sampleValue,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                field.explanation,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              // Correct Example box
              _CalloutBox(
                icon: Icons.check_circle_rounded,
                title: 'Correct Example',
                text: field.correctExample,
                color: AppColors.success,
                isDark: isDark,
              ),
              const SizedBox(height: AppSpacing.xs),
            ] else
              const SizedBox(height: AppSpacing.sm),

            // Common Mistake box
            _CalloutBox(
              icon: Icons.error_outline_rounded,
              title: 'Common Mistake',
              text: field.commonMistake,
              color: AppColors.error,
              isDark: isDark,
            ),
          ],
        ),
      ),
    );
  }
}

class _CalloutBox extends StatelessWidget {
  const _CalloutBox({
    required this.icon,
    required this.title,
    required this.text,
    required this.color,
    required this.isDark,
  });

  final IconData icon;
  final String title;
  final String text;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fg = isDark ? Color.lerp(color, Colors.white, 0.52)! : color;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.18 : 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(
          color: color.withValues(alpha: isDark ? 0.35 : 0.2),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  text,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
