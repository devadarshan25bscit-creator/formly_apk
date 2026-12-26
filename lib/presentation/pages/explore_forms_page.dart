import 'package:flutter/material.dart';

import '../../core/animations/interactive_animations.dart';
import '../../core/animations/loading_effects.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_strings.dart';
import '../../core/localization/language_controller.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/responsive_layout.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/section_header.dart';
import '../../data/datasources/form_guide_seed.dart';
import '../../data/datasources/service_category_seed.dart';
import '../../domain/entities/form_guide_entity.dart';
import '../../domain/entities/form_template_entity.dart';
import '../../domain/entities/service_category_entity.dart';
import '../controllers/auth_controller.dart';
import '../controllers/document_checklist_controller.dart';
import '../controllers/guide_progress_controller.dart';
import '../controllers/home_controller.dart';
import '../controllers/quiz_score_controller.dart';
import '../controllers/saved_guides_controller.dart';
import '../widgets/category_style.dart';
import '../widgets/dashboard_greeting_header.dart';
import '../widgets/dashboard_quick_actions.dart';
import '../widgets/form_template_card.dart';
import '../widgets/guide_card.dart';
import '../widgets/service_category_card.dart';
import 'document_checklist_page.dart';
import 'eligibility_checker_page.dart';
import 'interactive_guide_page.dart';
import 'quizzes_page.dart';
import 'sample_forms_page.dart';
import 'saved_guides_page.dart';

/// Main dashboard featuring greeting, search bar, quick actions, categories,
/// popular forms, and recent preparation guides.
class ExploreFormsPage extends StatefulWidget {
  const ExploreFormsPage({
    super.key,
    required this.controller,
    required this.authController,
    this.languageController,
    this.guideProgressController,
    this.checklistController,
    this.quizScoreController,
    this.savedGuidesController,
    required this.onStartTemplate,
    required this.onOpenHistory,
    this.onOpenDirectory,
  });

  final HomeController controller;
  final AuthController authController;
  final LanguageController? languageController;
  final GuideProgressController? guideProgressController;
  final DocumentChecklistController? checklistController;
  final QuizScoreController? quizScoreController;
  final SavedGuidesController? savedGuidesController;
  final ValueChanged<FormTemplateEntity> onStartTemplate;
  final VoidCallback onOpenHistory;
  final VoidCallback? onOpenDirectory;

  @override
  State<ExploreFormsPage> createState() => _ExploreFormsPageState();
}

