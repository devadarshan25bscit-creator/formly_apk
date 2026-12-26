import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/responsive_layout.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/section_header.dart';
import '../../data/datasources/service_category_seed.dart';
import '../../domain/entities/directory_form_entity.dart';
import '../../domain/entities/form_template_entity.dart';
import '../controllers/directory_controller.dart';
import '../controllers/document_checklist_controller.dart';
import '../controllers/guide_progress_controller.dart';
import '../controllers/home_controller.dart';
import '../controllers/saved_guides_controller.dart';
import '../controllers/search_history_controller.dart';
import '../widgets/directory_form_card.dart';
import '../widgets/smart_search_panel.dart';
import 'form_detail_page.dart';

/// Searchable Form Directory with smart multi-field ranking, live suggestions,
/// persisted recent search history, category filters, and sorting.
class FormDirectoryPage extends StatefulWidget {
  const FormDirectoryPage({
    super.key,
    required this.homeController,
    required this.searchHistoryController,
    required this.guideProgressController,
    required this.checklistController,
    this.savedGuidesController,
    required this.onStartTemplate,
  });

  final HomeController homeController;
  final SearchHistoryController searchHistoryController;
  final GuideProgressController guideProgressController;
  final DocumentChecklistController checklistController;
  final SavedGuidesController? savedGuidesController;
  final ValueChanged<FormTemplateEntity> onStartTemplate;

  @override
  State<FormDirectoryPage> createState() => _FormDirectoryPageState();
}

