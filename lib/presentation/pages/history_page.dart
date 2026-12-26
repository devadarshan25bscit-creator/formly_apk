import 'package:flutter/material.dart';

import '../../core/animations/interactive_animations.dart';
import '../../core/animations/loading_effects.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/responsive_layout.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/section_header.dart';
import '../../domain/entities/form_submission_entity.dart';
import '../../domain/entities/form_template_entity.dart';
import '../controllers/home_controller.dart';
import '../widgets/submission_card.dart';

/// Searchable, filterable list of completed form submissions.
class HistoryPage extends StatefulWidget {
  const HistoryPage({
    super.key,
    required this.controller,
    required this.onOpenSubmission,
    required this.onExploreForms,
  });

  final HomeController controller;
  final ValueChanged<FormSubmissionEntity> onOpenSubmission;
  final VoidCallback onExploreForms;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.controller.historyQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(FormSubmissionEntity submission) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete submission?'),
        content: Text(
          'Remove this "${submission.templateTitle}" response from local history?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await widget.controller.removeSubmission(submission.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Submission removed.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final submissions = controller.filteredSubmissions;
    final hasAny = controller.submissions.isNotEmpty;

    if (controller.isLoading && !hasAny) {
      return const FormlyLoadingView(itemCount: 4, compact: true);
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
                SectionHeader(
                  title: 'Submission History',
                  subtitle: hasAny
                      ? '${controller.submissions.length} saved locally on this device.'
                      : 'Completed wizards appear here automatically.',
                ),
                const SizedBox(height: 16),
                if (hasAny) ...[
                  TextField(
                    controller: _searchController,
                    onChanged: controller.setHistoryQuery,
                    decoration: InputDecoration(
                      hintText: 'Search by form title or answer...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: controller.historyQuery.isNotEmpty
                          ? IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _searchController.clear();
                                controller.setHistoryQuery('');
                              },
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        FilterChip(
                          label: const Text('All'),
                          selected: controller.historyFilter == null,
                          onSelected: (_) => controller.setHistoryFilter(null),
                        ),
                        const SizedBox(width: 8),
                        for (final category in FormCategory.values) ...[
                          FilterChip(
                            label: Text(category.displayName),
                            selected: controller.historyFilter == category,
                            onSelected: (_) =>
                                controller.setHistoryFilter(category),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (!hasAny)
                  EmptyStateView(
                    icon: Icons.inbox_outlined,
                    title: 'No submissions yet',
                    subtitle:
                        'Complete any multi-step form wizard to see your saved responses here.',
                    actionLabel: 'Browse Forms',
                    onAction: widget.onExploreForms,
                  )
                else if (submissions.isEmpty)
                  EmptyStateView(
                    icon: Icons.search_off_rounded,
                    title: 'No matching responses',
                    subtitle:
                        'Try adjusting your search query or switching the category filter.',
                    actionLabel: 'Reset Filters',
                    onAction: () {
                      _searchController.clear();
                      controller.setHistoryQuery('');
                      controller.setHistoryFilter(null);
                    },
                  )
                else
                  Column(
                    children: [
                      for (var i = 0; i < submissions.length; i++) ...[
                        AnimatedCardEntrance(
                          index: i,
                          child: SubmissionCard(
                            submission: submissions[i],
                            onTap: () =>
                                widget.onOpenSubmission(submissions[i]),
                            onDelete: () => _confirmDelete(submissions[i]),
                          ),
                        ),
                        if (i < submissions.length - 1)
                          const SizedBox(height: 12),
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