class _ExploreFormsPageState extends State<ExploreFormsPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedServiceCategoryId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedServiceCategoryId = null;
    });
    widget.controller.setExploreFilter(null);
  }

  List<ServiceCategoryEntity> _visibleServiceCategories() {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return ServiceCategorySeed.categories;
    return ServiceCategorySeed.categories.where((category) {
      return category.title.toLowerCase().contains(query) ||
          category.subtitle.toLowerCase().contains(query) ||
          category.commonForms.any((f) => f.toLowerCase().contains(query));
    }).toList();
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
    final serviceCategories = _visibleServiceCategories();
    final activeLang =
        widget.languageController?.language ?? AppLanguage.english;
    final strings = AppStrings.of(activeLang);

    if (controller.isLoading && controller.templates.isEmpty) {
      return const FormlyLoadingView(itemCount: 4);
    }

    return RefreshIndicator(
      onRefresh: controller.refreshSubmissions,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: ResponsiveLayout.screenPaddingOf(context),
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
                      language: activeLang,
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
                    hintText: strings.searchHint,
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
                SectionHeader(
                  title: strings.quickActions,
                  subtitle: strings.quickActionsSubtitle,
                ),
                const SizedBox(height: AppSpacing.sm),
                DashboardQuickActions(
                  actions: [
                    QuickActionItem(
                      label: strings.newProfile,
                      icon: Icons.person_add_alt_1_outlined,
                      onTap: () => _launchById('profile_setup'),
                    ),
                    QuickActionItem(
                      label: strings.feedback,
                      icon: Icons.rate_review_outlined,
                      onTap: () => _launchById('product_feedback'),
                    ),
                    QuickActionItem(
                      label: strings.survey,
                      icon: Icons.poll_outlined,
                      onTap: () => _launchById('community_survey'),
                    ),
                    QuickActionItem(
                      label: strings.checklists,
                      icon: Icons.checklist_rounded,
                      onTap: () {
                        final checklist = widget.checklistController;
                        if (checklist == null) return;
                        Navigator.of(context).push<void>(
                          MaterialPageRoute(
                            builder: (_) => DocumentChecklistPage(
                              checklistController: checklist,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // Eligibility Checker Spotlight Card
                PressableScale(
                  pressedScale: 0.98,
                  child: Card(
                  clipBehavior: Clip.antiAlias,
                  color: colorScheme.primaryContainer.withValues(alpha: 0.65),
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).push<void>(
                        MaterialPageRoute(
                          builder: (_) => EligibilityCheckerPage(
                            guideProgressController:
                                widget.guideProgressController,
                            checklistController: widget.checklistController,
                            onStartTemplateId: _launchById,
                          ),
                        ),
                      );
                    },
                    child: Padding(
                      padding: AppSpacing.compactCardPadding,
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: colorScheme.primary,
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusMd),
                            ),
                            child: Icon(
                              Icons.verified_outlined,
                              color: colorScheme.onPrimary,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm + 2),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Eligibility Checker',
                                  style: theme.textTheme.titleMedium,
                                ),
                                Text(
                                  'Check age, income & residence for instant preliminary results.',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: colorScheme.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                ),
                const SizedBox(height: AppSpacing.sm),

                // Sample Application Forms Spotlight Card
                PressableScale(
                  pressedScale: 0.98,
                  child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).push<void>(
                        MaterialPageRoute(
                          builder: (_) => const SampleFormsPage(),
                        ),
                      );
                    },
                    child: Padding(
                      padding: AppSpacing.compactCardPadding,
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: colorScheme.primaryContainer,
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusMd),
                            ),
                            child: Icon(
                              Icons.description_outlined,
                              color: colorScheme.primary,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm + 2),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Sample Forms',
                                  style: theme.textTheme.titleMedium,
                                ),
                                Text(
                                  'Field explanations, correct examples & common mistakes.',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: colorScheme.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                ),
                if (widget.quizScoreController != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  // Practice MCQ Quizzes Spotlight Card
                  PressableScale(
                    pressedScale: 0.98,
                    child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).push<void>(
                          MaterialPageRoute(
                            builder: (_) => QuizzesPage(
                              scoreController: widget.quizScoreController!,
                            ),
                          ),
                        );
                      },
                      child: Padding(
                        padding: AppSpacing.compactCardPadding,
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: colorScheme.primaryContainer,
                                borderRadius:
                                    BorderRadius.circular(AppSpacing.radiusMd),
                              ),
                              child: Icon(
                                Icons.quiz_outlined,
                                color: colorScheme.primary,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm + 2),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Practice Quizzes',
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  Text(
                                    'Interactive MCQs with instant feedback & explanations.',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: colorScheme.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  ),
                ],
                if (widget.savedGuidesController != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  ListenableBuilder(
                    listenable: widget.savedGuidesController!,
                    builder: (context, _) {
                      final savedCount =
                          widget.savedGuidesController!.savedCount;
                      return PressableScale(
                        pressedScale: 0.98,
                        child: Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).push<void>(
                              MaterialPageRoute(
                                builder: (_) => SavedGuidesPage(
                                  savedGuidesController:
                                      widget.savedGuidesController!,
                                  guideProgressController:
                                      widget.guideProgressController,
                                  checklistController:
                                      widget.checklistController,
                                  onStartTemplateId: _launchById,
                                  onBrowseDirectory: widget.onOpenDirectory,
                                ),
                              ),
                            );
                          },
                          child: Padding(
                            padding: AppSpacing.compactCardPadding,
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: colorScheme.primaryContainer,
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.radiusMd,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.bookmarks_outlined,
                                    color: colorScheme.primary,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm + 2),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Saved Guides',
                                        style: theme.textTheme.titleMedium,
                                      ),
                                      Text(
                                        savedCount == 0
                                            ? 'Bookmark & organize your favorite forms.'
                                            : '$savedCount saved form${savedCount == 1 ? '' : 's'} organized in folders.',
                                        style:
                                            theme.textTheme.bodySmall?.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  color: colorScheme.primary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      );
                    },
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),

                // 4. Service Categories (6 attractive cards)
                SectionHeader(
                  title: 'Categories',
                  subtitle: 'Browse Identity, Education, Income, Residence & more.',
                  trailing: _selectedServiceCategoryId != null
                      ? TextButton(
                          onPressed: () {
                            setState(() => _selectedServiceCategoryId = null);
                          },
                          child: const Text('Clear'),
                        )
                      : (widget.onOpenDirectory != null
                          ? TextButton(
                              onPressed: widget.onOpenDirectory,
                              child: const Text('See Directory'),
                            )
                          : null),
                ),
                const SizedBox(height: AppSpacing.sm),
                if (serviceCategories.isEmpty)
                  Card(
                    child: Padding(
                      padding: AppSpacing.compactCardPadding,
                      child: Row(
                        children: [
                          Icon(
                            Icons.category_outlined,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              'No service categories match "$_searchQuery".',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = ResponsiveLayout.adaptiveColumns(
                        maxWidth: constraints.maxWidth,
                        textScale: ResponsiveLayout.textScaleOf(context),
                        compactCols: 2,
                        mediumCols: 3,
                        expandedCols: 3,
                      );
                      final totalGap = AppSpacing.sm * (columns - 1);
                      final tileWidth =
                          (constraints.maxWidth - totalGap) / columns;

                      return Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: serviceCategories.map((category) {
                          final isSelected =
                              _selectedServiceCategoryId == category.id;
                          return SizedBox(
                            width: tileWidth,
                            child: ServiceCategoryCard(
                              category: category,
                              selected: isSelected,
                              onTap: () {
                                setState(() {
                                  _selectedServiceCategoryId = category.id;
                                });
                                final linked = controller.findTemplateById(
                                  category.linkedTemplateId,
                                );
                                showServiceCategorySheet(
                                  context: context,
                                  category: category,
                                  onStartRelatedWizard: linked != null
                                      ? () => widget.onStartTemplate(linked)
                                      : null,
                                );
                              },
                            ),
                          );
                        }).toList(),
                      );
                    },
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
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        label: const Text('All'),
                        selected: controller.exploreFilter == null,
                        onSelected: (_) => controller.setExploreFilter(null),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      for (final category in FormCategory.values) ...[
                        FilterChip(
                          label: Text(category.displayName),
                          selected: controller.exploreFilter == category,
                          onSelected: (_) =>
                              controller.setExploreFilter(category),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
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
                      final textScale = ResponsiveLayout.textScaleOf(context);
                      final isWide =
                          constraints.maxWidth >= 680 && textScale < 1.5;
                      if (!isWide) {
                        return Column(
                          children: [
                            for (var i = 0; i < templates.length; i++) ...[
                              AnimatedCardEntrance(
                                index: i,
                                child: FormTemplateCard(
                                  template: templates[i],
                                  completedCount: controller
                                      .countForCategory(templates[i].category),
                                  onStart: () =>
                                      widget.onStartTemplate(templates[i]),
                                ),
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
                        children: List.generate(templates.length, (i) {
                          final template = templates[i];
                          return SizedBox(
                            width: cardWidth,
                            child: AnimatedCardEntrance(
                              index: i,
                              child: FormTemplateCard(
                                template: template,
                                completedCount: controller
                                    .countForCategory(template.category),
                                onStart: () => widget.onStartTemplate(template),
                              ),
                            ),
                          );
                        }),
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
                        AnimatedCardEntrance(
                          index: i,
                          child: GuideCard(
                            guide: guides[i],
                            onTap: () {
                            final linked = controller
                                .findTemplateById(guides[i].linkedTemplateId);
                            if (widget.guideProgressController != null) {
                              Navigator.of(context).push<void>(
                                MaterialPageRoute(
                                  builder: (_) => InteractiveGuidePage(
                                    guideId: guides[i].id,
                                    title: guides[i].title,
                                    categoryLabel:
                                        guides[i].category.displayName,
                                    steps: guides[i].checklist,
                                    accentColor: CategoryStyle.colorFor(
                                      guides[i].category,
                                    ),
                                    progressController:
                                        widget.guideProgressController!,
                                    onStartWizard: linked != null
                                        ? () => widget.onStartTemplate(linked)
                                        : null,
                                  ),
                                ),
                              );
                            } else {
                              showGuideDetailSheet(
                                context: context,
                                guide: guides[i],
                                onStartLinkedForm: linked != null
                                    ? () => widget.onStartTemplate(linked)
                                    : null,
                              );
                            }
                          },
                        ),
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