class _FormDirectoryPageState extends State<FormDirectoryPage> {
  final DirectoryController _directoryController = DirectoryController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _showSearchPanel = false;

  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (!mounted) return;
    setState(() {
      _showSearchPanel = _searchFocusNode.hasFocus;
    });
  }

  @override
  void dispose() {
    _searchFocusNode.removeListener(_onFocusChange);
    _searchFocusNode.dispose();
    _searchController.dispose();
    _directoryController.dispose();
    super.dispose();
  }

  void _resetAll() {
    _searchController.clear();
    _directoryController.resetFilters();
  }

  void _openFormDetail(DirectoryFormEntity form) {
    final query = _directoryController.searchQuery.trim();
    if (query.length >= 2) {
      widget.searchHistoryController.addQuery(query);
    }
    final linked = widget.homeController.findTemplateById(
      form.linkedTemplateId,
    );
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => FormDetailPage(
          form: form,
          guideProgressController: widget.guideProgressController,
          checklistController: widget.checklistController,
          savedGuidesController: widget.savedGuidesController,
          onStartWizard: linked != null
              ? () => widget.onStartTemplate(linked)
              : null,
        ),
      ),
    );
  }
  Future<void> _submitQuery(String value) async {
    final cleaned = value.trim();
    _directoryController.setSearchQuery(cleaned);
    if (cleaned.length >= 2) {
      await widget.searchHistoryController.addQuery(cleaned);
    }
    _searchFocusNode.unfocus();
  }

  Future<void> _applyQueryFromPanel(String query) async {
    _searchController.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
    _directoryController.setSearchQuery(query);
    await widget.searchHistoryController.addQuery(query);
    _searchFocusNode.unfocus();
  }

  Future<void> _applySuggestion(SearchSuggestion suggestion) async {
    if (suggestion.type == SearchSuggestionType.category &&
        suggestion.categoryId != null) {
      _searchController.clear();
      _directoryController.setSearchQuery('');
      _directoryController.setCategory(suggestion.categoryId);
      await widget.searchHistoryController.addQuery(suggestion.label);
      _searchFocusNode.unfocus();
      return;
    }
    await _applyQueryFromPanel(suggestion.label);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: Listenable.merge([
        _directoryController,
        widget.searchHistoryController,
        if (widget.savedGuidesController != null) widget.savedGuidesController!,
      ]),
      builder: (context, _) {
        final forms = _directoryController.visibleForms;
        final total = _directoryController.totalCount;
        final query = _directoryController.searchQuery;
        final suggestions = _directoryController.getSuggestions(query);

        return SingleChildScrollView(
          padding: ResponsiveLayout.screenPaddingOf(context),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.maxContentWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: 'Form Directory',
                    subtitle:
                        'Smart search across $total forms by name, keyword, or category.',
                    trailing: _directoryController.hasActiveFilters
                        ? TextButton(
                            onPressed: _resetAll,
                            child: const Text('Reset'),
                          )
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Search bar + Sort menu row
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          focusNode: _searchFocusNode,
                          textInputAction: TextInputAction.search,
                          onSubmitted: _submitQuery,
                          onChanged: (value) {
                            _directoryController.setSearchQuery(value);
                            if (!_showSearchPanel) {
                              setState(() => _showSearchPanel = true);
                            }
                          },
                          decoration: InputDecoration(
                            hintText: 'Search forms, keywords, or categories...',
                            prefixIcon: const Icon(Icons.search_rounded),
                            suffixIcon: query.isNotEmpty
                                ? IconButton(
                                    tooltip: 'Clear search',
                                    icon: const Icon(Icons.close_rounded),
                                    onPressed: () {
                                      _searchController.clear();
                                      _directoryController.setSearchQuery('');
                                    },
                                  )
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      PopupMenuButton<DirectorySortOption>(
                        tooltip: 'Sort forms',
                        initialValue: _directoryController.sortOption,
                        onSelected: _directoryController.setSortOption,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusMd),
                        ),
                        itemBuilder: (context) => DirectorySortOption.values
                            .map(
                              (option) => PopupMenuItem<DirectorySortOption>(
                                value: option,
                                child: Row(
                                  children: [
                                    Icon(
                                      option == _directoryController.sortOption
                                          ? Icons.check_rounded
                                          : Icons.sort_rounded,
                                      size: 18,
                                      color: option ==
                                              _directoryController.sortOption
                                          ? colorScheme.primary
                                          : colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    Text(option.displayName),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                        child: Container(
                          height: 50,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                          ),
                          decoration: BoxDecoration(
                            color: theme.cardTheme.color ?? colorScheme.surface,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusMd),
                            border:
                                Border.all(color: colorScheme.outlineVariant),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.sort_rounded,
                                size: 19,
                                color: colorScheme.primary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Sort',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Animated smart suggestions / recent search history panel
                  AnimatedSize(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    child: _showSearchPanel
                        ? Padding(
                            padding:
                                const EdgeInsets.only(top: AppSpacing.sm),
                            child: SmartSearchPanel(
                              query: query,
                              suggestions: suggestions,
                              recentQueries: widget
                                  .searchHistoryController.recentQueries,
                              onSelectSuggestion: _applySuggestion,
                              onSelectQuery: _applyQueryFromPanel,
                              onRemoveRecent: (term) {
                                widget.searchHistoryController
                                    .removeQuery(term);
                              },
                              onClearRecent: () {
                                widget.searchHistoryController.clearAll();
                              },
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),

                  const SizedBox(height: AppSpacing.md),

                  // Scrollable category filter chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        FilterChip(
                          label: Text('All ($total)'),
                          selected:
                              _directoryController.selectedCategoryId == null,
                          onSelected: (_) =>
                              _directoryController.setCategory(null),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        for (final cat in ServiceCategorySeed.categories) ...[
                          FilterChip(
                            avatar: Icon(
                              cat.icon,
                              size: 16,
                              color:
                                  _directoryController.selectedCategoryId ==
                                          cat.id
                                      ? colorScheme.primary
                                      : colorScheme.onSurfaceVariant,
                            ),
                            label: Text(
                              '${cat.title} (${_directoryController.countForCategory(cat.id)})',
                            ),
                            selected:
                                _directoryController.selectedCategoryId ==
                                    cat.id,
                            onSelected: (_) =>
                                _directoryController.setCategory(cat.id),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Results count & active sort pill
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.xs,
                      runSpacing: 4,
                      children: [
                        Text(
                          'Showing ${forms.length} of $total form${total == 1 ? '' : 's'}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          query.trim().isNotEmpty &&
                                  _directoryController.sortOption ==
                                      DirectorySortOption.popular
                              ? 'Sorted by Best Match'
                              : 'Sorted by ${_directoryController.sortOption.displayName}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm + 2),

                  // Cards grid or empty state
                  if (forms.isEmpty)
                    EmptyStateView(
                      icon: Icons.search_off_rounded,
                      title: 'No forms found',
                      subtitle:
                          'Try another keyword, form name, or clear your active category filter.',
                      actionLabel: 'Reset Filters',
                      onAction: _resetAll,
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth >= 680;
                        if (!isWide) {
                          return Column(
                            children: [
                              for (var i = 0; i < forms.length; i++) ...[
                                DirectoryFormCard(
                                  form: forms[i],
                                  isSaved: widget.savedGuidesController
                                          ?.isSaved(forms[i].id) ??
                                      false,
                                  onToggleSave: widget.savedGuidesController !=
                                          null
                                      ? () async {
                                          final savedNow = await widget
                                              .savedGuidesController!
                                              .toggleSave(forms[i].id);
                                          if (!context.mounted) return;
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                savedNow
                                                    ? 'Saved "${forms[i].title}" to Saved Guides.'
                                                    : 'Removed "${forms[i].title}" from Saved Guides.',
                                              ),
                                            ),
                                          );
                                        }
                                      : null,
                                  onTap: () => _openFormDetail(forms[i]),
                                ),
                                if (i < forms.length - 1)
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
                          children: forms.map((form) {
                            return SizedBox(
                              width: cardWidth,
                              child: DirectoryFormCard(
                                form: form,
                                isSaved: widget.savedGuidesController
                                        ?.isSaved(form.id) ??
                                    false,
                                onToggleSave:
                                    widget.savedGuidesController != null
                                        ? () async {
                                            final savedNow = await widget
                                                .savedGuidesController!
                                                .toggleSave(form.id);
                                            if (!context.mounted) return;
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  savedNow
                                                      ? 'Saved "${form.title}" to Saved Guides.'
                                                      : 'Removed "${form.title}" from Saved Guides.',
                                                ),
                                              ),
                                            );
                                          }
                                        : null,
                                onTap: () => _openFormDetail(form),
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
        );
      },
    );
  }
}
