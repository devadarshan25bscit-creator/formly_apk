import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/section_header.dart';
import '../../domain/entities/form_template_entity.dart';
import '../controllers/home_controller.dart';
import '../widgets/form_template_card.dart';

/// Landing tab showcasing available multi-step form wizards and quick stats.
class ExploreFormsPage extends StatelessWidget {
  const ExploreFormsPage({
    super.key,
    required this.controller,
    required this.onStartTemplate,
    required this.onOpenHistory,
  });

  final HomeController controller;
  final ValueChanged<FormTemplateEntity> onStartTemplate;
  final VoidCallback onOpenHistory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final templates = controller.filteredTemplates;

    return RefreshIndicator(
      onRefresh: controller.refreshSubmissions,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppSpacing.screenPadding,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.maxContentWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _HeroBanner(
                  templateCount: controller.templates.length,
                  submissionCount: controller.submissions.length,
                  onViewHistory: onOpenHistory,
                ),
                const SizedBox(height: AppSpacing.xl),
                SectionHeader(
                  title: 'Form Wizards',
                  subtitle: 'Pick a guided workflow with live validation.',
                ),
                const SizedBox(height: AppSpacing.sm),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterPill(
                        label: 'All',
                        selected: controller.exploreFilter == null,
                        onSelected: () => controller.setExploreFilter(null),
                      ),
                      const SizedBox(width: 8),
                      for (final category in FormCategory.values) ...[
                        _FilterPill(
                          label: category.displayName,
                          selected: controller.exploreFilter == category,
                          onSelected: () =>
                              controller.setExploreFilter(category),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (controller.errorMessage != null)
                  Card(
                    color: colorScheme.errorContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            color: colorScheme.onErrorContainer,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              controller.errorMessage!,
                              style: TextStyle(
                                color: colorScheme.onErrorContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (templates.isEmpty)
                  EmptyStateView(
                    icon: Icons.filter_list_off_rounded,
                    title: 'No forms in this category',
                    subtitle: 'Switch back to All to browse every wizard.',
                    actionLabel: 'Show All',
                    onAction: () => controller.setExploreFilter(null),
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 680;
                      if (!isWide) {
                        return Column(
                          children: [
                            for (var i = 0; i < templates.length; i++) ...[
                              FormTemplateCard(
                                template: templates[i],
                                completedCount: controller
                                    .countForCategory(templates[i].category),
                                onStart: () => onStartTemplate(templates[i]),
                              ),
                              if (i < templates.length - 1)
                                const SizedBox(height: 14),
                            ],
                          ],
                        );
                      }

                      final cardWidth = (constraints.maxWidth - 16) / 2;
                      return Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        children: templates.map((template) {
                          return SizedBox(
                            width: cardWidth,
                            child: FormTemplateCard(
                              template: template,
                              completedCount: controller
                                  .countForCategory(template.category),
                              onStart: () => onStartTemplate(template),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({
    required this.templateCount,
    required this.submissionCount,
    required this.onViewHistory,
  });

  final int templateCount;
  final int submissionCount;
  final VoidCallback onViewHistory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? const [Color(0xFF10203A), Color(0xFF1B355C)]
              : const [AppColors.navyDeep, AppColors.navyMedium],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : Colors.transparent,
        ),
        boxShadow: isDark
            ? const []
            : const [
                BoxShadow(
                  color: Color(0x260F2547),
                  blurRadius: 24,
                  offset: Offset(0, 10),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.dynamic_form_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppConstants.appName,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Structured multi-step forms',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Complete guided profile, feedback, and survey wizards offline — with instant validation and saved response history.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.92),
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _StatPill(
                icon: Icons.layers_outlined,
                value: '$templateCount',
                label: 'Wizards',
              ),
              InkWell(
                onTap: onViewHistory,
                borderRadius: BorderRadius.circular(14),
                child: _StatPill(
                  icon: Icons.history_rounded,
                  value: '$submissionCount',
                  label: 'Saved',
                ),
              ),
              const _StatPill(
                icon: Icons.offline_bolt_outlined,
                value: '100%',
                label: 'Offline',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: Colors.white),
          const SizedBox(width: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.86),
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
    );
  }
}
