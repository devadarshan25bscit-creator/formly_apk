import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/datasources/directory_form_seed.dart';
import '../../domain/entities/directory_form_entity.dart';
import '../controllers/document_checklist_controller.dart';
import '../controllers/guide_progress_controller.dart';
import '../controllers/saved_guides_controller.dart';
import 'form_detail_page.dart';

/// Saved Guides section where users can bookmark, remove, search, and
/// organize forms into collections.
class SavedGuidesPage extends StatefulWidget {
  const SavedGuidesPage({
    super.key,
    required this.savedGuidesController,
    this.guideProgressController,
    this.checklistController,
    this.onStartTemplateId,
    this.onBrowseDirectory,
  });

  final SavedGuidesController savedGuidesController;
  final GuideProgressController? guideProgressController;
  final DocumentChecklistController? checklistController;
  final ValueChanged<String>? onStartTemplateId;
  final VoidCallback? onBrowseDirectory;

  @override
  State<SavedGuidesPage> createState() => _SavedGuidesPageState();
}

class _SavedGuidesPageState extends State<SavedGuidesPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedCollection;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<DirectoryFormEntity> _savedForms() {
    final saved = widget.savedGuidesController;
    final query = _searchQuery.trim().toLowerCase();

    return DirectoryFormSeed.forms.where((form) {
      if (!saved.isSaved(form.id)) return false;
      final folder = saved.collectionFor(form.id);
      if (_selectedCollection != null && folder != _selectedCollection) {
        return false;
      }
      if (query.isEmpty) return true;
      return form.title.toLowerCase().contains(query) ||
          form.categoryLabel.toLowerCase().contains(query) ||
          form.description.toLowerCase().contains(query) ||
          folder.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _showCreateCollectionDialog() async {
    final created = await showDialog<String>(
      context: context,
      builder: (_) => const _CreateCollectionDialog(),
    );

    if (created == null || created.trim().isEmpty) return;
    final added = await widget.savedGuidesController.createCollection(created);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added
              ? 'Created collection "${created.trim()}".'
              : 'That collection already exists.',
        ),
      ),
    );
  }

  Future<void> _removeWithUndo(DirectoryFormEntity form) async {
    final previousCollection =
        widget.savedGuidesController.collectionFor(form.id);
    await widget.savedGuidesController.remove(form.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Removed "${form.title}" from Saved Guides.'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            widget.savedGuidesController.saveForm(
              form.id,
              collection: previousCollection,
            );
          },
        ),
      ),
    );
  }

  void _openDetail(DirectoryFormEntity form) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => FormDetailPage(
          form: form,
          guideProgressController: widget.guideProgressController,
          checklistController: widget.checklistController,
          savedGuidesController: widget.savedGuidesController,
          onStartWizard: widget.onStartTemplateId != null
              ? () => widget.onStartTemplateId!(form.linkedTemplateId)
              : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.savedGuidesController,
        if (widget.guideProgressController != null)
          widget.guideProgressController!,
        if (widget.checklistController != null) widget.checklistController!,
      ]),
      builder: (context, _) {
        final saved = widget.savedGuidesController;
        final totalSaved = saved.savedCount;
        final forms = _savedForms();
        final collections = saved.allCollections;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Saved Guides'),
            actions: [
              IconButton(
                tooltip: 'New collection',
                icon: const Icon(Icons.create_new_folder_outlined),
                onPressed: _showCreateCollectionDialog,
              ),
            ],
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
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: AppColors.white.withValues(alpha: 0.16),
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusMd),
                            ),
                            child: const Icon(
                              Icons.bookmarks_outlined,
                              color: AppColors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm + 2),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '$totalSaved Saved Guide${totalSaved == 1 ? '' : 's'}',
                                  style:
                                      theme.textTheme.headlineSmall?.copyWith(
                                    color: AppColors.white,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Organized across ${collections.length} folders · stored offline',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: AppColors.white
                                        .withValues(alpha: 0.84),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    if (totalSaved > 0) ...[
                      // Search bar
                      TextField(
                        controller: _searchController,
                        onChanged: (value) =>
                            setState(() => _searchQuery = value),
                        decoration: InputDecoration(
                          hintText: 'Search saved forms or collections...',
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
                      const SizedBox(height: AppSpacing.sm),

                      // Collection filter chips
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            FilterChip(
                              label: Text('All ($totalSaved)'),
                              selected: _selectedCollection == null,
                              onSelected: (_) {
                                setState(() => _selectedCollection = null);
                              },
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            for (final collection in collections) ...[
                              FilterChip(
                                avatar: const Icon(
                                  Icons.folder_outlined,
                                  size: 16,
                                ),
                                label: Text(
                                  '$collection (${saved.countInCollection(collection)})',
                                ),
                                selected: _selectedCollection == collection,
                                onSelected: (_) {
                                  setState(
                                    () => _selectedCollection = collection,
                                  );
                                },
                              ),
                              const SizedBox(width: AppSpacing.xs),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],

                    if (totalSaved == 0)
                      EmptyStateView(
                        icon: Icons.bookmark_border_rounded,
                        title: 'No saved guides yet',
                        subtitle:
                            'Bookmark forms from the Directory or Form Detail pages to organize and access them quickly.',
                        actionLabel: widget.onBrowseDirectory != null
                            ? 'Browse Directory'
                            : null,
                        onAction: widget.onBrowseDirectory != null
                            ? () {
                                Navigator.of(context).pop();
                                widget.onBrowseDirectory!();
                              }
                            : null,
                      )
                    else if (forms.isEmpty)
                      EmptyStateView(
                        icon: Icons.search_off_rounded,
                        title: 'No matching saved forms',
                        subtitle:
                            'Try another search term or switch to the All collection.',
                        actionLabel: 'Reset Filters',
                        onAction: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                            _selectedCollection = null;
                          });
                        },
                      )
                    else
                      Column(
                        children: [
                          for (var i = 0; i < forms.length; i++) ...[
                            _SavedGuideCard(
                              form: forms[i],
                              collection: saved.collectionFor(forms[i].id),
                              allCollections: collections,
                              docsDone: widget.checklistController
                                  ?.checkedCount(
                                    forms[i].id,
                                    forms[i].requiredDocuments.length,
                                  ),
                              stepsDone: widget.guideProgressController
                                  ?.completedCount(
                                    forms[i].id,
                                    forms[i].instructions.length,
                                  ),
                              onTap: () => _openDetail(forms[i]),
                              onMove: (target) {
                                saved.moveToCollection(forms[i].id, target);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Moved "${forms[i].title}" to $target.',
                                    ),
                                  ),
                                );
                              },
                              onRemove: () => _removeWithUndo(forms[i]),
                            ),
                            if (i < forms.length - 1)
                              const SizedBox(height: AppSpacing.sm + 2),
                          ],
                        ],
                      ),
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

