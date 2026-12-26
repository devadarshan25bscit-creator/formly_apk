import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/datasources/directory_form_seed.dart';
import '../../domain/entities/notification_entity.dart';
import '../controllers/document_checklist_controller.dart';
import '../controllers/guide_progress_controller.dart';
import '../controllers/notifications_controller.dart';
import '../controllers/saved_guides_controller.dart';
import 'document_checklist_page.dart';
import 'form_detail_page.dart';

enum _NotificationFilter {
  all,
  unread,
  checklist,
  savedGuide,
  announcement,
  customReminder,
}

/// Notifications & Reminders center surfacing incomplete checklists,
/// saved guide reminders, verified announcements, and custom reminders.
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({
    super.key,
    required this.notificationsController,
    required this.checklistController,
    required this.savedGuidesController,
    this.guideProgressController,
    this.onStartTemplateId,
  });

  final NotificationsController notificationsController;
  final DocumentChecklistController checklistController;
  final SavedGuidesController savedGuidesController;
  final GuideProgressController? guideProgressController;
  final ValueChanged<String>? onStartTemplateId;

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  _NotificationFilter _filter = _NotificationFilter.all;

  List<AppNotificationEntity> _applyFilter(List<AppNotificationEntity> items) {
    return items.where((item) {
      return switch (_filter) {
        _NotificationFilter.all => true,
        _NotificationFilter.unread => !item.isRead,
        _NotificationFilter.checklist =>
          item.type == NotificationType.checklist,
        _NotificationFilter.savedGuide =>
          item.type == NotificationType.savedGuide,
        _NotificationFilter.announcement =>
          item.type == NotificationType.announcement,
        _NotificationFilter.customReminder =>
          item.type == NotificationType.customReminder,
      };
    }).toList();
  }

  Future<void> _openNotification(AppNotificationEntity item) async {
    await widget.notificationsController.markRead(item.id);
    if (!mounted) return;

    if (item.type == NotificationType.checklist) {
      Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => DocumentChecklistPage(
            checklistController: widget.checklistController,
            initialFormId: item.linkedFormId,
          ),
        ),
      );
      return;
    }

    if (item.linkedFormId != null) {
      final form = DirectoryFormSeed.forms
          .where((f) => f.id == item.linkedFormId)
          .firstOrNull;
      if (form != null) {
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
    }
  }

  Future<void> _showAddReminderDialog() async {
    final result = await showDialog<({String title, String note, DateTime due})>(
      context: context,
      builder: (_) => const _AddReminderDialog(),
    );

    if (result != null && result.title.isNotEmpty) {
      await widget.notificationsController.addReminder(
        title: result.title,
        note: result.note,
        dueDate: result.due,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Reminder saved: "${result.title}".')),
        );
      }
    }
  }

  void _showPreferencesSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => ListenableBuilder(
        listenable: widget.notificationsController,
        builder: (context, _) {
          final ctrl = widget.notificationsController;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.xs,
                AppSpacing.xl,
                AppSpacing.xl,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Notification Preferences',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Incomplete Checklists'),
                    subtitle:
                        const Text('Remind when checked docs are still pending'),
                    value: ctrl.checklistAlertsEnabled,
                    onChanged: ctrl.setChecklistAlertsEnabled,
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Saved Guide Reminders'),
                    subtitle:
                        const Text('Keep active bookmarked guides top of mind'),
                    value: ctrl.savedGuideAlertsEnabled,
                    onChanged: ctrl.setSavedGuideAlertsEnabled,
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Verified Announcements'),
                    subtitle:
                        const Text('Official Formly guide updates & notices'),
                    value: ctrl.announcementsEnabled,
                    onChanged: ctrl.setAnnouncementsEnabled,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.notificationsController,
        widget.checklistController,
        widget.savedGuidesController,
      ]),
      builder: (context, _) {
        final feed = widget.notificationsController.buildFeed(
          checklistController: widget.checklistController,
          savedGuidesController: widget.savedGuidesController,
        );
        final unread = feed.where((item) => !item.isRead).length;
        final visible = _applyFilter(feed);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Notifications'),
            actions: [
              if (unread > 0)
                TextButton(
                  onPressed: () {
                    widget.notificationsController
                        .markAllRead(feed.map((e) => e.id));
                  },
                  child: const Text('Mark all read'),
                ),
              IconButton(
                tooltip: 'Notification preferences',
                icon: const Icon(Icons.tune_rounded),
                onPressed: _showPreferencesSheet,
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _showAddReminderDialog,
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
            icon: const Icon(Icons.add_alarm_rounded),
            label: const Text('Add Reminder'),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              96,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppConstants.maxWizardWidth,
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
                              Icons.notifications_active_outlined,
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
                                  unread == 0
                                      ? 'All Caught Up'
                                      : '$unread Unread Update${unread == 1 ? '' : 's'}',
                                  style:
                                      theme.textTheme.headlineSmall?.copyWith(
                                    color: AppColors.white,
                                  ),
                                ),
                                Text(
                                  '${feed.length} total alerts · checklists, saved guides & verified notices',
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

                    // Filter chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final entry in const [
                            (_NotificationFilter.all, 'All'),
                            (_NotificationFilter.unread, 'Unread'),
                            (_NotificationFilter.checklist, 'Checklists'),
                            (_NotificationFilter.savedGuide, 'Saved Guides'),
                            (_NotificationFilter.announcement, 'Verified'),
                            (_NotificationFilter.customReminder, 'Reminders'),
                          ]) ...[
                            FilterChip(
                              label: Text(entry.$2),
                              selected: _filter == entry.$1,
                              onSelected: (_) =>
                                  setState(() => _filter = entry.$1),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    if (visible.isEmpty)
                      EmptyStateView(
                        icon: Icons.notifications_off_outlined,
                        title: 'No notifications here',
                        subtitle: _filter == _NotificationFilter.all
                            ? 'Add a personal reminder or start a checklist to see updates.'
                            : 'Switch back to All to see every alert and announcement.',
                        actionLabel: _filter == _NotificationFilter.all
                            ? 'Add Reminder'
                            : 'Show All',
                        onAction: _filter == _NotificationFilter.all
                            ? _showAddReminderDialog
                            : () => setState(
                                  () => _filter = _NotificationFilter.all,
                                ),
                      )
                    else
                      Column(
                        children: [
                          for (var i = 0; i < visible.length; i++) ...[
                            _NotificationCard(
                              item: visible[i],
                              onTap: () => _openNotification(visible[i]),
                              onDismiss: () {
                                widget.notificationsController
                                    .dismiss(visible[i].id);
                              },
                            ),
                            if (i < visible.length - 1)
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
      },
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.item,
    required this.onTap,
    required this.onDismiss,
  });

  final AppNotificationEntity item;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final (icon, accent) = switch (item.type) {
      NotificationType.checklist => (
          Icons.checklist_rounded,
          AppColors.warning,
        ),
      NotificationType.savedGuide => (
          Icons.bookmark_rounded,
          AppColors.navyMedium,
        ),
      NotificationType.announcement => (
          Icons.verified_rounded,
          AppColors.success,
        ),
      NotificationType.customReminder => (
          Icons.alarm_rounded,
          AppColors.navyPrimary,
        ),
    };
    final fgAccent =
        isDark ? Color.lerp(accent, Colors.white, 0.52)! : accent;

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
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: isDark ? 0.25 : 0.12),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Icon(icon, color: fgAccent, size: 21),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (!item.isRead) ...[
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: colorScheme.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Expanded(
                          child: Text(
                            item.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontSize: 14.5,
                              fontWeight: item.isRead
                                  ? FontWeight.w500
                                  : FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.body,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        StatusBadge(
                          label: item.type.displayName,
                          color: accent,
                          icon: item.isVerified ? Icons.verified_rounded : null,
                        ),
                        Text(
                          item.timestampLabel,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Dismiss',
                onPressed: onDismiss,
                icon: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddReminderDialog extends StatefulWidget {
  const _AddReminderDialog();

  @override
  State<_AddReminderDialog> createState() => _AddReminderDialogState();
}

class _AddReminderDialogState extends State<_AddReminderDialog> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Reminder'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _titleController,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Reminder title',
              hintText: 'e.g. Upload electricity bill',
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _noteController,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Note (optional)',
              hintText: 'Any extra detail to remember',
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _selectedDate,
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (picked != null && mounted) {
                setState(() => _selectedDate = picked);
              }
            },
            icon: const Icon(Icons.calendar_today_outlined, size: 17),
            label: Text('Due: ${DateFormatter.formatDate(_selectedDate)}'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop((
            title: _titleController.text.trim(),
            note: _noteController.text.trim(),
            due: _selectedDate,
          )),
          child: const Text('Save Reminder'),
        ),
      ],
    );
  }
}
