import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/datasources/sample_form_seed.dart';
import '../../domain/entities/directory_form_entity.dart';
import '../controllers/document_checklist_controller.dart';
import '../controllers/guide_progress_controller.dart';
import '../controllers/saved_guides_controller.dart';
import 'document_checklist_page.dart';
import 'interactive_guide_page.dart';
import 'sample_forms_page.dart';

/// Full detailed guide page displaying Purpose, Eligibility, Required Documents
/// (interactive checklist), Fees & Processing, Instructions, and Official Links.
class FormDetailPage extends StatefulWidget {
  const FormDetailPage({
    super.key,
    required this.form,
    this.guideProgressController,
    this.checklistController,
    this.savedGuidesController,
    this.onStartWizard,
  });

  final DirectoryFormEntity form;
  final GuideProgressController? guideProgressController;
  final DocumentChecklistController? checklistController;
  final SavedGuidesController? savedGuidesController;
  final VoidCallback? onStartWizard;

  @override
  State<FormDetailPage> createState() => _FormDetailPageState();
}

class _FormDetailPageState extends State<FormDetailPage> {
  final Set<int> _checkedDocs = {};

  Future<void> _copyLink(OfficialLinkEntity link) async {
    await Clipboard.setData(ClipboardData(text: link.url));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied link: ${link.label}'),
      ),
    );
  }

  void _openInteractiveGuide() {
    final controller = widget.guideProgressController;
    if (controller == null) return;
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => InteractiveGuidePage(
          guideId: widget.form.id,
          title: widget.form.title,
          categoryLabel: widget.form.categoryLabel,
          steps: widget.form.instructions,
          accentColor: widget.form.accentColor,
          progressController: controller,
          onStartWizard: widget.onStartWizard,
          tips: const [
            'Double-check spelling of names and ID numbers against your proof documents.',
            'Keep scanned PDFs or images clear, well-lit, and within portal file limits.',
            'Save your acknowledgement or reference number for tracking status later.',
            'Keep digital copies safely stored on your device or DigiLocker.',
          ],
        ),
      ),
    );
  }

  void _openMatchingSample() {
    for (final sample in SampleFormSeed.samples) {
      if (sample.linkedDirectoryFormId == widget.form.id) {
        Navigator.of(context).push<void>(
          MaterialPageRoute(
            builder: (_) => SampleFormDetailPage(sample: sample),
          ),
        );
        return;
      }
    }
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const SampleFormsPage()),
    );
  }

  void _openAllChecklists() {
    final controller = widget.checklistController;
    if (controller == null) return;
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => DocumentChecklistPage(
          checklistController: controller,
          initialFormId: widget.form.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final form = widget.form;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final accent = isDark
        ? Color.lerp(form.accentColor, Colors.white, 0.62)!
        : form.accentColor;

    final totalDocs = form.requiredDocuments.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(form.categoryLabel),
        actions: [
          if (widget.savedGuidesController != null)
            ListenableBuilder(
              listenable: widget.savedGuidesController!,
              builder: (context, _) {
                final isSaved = widget.savedGuidesController!.isSaved(form.id);
                return IconButton(
                  tooltip: isSaved ? 'Remove from Saved' : 'Save guide',
                  icon: Icon(
                    isSaved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    color: isSaved ? colorScheme.primary : null,
                  ),
                  onPressed: () async {
                    final savedNow =
                        await widget.savedGuidesController!.toggleSave(form.id);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          savedNow
                              ? 'Saved "${form.title}" to Saved Guides.'
                              : 'Removed "${form.title}" from Saved Guides.',
                        ),
                      ),
                    );
                  },
                );
              },
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: AppSpacing.screenPadding,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppConstants.maxWizardWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Hero Summary Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: isDark
                                ? const [Color(0xFF0F213B), Color(0xFF1A365D)]
                                : [AppColors.navyDeep, form.accentColor],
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    color:
                                        AppColors.white.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.radiusMd,
                                    ),
                                  ),
                                  child: Icon(
                                    form.icon,
                                    color: AppColors.white,
                                    size: 26,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm + 2),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        form.title,
                                        style: theme.textTheme.headlineSmall
                                            ?.copyWith(color: AppColors.white),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        form.description,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                          color: AppColors.white
                                              .withValues(alpha: 0.86),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: [
                                _HeroBadge(
                                  icon: Icons.schedule_rounded,
                                  label: '~${form.estimatedMinutes} min',
                                ),
                                _HeroBadge(
                                  icon: Icons.layers_outlined,
                                  label: '${form.stepCount} steps',
                                ),
                                _HeroBadge(
                                  icon: Icons.signal_cellular_alt_rounded,
                                  label: form.difficulty.displayName,
                                ),
                                _HeroBadge(
                                  icon: Icons.payments_outlined,
                                  label: form.feeAmount,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // 1. Purpose
                      _DetailSectionCard(
                        icon: Icons.flag_outlined,
                        title: 'Purpose',
                        accent: accent,
                        child: Text(
                          form.purpose,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // 2. Eligibility
                      _DetailSectionCard(
                        icon: Icons.verified_user_outlined,
                        title: 'Eligibility',
                        accent: accent,
                        child: Column(
                          children: [
                            for (var i = 0; i < form.eligibility.length; i++)
                              Padding(
                                padding: EdgeInsets.only(
                                  bottom:
                                      i == form.eligibility.length - 1 ? 0 : 10,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.check_circle_rounded,
                                      size: 18,
                                      color: accent,
                                    ),
                                    const SizedBox(width: AppSpacing.xs + 2),
                                    Expanded(
                                      child: Text(
                                        form.eligibility[i],
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // 3. Required Documents (interactive saved checklist)
                      Builder(
                        builder: (context) {
                          final persisted = widget.checklistController;

                          Widget buildCard(
                            bool Function(int) isChecked,
                            void Function(int) onToggle,
                            VoidCallback onMarkAll,
                            VoidCallback onReset,
                          ) {
                            final checked = [
                              for (var i = 0; i < totalDocs; i++)
                                if (isChecked(i)) i,
                            ].length;
                            final progress = totalDocs == 0
                                ? 0.0
                                : (checked / totalDocs).clamp(0.0, 1.0);
                            final allReady = totalDocs > 0 && checked >= totalDocs;

                            return _DetailSectionCard(
                              icon: Icons.folder_copy_outlined,
                              title: 'Required Documents',
                              accent: accent,
                              trailing: StatusBadge(
                                label: '$checked / $totalDocs ready',
                                color: allReady
                                    ? AppColors.success
                                    : form.accentColor,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            AppSpacing.radiusPill,
                                          ),
                                          child: TweenAnimationBuilder<double>(
                                            tween: Tween<double>(
                                              begin: 0,
                                              end: progress,
                                            ),
                                            duration: const Duration(
                                              milliseconds: 240,
                                            ),
                                            curve: Curves.easeOutCubic,
                                            builder: (context, value, _) =>
                                                LinearProgressIndicator(
                                              value: value,
                                              minHeight: 6,
                                              backgroundColor: colorScheme
                                                  .surfaceContainerHighest,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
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
                                        '${(progress * 100).round()}%',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          color: allReady
                                              ? AppColors.success
                                              : colorScheme.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  for (var i = 0; i < totalDocs; i++)
                                    CheckboxListTile(
                                      contentPadding: EdgeInsets.zero,
                                      controlAffinity:
                                          ListTileControlAffinity.leading,
                                      dense: true,
                                      activeColor: colorScheme.primary,
                                      value: isChecked(i),
                                      onChanged: (_) => onToggle(i),
                                      title: Text(
                                        form.requiredDocuments[i],
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                          decoration: isChecked(i)
                                              ? TextDecoration.lineThrough
                                              : null,
                                          color: isChecked(i)
                                              ? colorScheme.onSurfaceVariant
                                              : colorScheme.onSurface,
                                        ),
                                      ),
                                    ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Wrap(
                                    spacing: AppSpacing.xs,
                                    runSpacing: AppSpacing.xs,
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      if (persisted != null)
                                        TextButton.icon(
                                          onPressed: _openAllChecklists,
                                          icon: const Icon(
                                            Icons.playlist_add_check_rounded,
                                            size: 18,
                                          ),
                                          label: const Text('All Checklists'),
                                        ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (checked > 0)
                                            TextButton(
                                              onPressed: onReset,
                                              child: const Text('Reset'),
                                            ),
                                          if (!allReady)
                                            TextButton.icon(
                                              onPressed: onMarkAll,
                                              icon: const Icon(
                                                Icons.done_all_rounded,
                                                size: 17,
                                              ),
                                              label: const Text('Mark all'),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          }

                          if (persisted != null) {
                            return ListenableBuilder(
                              listenable: persisted,
                              builder: (context, _) => buildCard(
                                (i) => persisted.isChecked(form.id, i),
                                (i) => persisted.toggleDocument(form.id, i),
                                () => persisted.markAll(form.id, totalDocs),
                                () => persisted.resetChecklist(form.id),
                              ),
                            );
                          }

                          return buildCard(
                            (i) => _checkedDocs.contains(i),
                            (i) {
                              setState(() {
                                if (_checkedDocs.contains(i)) {
                                  _checkedDocs.remove(i);
                                } else {
                                  _checkedDocs.add(i);
                                }
                              });
                            },
                            () {
                              setState(() {
                                _checkedDocs
                                  ..clear()
                                  ..addAll(
                                    List.generate(totalDocs, (i) => i),
                                  );
                              });
                            },
                            () => setState(_checkedDocs.clear),
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // 4. Fees & Processing Time
                      _DetailSectionCard(
                        icon: Icons.payments_outlined,
                        title: 'Fees & Processing',
                        accent: accent,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _MetricBox(
                                    label: 'Application Fee',
                                    value: form.feeAmount,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: _MetricBox(
                                    label: 'Processing Time',
                                    value: form.processingTime,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              form.feeNote,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // 5. Step-by-Step Instructions
                      _DetailSectionCard(
                        icon: Icons.format_list_numbered_rounded,
                        title: 'Instructions',
                        accent: accent,
                        trailing: widget.guideProgressController != null
                            ? ListenableBuilder(
                                listenable: widget.guideProgressController!,
                                builder: (context, _) {
                                  final done = widget.guideProgressController!
                                      .completedCount(
                                    form.id,
                                    form.instructions.length,
                                  );
                                  final total = form.instructions.length;
                                  return StatusBadge(
                                    label: '$done / $total done',
                                    color: done == total
                                        ? AppColors.success
                                        : form.accentColor,
                                  );
                                },
                              )
                            : null,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = 0; i < form.instructions.length; i++)
                              Padding(
                                padding: EdgeInsets.only(
                                  bottom: i == form.instructions.length - 1
                                      ? 0
                                      : 12,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        color: colorScheme.primaryContainer,
                                        shape: BoxShape.circle,
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        '${i + 1}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: colorScheme.primary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.only(top: 1),
                                        child: Text(
                                          form.instructions[i],
                                          style: theme.textTheme.bodyMedium,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (widget.guideProgressController != null) ...[
                              const SizedBox(height: AppSpacing.md),
                              OutlinedButton.icon(
                                onPressed: _openInteractiveGuide,
                                icon: const Icon(
                                  Icons.play_circle_outline_rounded,
                                  size: 19,
                                ),
                                label: const Text('Start Step-by-Step Guide'),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              OutlinedButton.icon(
                                onPressed: _openMatchingSample,
                                icon: const Icon(
                                  Icons.menu_book_outlined,
                                  size: 18,
                                ),
                                label: const Text('View Sample Form'),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // 6. Official Links
                      _DetailSectionCard(
                        icon: Icons.public_rounded,
                        title: 'Official Links',
                        accent: accent,
                        child: Column(
                          children: [
                            for (var i = 0;
                                i < form.officialLinks.length;
                                i++) ...[
                              _OfficialLinkTile(
                                link: form.officialLinks[i],
                                onCopy: () => _copyLink(form.officialLinks[i]),
                              ),
                              if (i < form.officialLinks.length - 1)
                                const Divider(height: 16),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Sticky bottom CTA
          if (widget.onStartWizard != null)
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
                        onPressed: widget.onStartWizard,
                        icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                        label: const Text('Start Guided Wizard'),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HeroBadge extends StatelessWidget {
  const _HeroBadge({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(
          color: AppColors.white.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14.5, color: AppColors.white),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailSectionCard extends StatelessWidget {
  const _DetailSectionCard({
    required this.icon,
    required this.title,
    required this.accent,
    required this.child,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final Color accent;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: accent),
                const SizedBox(width: AppSpacing.xs + 2),
                Expanded(
                  child: Text(title, style: theme.textTheme.titleMedium),
                ),
                ?trailing,
              ],
            ),
            const Divider(height: 22),
            child,
          ],
        ),
      ),
    );
  }
}

class _MetricBox extends StatelessWidget {
  const _MetricBox({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              color: colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _OfficialLinkTile extends StatelessWidget {
  const _OfficialLinkTile({
    required this.link,
    required this.onCopy,
  });

  final OfficialLinkEntity link;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          ),
          child: Icon(
            Icons.link_rounded,
            size: 19,
            color: colorScheme.primary,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                link.label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                link.url,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.primary,
                ),
              ),
              if (link.note != null) ...[
                const SizedBox(height: 2),
                Text(
                  link.note!,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        IconButton(
          tooltip: 'Copy official link',
          onPressed: onCopy,
          icon: Icon(
            Icons.copy_rounded,
            size: 18,
            color: colorScheme.primary,
          ),
        ),
      ],
    );
  }
}
