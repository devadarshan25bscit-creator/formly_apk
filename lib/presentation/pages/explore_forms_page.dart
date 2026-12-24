import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/section_header.dart';
import '../../data/datasources/form_guide_seed.dart';
import '../../domain/entities/form_guide_entity.dart';
import '../../domain/entities/form_template_entity.dart';
import '../controllers/auth_controller.dart';
import '../controllers/home_controller.dart';
import '../widgets/category_style.dart';
import '../widgets/dashboard_greeting_header.dart';
import '../widgets/dashboard_quick_actions.dart';
import '../widgets/form_template_card.dart';
import '../widgets/guide_card.dart';

/// Main dashboard featuring greeting, search bar, quick actions, categories,
/// popular forms, and recent preparation guides.
class ExploreFormsPage extends StatefulWidget {
  const ExploreFormsPage({
    super.key,
    required this.controller,
    required this.authController,
    required this.onStartTemplate,
    required this.onOpenHistory,
  });

  final HomeController controller;
  final AuthController authController;
  final ValueChanged<FormTemplateEntity> onStartTemplate;
  final VoidCallback onOpenHistory;

  @override
  State<ExploreFormsPage> createState() => _ExploreFormsPageState();
}

class _ExploreFormsPageState extends State<ExploreFormsPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() => _searchQuery = '');
    widget.controller.setExploreFilter(null);
  }

  List<FormTemplateEntity> _visibleTemplates() {
    final query = _searchQuery.trim().toLowerCase();
    return widget.controller.filteredTemplates.where((template) {
      if (query.isEmpty) return true;
      return template.title.toLowerCase().contains(query) ||
          template.subtitle.toLowerCase().contains(query) ||
          template.category.displayName.toLowerCase().contains(query);
    }).toList();
  }

  List<FormGuideEntity> _visibleGuides() {
    final filter = widget.controller.exploreFilter;
    final query = _searchQuery.trim().toLowerCase();
    return FormGuideSeed.guides.where((guide) {
      final matchesCategory = filter == null || guide.category == filter;
      if (!matchesCategory) return false;
      if (query.isEmpty) return true;
      return guide.title.toLowerCase().contains(query) ||
          guide.summary.toLowerCase().contains(query) ||
          guide.category.displayName.toLowerCase().contains(query);
    }).toList();
  }

  void _launchById(String templateId) {
    final template = widget.controller.findTemplateById(templateId);
    if (template != null) {
      widget.onStartTemplate(template);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final controller = widget.controller;
    final templates = _visibleTemplates();
    final guides = _visibleGuides();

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
                // 1. Personalized Greeting Banner
                ListenableBuilder(
                  listenable: widget.authController,
                  builder: (context, _) {
                    final user = widget.authController.currentUser;
                    return DashboardGreetingHeader(
                      userName: user?.fullName ?? 'Guest',
                      userInitials: user?.initials ?? 'G',
                      isGuest: user?.isGuest ?? true,
                      templateCount: controller.templates.length,
                      submissionCount: controller.submissions.length,
                      onViewHistory: widget.onOpenHistory,
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.lg),

                // 2. Search Bar
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _searchQuery = value),
                  decoration: InputDecoration(
                    hintText: 'Search forms, guides, or categories...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // 3. Quick Actions
                const SectionHeader(
                  title: 'Quick Actions',
                  subtitle: 'Jump straight into your most-used workflows.',
                ),
                const SizedBox(height: AppSpacing.sm),
                DashboardQuickActions(
                  actions: [
                    QuickActionItem(
                      label: 'New Profile',
                      icon: Icons.person_add_alt_1_outlined,
                      onTap: () => _launchById('profile_setup'),
                    ),
                    QuickActionItem(
                      label: 'Feedback',
                      icon: Icons.rate_review_outlined,
                      onTap: () => _launchById('product_feedback'),
                    ),
                    QuickActionItem(
                      label: 'Survey',
                      icon: Icons.poll_outlined,
                      onTap: () => _launchById('community_survey'),
                    ),
                    QuickActionItem(
                      label: 'History',
                      icon: Icons.history_rounded,
                      onTap: widget.onOpenHistory,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),

                // 4. Categories
                const SectionHeader(
                  title: 'Categories',
                  subtitle: 'Filter forms and guides by topic.',
                ),
                const SizedBox(height: AppSpacing.sm),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _CategoryTile(
                        label: 'All',
                        icon: Icons.grid_view_rounded,
                        count: controller.templates.length,
                        selected: controller.exploreFilter == null,
                        onTap: () => controller.setExploreFilter(null),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      for (final category in FormCategory.values) ...[
                        _CategoryTile(
                          label: category.displayName,
                          icon: CategoryStyle.iconFor(category),
                          count: controller.templates
                              .where((t) => t.category == category)
                              .length,
                          selected: controller.exploreFilter == category,
                          onTap: () => controller.setExploreFilter(category),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // 5. Popular Forms
                SectionHeader(
                  title: 'Popular Forms',
                  subtitle: 'Guided multi-step wizards with instant validation.',
                  trailing: (controller.exploreFilter != null ||
                          _searchQuery.isNotEmpty)
                      ? TextButton(
                          onPressed: _clearFilters,
                          child: const Text('Reset'),
                        )
                      : null,
                ),
                const SizedBox(height: AppSpacing.sm),
                if (controller.errorMessage != null)
                  Card(
                    color: colorScheme.errorContainer,
                    child: Padding(
                      padding: AppSpacing.compactCardPadding,
                      child: Row(
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            color: colorScheme.onErrorContainer,
                          ),
                          const SizedBox(width: AppSpacing.sm),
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
                    icon: Icons.search_off_rounded,
                    title: 'No matching forms',
                    subtitle: 'Try another search term or switch categories.',
                    actionLabel: 'Reset Filters',
                    onAction: _clearFilters,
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
                                onStart: () =>
                                    widget.onStartTemplate(templates[i]),
                              ),
                              if (i < templates.length - 1)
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
                        children: templates.map((template) {
                          return SizedBox(
                            width: cardWidth,
                            child: FormTemplateCard(
                              template: template,
                              completedCount: controller
                                  .countForCategory(template.category),
                              onStart: () => widget.onStartTemplate(template),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                const SizedBox(height: AppSpacing.xl),

                // 6. Recent Guides
                const SectionHeader(
                  title: 'Recent Guides',
                  subtitle: 'Quick preparation checklists before you begin.',
                ),
                const SizedBox(height: AppSpacing.sm),
                if (guides.isEmpty)
                  EmptyStateView(
                    icon: Icons.menu_book_outlined,
                    title: 'No guides match your filter',
                    subtitle: 'Reset search or category to view all guides.',
                  )
                else
                  Column(
                    children: [
                      for (var i = 0; i < guides.length; i++) ...[
                        GuideCard(
                          guide: guides[i],
                          onTap: () {
                            final linked = controller
                                .findTemplateById(guides[i].linkedTemplateId);
                            showGuideDetailSheet(
                              context: context,
                              guide: guides[i],
                              onStartLinkedForm: linked != null
                                  ? () => widget.onStartTemplate(linked)
                                  : null,
                            );
                          },
                        ),
                        if (i < guides.length - 1)
                          const SizedBox(height: AppSpacing.sm),
                      ],
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.label,
    required this.icon,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final bgColor = selected
        ? colorScheme.primary
        : (isDark ? AppColors.darkCard : AppColors.white);
    final fgColor = selected ? colorScheme.onPrimary : colorScheme.onSurface;
    final subColor = selected
        ? colorScheme.onPrimary.withValues(alpha: 0.8)
        : colorScheme.onSurfaceVariant;
    final borderColor = selected
        ? colorScheme.primary
        : (isDark ? AppColors.darkBorder : AppColors.lightBorder);

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? colorScheme.onPrimary : colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: fgColor,
                  fontSize: 13.5,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: selected
                      ? colorScheme.onPrimary.withValues(alpha: 0.18)
                      : colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: subColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
