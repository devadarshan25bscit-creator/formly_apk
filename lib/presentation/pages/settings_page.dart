import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../controllers/auth_controller.dart';
import '../controllers/home_controller.dart';
import '../controllers/sync_controller.dart';
import 'onboarding_page.dart';

/// Application settings: theme preference, local storage, and app info.
class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.themeController,
    required this.homeController,
    required this.authController,
    this.syncController,
    required this.onSignedOut,
  });

  final ThemeController themeController;
  final HomeController homeController;
  final AuthController authController;
  final SyncController? syncController;
  final VoidCallback onSignedOut;

  Future<void> _confirmClearAll(BuildContext context) async {
    final count = homeController.submissions.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all history?'),
        content: Text(
          'This will permanently delete all $count saved submission${count == 1 ? '' : 's'} from this device.',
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
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await homeController.clearAllSubmissions();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All submissions cleared.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final count = homeController.submissions.length;

    return SingleChildScrollView(
      padding: AppSpacing.screenPadding,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppConstants.maxWizardWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                title: 'Settings',
                subtitle: 'Manage your account, appearance, and offline storage.',
              ),
              const SizedBox(height: 20),
              ListenableBuilder(
                listenable: authController,
                builder: (context, _) {
                  final user = authController.currentUser;
                  final isGuest = user?.isGuest ?? true;
                  return Card(
                    child: Padding(
                      padding: AppSpacing.cardPadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: colorScheme.primaryContainer,
                                child: Text(
                                  user?.initials ?? 'G',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: colorScheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      user?.fullName ?? 'Guest',
                                      style: theme.textTheme.titleMedium,
                                    ),
                                    Text(
                                      isGuest
                                          ? 'Browsing locally without an account'
                                          : (user?.email ?? ''),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              StatusBadge(
                                label: isGuest ? 'Guest' : 'Signed In',
                                color: isGuest
                                    ? colorScheme.secondary
                                    : colorScheme.primary,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          OutlinedButton.icon(
                            onPressed: () async {
                              await authController.signOut();
                              onSignedOut();
                            },
                            icon: Icon(
                              isGuest
                                  ? Icons.login_rounded
                                  : Icons.logout_rounded,
                              size: 18,
                            ),
                            label: Text(
                              isGuest ? 'Sign In or Create Account' : 'Sign Out',
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              if (syncController != null) ...[
                ListenableBuilder(
                  listenable: syncController!,
                  builder: (context, _) {
                    final sync = syncController!;
                    final connected = sync.isCloudConnected;
                    return Card(
                      child: Padding(
                        padding: AppSpacing.cardPadding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  connected
                                      ? Icons.cloud_done_outlined
                                      : Icons.cloud_off_outlined,
                                  color: connected
                                      ? AppColors.success
                                      : colorScheme.primary,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Firebase Cloud Sync',
                                    style: theme.textTheme.titleMedium,
                                  ),
                                ),
                                StatusBadge(
                                  label: connected ? 'Connected' : 'Local Mode',
                                  color: connected
                                      ? AppColors.success
                                      : colorScheme.secondary,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              sync.statusMessage,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            if (sync.lastSyncedAt != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Last synced: ${DateFormatter.formatDateTime(sync.lastSyncedAt!)}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.primary,
                                ),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.md),
                            OutlinedButton.icon(
                              onPressed: sync.isSyncing
                                  ? null
                                  : () async {
                                      await sync.syncNow();
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(sync.statusMessage),
                                        ),
                                      );
                                    },
                              icon: sync.isSyncing
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.sync_rounded, size: 18),
                              label: Text(
                                sync.isSyncing ? 'Syncing...' : 'Sync Now',
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
              ],
              Card(
                child: Padding(
                  padding: AppSpacing.cardPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.palette_outlined, color: colorScheme.primary),
                          const SizedBox(width: 10),
                          Text('Appearance', style: theme.textTheme.titleMedium),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Choose how Formly adapts to your device theme.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ListenableBuilder(
                        listenable: themeController,
                        builder: (context, _) {
                          return SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<ThemeMode>(
                              segments: const [
                                ButtonSegment(
                                  value: ThemeMode.system,
                                  label: Text('System'),
                                  icon: Icon(Icons.brightness_auto_outlined),
                                ),
                                ButtonSegment(
                                  value: ThemeMode.light,
                                  label: Text('Light'),
                                  icon: Icon(Icons.light_mode_outlined),
                                ),
                                ButtonSegment(
                                  value: ThemeMode.dark,
                                  label: Text('Dark'),
                                  icon: Icon(Icons.dark_mode_outlined),
                                ),
                              ],
                              selected: {themeController.themeMode},
                              onSelectionChanged: (selection) {
                                themeController.setThemeMode(selection.first);
                              },
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.storage_outlined, color: colorScheme.secondary),
                          const SizedBox(width: 10),
                          Text(
                            'Offline Storage',
                            style: theme.textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$count saved submission${count == 1 ? '' : 's'} stored locally using SharedPreferences.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed:
                            count == 0 ? null : () => _confirmClearAll(context),
                        icon: const Icon(Icons.delete_sweep_outlined, size: 19),
                        label: const Text('Clear Submission History'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info_outline_rounded, color: colorScheme.primary),
                          const SizedBox(width: 10),
                          Text('About Formly', style: theme.textTheme.titleMedium),
                        ],
                      ),
                      const Divider(height: 22),
                      _InfoRow(label: 'Version', value: AppConstants.appVersion),
                      const SizedBox(height: 8),
                      const _InfoRow(
                        label: 'Architecture',
                        value: 'Clean Architecture (core / data / domain / presentation)',
                      ),
                      const SizedBox(height: 8),
                      const _InfoRow(
                        label: 'Design System',
                        value: 'Material 3 · Navy, White & Light Grey · Poppins',
                      ),
                      const SizedBox(height: AppSpacing.md),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push<void>(
                            MaterialPageRoute(
                              builder: (_) => OnboardingPage(
                                onComplete: () async {},
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.slideshow_rounded, size: 19),
                        label: const Text('View Onboarding Tour'),
                      ),
                    ],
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

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 108,
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