class _SavedGuideCard extends StatelessWidget {
  const _SavedGuideCard({
    required this.form,
    required this.collection,
    required this.allCollections,
    required this.onTap,
    required this.onMove,
    required this.onRemove,
    this.docsDone,
    this.stepsDone,
  });

  final DirectoryFormEntity form;
  final String collection;
  final List<String> allCollections;
  final int? docsDone;
  final int? stepsDone;
  final VoidCallback onTap;
  final ValueChanged<String> onMove;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final accent = isDark
        ? Color.lerp(form.accentColor, Colors.white, 0.62)!
        : form.accentColor;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: AppSpacing.compactCardPadding,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: form.accentColor
                      .withValues(alpha: isDark ? 0.28 : 0.1),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Icon(form.icon, color: accent, size: 22),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      form.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: 15.5,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      form.categoryLabel,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        StatusBadge(
                          label: collection,
                          color: colorScheme.primary,
                          icon: Icons.folder_outlined,
                        ),
                        if (docsDone != null && docsDone! > 0)
                          StatusBadge(
                            label:
                                '$docsDone/${form.requiredDocuments.length} docs',
                            color: AppColors.success,
                          ),
                        if (stepsDone != null && stepsDone! > 0)
                          StatusBadge(
                            label:
                                '$stepsDone/${form.instructions.length} steps',
                            color: form.accentColor,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PopupMenuButton<String>(
                    tooltip: 'Move to collection',
                    icon: Icon(
                      Icons.drive_file_move_outlined,
                      color: colorScheme.primary,
                      size: 20,
                    ),
                    onSelected: onMove,
                    itemBuilder: (context) => allCollections
                        .map(
                          (folder) => PopupMenuItem<String>(
                            value: folder,
                            child: Row(
                              children: [
                                Icon(
                                  folder == collection
                                      ? Icons.check_rounded
                                      : Icons.folder_outlined,
                                  size: 18,
                                  color: folder == collection
                                      ? colorScheme.primary
                                      : colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Text(folder),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  IconButton(
                    tooltip: 'Remove bookmark',
                    onPressed: onRemove,
                    icon: Icon(
                      Icons.bookmark_remove_outlined,
                      color: colorScheme.onSurfaceVariant,
                      size: 20,
                    ),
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

class _CreateCollectionDialog extends StatefulWidget {
  const _CreateCollectionDialog();

  @override
  State<_CreateCollectionDialog> createState() =>
      _CreateCollectionDialogState();
}

class _CreateCollectionDialogState extends State<_CreateCollectionDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New Collection'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(
          hintText: 'e.g. College Docs, Family',
        ),
        onSubmitted: (value) => Navigator.of(context).pop(value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('Create'),
        ),
      ],
    );
  }
}
