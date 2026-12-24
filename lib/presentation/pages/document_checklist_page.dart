import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/datasources/directory_form_seed.dart';
import '../../domain/entities/directory_form_entity.dart';
import '../controllers/document_checklist_controller.dart';

enum _ChecklistFilter { all, inProgress, completed, notStarted }

/// Interactive document checklist hub with saved checkboxes & progress bars.
class DocumentChecklistPage extends StatefulWidget {
  const DocumentChecklistPage({
    super.key,
    required this.checklistController,
    this.initialFormId,
  });

  final DocumentChecklistController checklistController;
  final String? initialFormId;

  @override
  State<DocumentChecklistPage> createState() => _DocumentChecklistPageState();
}

class _DocumentChecklistPageState extends State<DocumentChecklistPage> {
  _ChecklistFilter _filter = _ChecklistFilter.all;
  String? _expandedFormId;

  @override
  void initState() {
    super.initState();
    _expandedFormId = widget.initialFormId ?? DirectoryFormSeed.forms.first.id;
  }

  List<DirectoryFormEntity> _filteredForms() {
    final controller = widget.checklistController;
    return DirectoryFormSeed.forms.where((form) {
      final total = form.requiredDocuments.length;
      final done = controller.checkedCount(form.id, total);
      return switch (_filter) {
        _ChecklistFilter.all => true,
        _ChecklistFilter.inProgress => done > 0 && done < total,
        _ChecklistFilter.completed => total > 0 && done >= total,
        _ChecklistFilter.notStarted => done == 0,
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return ListenableBuilder(
      listenable: widget.checklistController,
      builder: (context, _) {
        final controller = widget.checklistController;
        const allForms = DirectoryFormSeed.forms;
        final totalDocs = allForms.fold<int>(
          0,
          (sum, form) => sum + form.requiredDocuments.length,
        );
        final checkedDocs = allForms.fold<int>(
          0,
          (sum, form) =>
              sum + controller.checkedCount(form.id, form.requiredDocuments.length),
        );
        final overallProgress =
            totalDocs == 0 ? 0.0 : (checkedDocs / totalDocs).clamp(0.0, 1.0);
        final overallPercent = (overallProgress * 100).round();
        final readyFormsCount = allForms
            .where(
              (f) => controller.isAllReady(f.id, f.requiredDocuments.length),
            )
            .length;
        final forms = _filteredForms();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Document Checklists'),
          ),
          body: SingleChildScrollView(
            padding: AppSpacing.screenPadding,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppConstants.maxWizardWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Overall readiness summary banner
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
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.fact_check_outlined,
                                    color: AppColors.white,
                                    size: 22,
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Text(
                                    'Overall Readiness',
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      color: AppColors.white,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                '$overallPercent%',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: AppColors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          ClipRRect(
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusPill),
                            child: TweenAnimationBuilder<double>(
                              tween: Tween<double>(
                                begin: 0,
                                end: overallProgress,
                              ),
                              duration: const Duration(milliseconds: 280),
                              curve: Curves.easeOutCubic,
                              builder: (context, value, _) =>
                                  LinearProgressIndicator(
                                value: value,
                                minHeight: 8,
                                backgroundColor:
                                    AppColors.white.withValues(alpha: 0.2),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            '$checkedDocs of $totalDocs documents ready · $readyFormsCount / ${allForms.length} forms complete · saved offline',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Filter chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          FilterChip(
                            label: const Text('All'),
                            selected: _filter == _ChecklistFilter.all,
                            onSelected: (_) =>
                                setState(() => _filter = _ChecklistFilter.all),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          FilterChip(
                            label: const Text('In Progress'),
                            selected: _filter == _ChecklistFilter.inProgress,
                            onSelected: (_) => setState(
                              () => _filter = _ChecklistFilter.inProgress,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          FilterChip(
                            label: const Text('Completed'),
                            selected: _filter == _ChecklistFilter.completed,
                            onSelected: (_) => setState(
                              () => _filter = _ChecklistFilter.completed,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          FilterChip(
                            label: const Text('Not Started'),
                            selected: _filter == _ChecklistFilter.notStarted,
                            onSelected: (_) => setState(
                              () => _filter = _ChecklistFilter.notStarted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    if (forms.isEmpty)
                      EmptyStateView(
                        icon: Icons.playlist_add_check_rounded,
                        title: 'No checklists in this view',
                        subtitle:
                            'Check off documents on any form to track your readiness here.',
                        actionLabel: 'Show All',
                        onAction: () =>
                            setState(() => _filter = _ChecklistFilter.all),
                      )
                    else
                      Column(
                        children: [
                          for (var i = 0; i < forms.length; i++) ...[
                            _ChecklistFormCard(
                              form: forms[i],
                              controller: controller,
                              expanded: _expandedFormId == forms[i].id,
                              onToggleExpand: () {
                                setState(() {
                                  _expandedFormId =
                                      _expandedFormId == forms[i].id
                                          ? null
                                          : forms[i].id;
                                });
                              },
                            ),
                            if (i < forms.length - 1)
                              const SizedBox(height: AppSpacing.sm + 2),
                          ],
                        ],
                      ),
                    const SizedBox(height: AppSpacing.xs),
                    Center(
                      child: Text(
                        'Progress is saved automatically on this device.',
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
      },
    );
  }
}

class _ChecklistFormCard extends StatelessWidget {
  const _ChecklistFormCard({
    required this.form,
    required this.controller,
    required this.expanded,
    required this.onToggleExpand,
  });

  final DirectoryFormEntity form;
  final DocumentChecklistController controller;
  final bool expanded;
  final VoidCallback onToggleExpand;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final total = form.requiredDocuments.length;
    final done = controller.checkedCount(form.id, total);
    final progress = controller.progressFor(form.id, total);
    final percent = (progress * 100).round();
    final allReady = controller.isAllReady(form.id, total);
    final accent = isDark
        ? Color.lerp(form.accentColor, Colors.white, 0.62)!
        : form.accentColor;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: onToggleExpand,
            child: Padding(
              padding: AppSpacing.compactCardPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: form.accentColor
                              .withValues(alpha: isDark ? 0.28 : 0.1),
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusSm),
                        ),
                        child: Icon(form.icon, color: accent, size: 20),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              form.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              form.categoryLabel,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      StatusBadge(
                        label: allReady ? 'Ready' : '$done / $total',
                        color: allReady ? AppColors.success : form.accentColor,
                        icon: allReady ? Icons.check_circle_rounded : null,
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        expanded
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusPill),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0, end: progress),
                            duration: const Duration(milliseconds: 240),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, _) =>
                                LinearProgressIndicator(
                              value: value,
                              minHeight: 6,
                              backgroundColor:
                                  colorScheme.surfaceContainerHighest,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                allReady
                                    ? AppColors.success
                                    : colorScheme.primary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        '$percent%',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: allReady
                              ? AppColors.success
                              : colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 220),
            crossFadeState:
                expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            firstChild: const SizedBox.shrink(),
            secondChild: Column(
              children: [
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xs,
                    AppSpacing.xs,
                    AppSpacing.xs,
                    AppSpacing.sm,
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < total; i++)
                        CheckboxListTile(
                          dense: true,
                          controlAffinity: ListTileControlAffinity.leading,
                          activeColor: colorScheme.primary,
                          value: controller.isChecked(form.id, i),
                          onChanged: (_) =>
                              controller.toggleDocument(form.id, i),
                          title: Text(
                            form.requiredDocuments[i],
                            style: theme.textTheme.bodyMedium?.copyWith(
                              decoration: controller.isChecked(form.id, i)
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: controller.isChecked(form.id, i)
                                  ? colorScheme.onSurfaceVariant
                                  : colorScheme.onSurface,
                            ),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (done > 0)
                              TextButton(
                                onPressed: () =>
                                    controller.resetChecklist(form.id),
                                child: const Text('Reset'),
                              ),
                            if (!allReady)
                              TextButton.icon(
                                onPressed: () =>
                                    controller.markAll(form.id, total),
                                icon: const Icon(Icons.done_all_rounded, size: 17),
                                label: const Text('Mark all'),
                              ),
                          ],
                        ),
                      ),
                    ],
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
