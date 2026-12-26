import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/localization/app_strings.dart';
import '../../core/localization/language_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/responsive_layout.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/widgets/language_selector_sheet.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/datasources/directory_form_seed.dart';
import '../../data/datasources/quiz_seed.dart';
import '../../domain/entities/quiz_entity.dart';
import '../controllers/auth_controller.dart';
import '../controllers/document_checklist_controller.dart';
import '../controllers/guide_progress_controller.dart';
import '../controllers/help_center_controller.dart';
import '../controllers/home_controller.dart';
import '../controllers/quiz_score_controller.dart';
import '../controllers/saved_guides_controller.dart';
import '../controllers/sync_controller.dart';
import 'form_detail_page.dart';
import 'help_center_page.dart';
import 'quizzes_page.dart';
import 'saved_guides_page.dart';
import 'settings_page.dart';

/// Unified Profile page combining personal details, saved guides, quiz scores,
/// quick settings, and logout functionality.
class ProfilePage extends StatelessWidget {
  const ProfilePage({
    super.key,
    required this.authController,
    required this.homeController,
    required this.themeController,
    required this.savedGuidesController,
    required this.quizScoreController,
    required this.checklistController,
    required this.guideProgressController,
    required this.syncController,
    this.helpCenterController,
    this.languageController,
    required this.onSignedOut,
    required this.onOpenDirectory,
    required this.onStartTemplateId,
  });

  final AuthController authController;
  final HomeController homeController;
  final ThemeController themeController;
  final SavedGuidesController savedGuidesController;
  final QuizScoreController quizScoreController;
  final DocumentChecklistController checklistController;
  final GuideProgressController guideProgressController;
  final SyncController syncController;
  final HelpCenterController? helpCenterController;
  final LanguageController? languageController;
  final VoidCallback onSignedOut;
  final VoidCallback onOpenDirectory;
  final ValueChanged<String> onStartTemplateId;

  Future<void> _confirmLogout(BuildContext context, bool isGuest) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isGuest ? 'Exit guest mode?' : 'Log out of Formly?'),
        content: Text(
          isGuest
              ? 'You will return to the login screen. Your saved local progress remains on this device.'
              : 'You will be signed out and returned to the login screen.',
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
            child: Text(isGuest ? 'Exit Guest' : 'Log Out'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await authController.signOut();
      onSignedOut();
    }
  }

  void _openSavedGuides(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => SavedGuidesPage(
          savedGuidesController: savedGuidesController,
          guideProgressController: guideProgressController,
          checklistController: checklistController,
          onStartTemplateId: onStartTemplateId,
          onBrowseDirectory: onOpenDirectory,
        ),
      ),
    );
  }

  void _openQuizzes(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => QuizzesPage(scoreController: quizScoreController),
      ),
    );
  }

  void _openFullSettings(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: SettingsPage(
            themeController: themeController,
            homeController: homeController,
            authController: authController,
            syncController: syncController,
            onSignedOut: onSignedOut,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return ListenableBuilder(
      listenable: Listenable.merge([
        authController,
        savedGuidesController,
        quizScoreController,
        checklistController,
        themeController,
        syncController,
        ?languageController,
      ]),
      builder: (context, _) {
        final strings = AppStrings.of(
          languageController?.language ?? AppLanguage.english,
        );
        final user = authController.currentUser;
        final isGuest = user?.isGuest ?? true;
        final savedCount = savedGuidesController.savedCount;
        final docsChecked = checklistController.totalCheckedCount;
        final quizzesPassed = quizScoreController.quizzesPassedCount;
        final savedPreview = DirectoryFormSeed.forms
            .where((form) => savedGuidesController.isSaved(form.id))
            .take(3)
            .toList();

        final isNarrow = ResponsiveLayout.isNarrowPhone(context);
        return SingleChildScrollView(
          padding: ResponsiveLayout.screenPaddingOf(context),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.maxWizardWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Personal Details Header Card
                  Container(
                    padding: EdgeInsets.all(
                      isNarrow ? AppSpacing.md : AppSpacing.xl,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? const [Color(0xFF0F213B), Color(0xFF1A365D)]
                            : const [AppColors.navyDeep, AppColors.navyMedium],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                      border: Border.all(
                        color:
                            isDark ? AppColors.darkBorder : Colors.transparent,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                color: AppColors.white.withValues(alpha: 0.18),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color:
                                      AppColors.white.withValues(alpha: 0.35),
                                  width: 1.5,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                user?.initials ?? 'G',
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user?.fullName ?? 'Guest',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        theme.textTheme.headlineSmall?.copyWith(
                                      color: AppColors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    isGuest
                                        ? 'Guest account · local workspace'
                                        : (user?.email ?? ''),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: AppColors.white
                                          .withValues(alpha: 0.84),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  StatusBadge(
                                    label: isGuest
                                        ? 'Guest Mode'
                                        : (authController.usingFirebase
                                            ? 'Firebase Verified'
                                            : 'Signed In'),
                                    color: AppColors.white,
                                    icon: isGuest
                                        ? Icons.person_outline_rounded
                                        : Icons.verified_user_outlined,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final textScale =
                                ResponsiveLayout.textScaleOf(context);
                            final stats = [
                              _ProfileStatBox(
                                value: '$savedCount',
                                label: 'Saved Guides',
                              ),
                              _ProfileStatBox(
                                value:
                                    '$quizzesPassed/${QuizSeed.quizzes.length}',
                                label: 'Quizzes Passed',
                              ),
                              _ProfileStatBox(
                                value: '$docsChecked',
                                label: 'Docs Ready',
                              ),
                            ];

                            if (constraints.maxWidth < 300 &&
                                textScale >= 1.35) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (var i = 0; i < stats.length; i++) ...[
                                    stats[i],
                                    if (i < stats.length - 1)
                                      const SizedBox(height: AppSpacing.xs),
                                  ],
                                ],
                              );
                            }

                            return Row(
                              children: [
                                Expanded(child: stats[0]),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(child: stats[1]),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(child: stats[2]),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // 2. Saved Guides Section
                  Card(
                    child: Padding(
                      padding: AppSpacing.cardPadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: AppSpacing.xs,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.bookmarks_outlined,
                                      color: colorScheme.primary,
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    Flexible(
                                      child: Text(
                                        'Saved Guides',
                                        style: theme.textTheme.titleMedium,
                                      ),
                                    ),
                                  ],
                                ),
                                TextButton(
                                  onPressed: () => _openSavedGuides(context),
                                  child: const Text('View All'),
                                ),
                              ],
                            ),
                          ),
                          const Divider(height: 18),
                          if (savedPreview.isEmpty)
                            Text(
                              'No guides bookmarked yet. Save any form from the Directory to access it quickly here.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            )
                          else
                            for (var i = 0; i < savedPreview.length; i++) ...[
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                dense: true,
                                leading: Icon(
                                  savedPreview[i].icon,
                                  color: colorScheme.primary,
                                ),
                                title: Text(savedPreview[i].title),
                                subtitle: Text(
                                  savedGuidesController
                                      .collectionFor(savedPreview[i].id),
                                ),
                                trailing: const Icon(
                                  Icons.chevron_right_rounded,
                                  size: 20,
                                ),
                                onTap: () {
                                  Navigator.of(context).push<void>(
                                    MaterialPageRoute(
                                      builder: (_) => FormDetailPage(
                                        form: savedPreview[i],
                                        guideProgressController:
                                            guideProgressController,
                                        checklistController:
                                            checklistController,
                                        savedGuidesController:
                                            savedGuidesController,
                                        onStartWizard: () => onStartTemplateId(
                                          savedPreview[i].linkedTemplateId,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                              if (i < savedPreview.length - 1)
                                const Divider(height: 1),
                            ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // 3. Quiz Scores Section
                  Card(
                    child: Padding(
                      padding: AppSpacing.cardPadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: AppSpacing.xs,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.emoji_events_outlined,
                                      color: colorScheme.primary,
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    Flexible(
                                      child: Text(
                                        'Quiz Scores',
                                        style: theme.textTheme.titleMedium,
                                      ),
                                    ),
                                  ],
                                ),
                                TextButton(
                                  onPressed: () => _openQuizzes(context),
                                  child: const Text('Practice'),
                                ),
                              ],
                            ),
                          ),
                          const Divider(height: 18),
                          for (var i = 0; i < QuizSeed.quizzes.length; i++) ...[
                            _QuizScoreRow(
                              title: QuizSeed.quizzes[i].title,
                              record: quizScoreController
                                  .recordFor(QuizSeed.quizzes[i].id),
                            ),
                            if (i < QuizSeed.quizzes.length - 1)
                              const SizedBox(height: AppSpacing.sm),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // 4. Quick Settings Section
                  Card(
                    child: Padding(
                      padding: AppSpacing.cardPadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: AppSpacing.xs,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.settings_outlined,
                                      color: colorScheme.primary,
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    Flexible(
                                      child: Text(
                                        'Settings',
                                        style: theme.textTheme.titleMedium,
                                      ),
                                    ),
                                  ],
                                ),
                                TextButton(
                                  onPressed: () => _openFullSettings(context),
                                  child: const Text('All Settings'),
                                ),
                              ],
                            ),
                          ),
                          const Divider(height: 18),
                          Text(
                            'Theme Mode',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<ThemeMode>(
                              segments: const [
                                ButtonSegment(
                                  value: ThemeMode.system,
                                  label: Text(
                                    'System',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                ButtonSegment(
                                  value: ThemeMode.light,
                                  label: Text(
                                    'Light',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                ButtonSegment(
                                  value: ThemeMode.dark,
                                  label: Text(
                                    'Dark',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                              selected: {themeController.themeMode},
                              onSelectionChanged: (selection) {
                                themeController.setThemeMode(selection.first);
                              },
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              syncController.isCloudConnected
                                  ? Icons.cloud_done_outlined
                                  : Icons.cloud_off_outlined,
                              color: syncController.isCloudConnected
                                  ? AppColors.success
                                  : colorScheme.primary,
                            ),
                            title: const Text('Cloud Sync'),
                            subtitle: Text(
                              syncController.isCloudConnected
                                  ? 'Connected to Firebase'
                                  : 'Local offline mode',
                            ),
                            trailing: const Icon(
                              Icons.chevron_right_rounded,
                              size: 20,
                            ),
                            onTap: () => _openFullSettings(context),
                          ),
                          if (languageController != null) ...[
                            const Divider(height: 1),
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                              leading: Icon(
                                Icons.translate_rounded,
                                color: colorScheme.primary,
                              ),
                              title: Text(strings.languageTitle),
                              subtitle: Text(
                                '${languageController!.language.nativeName} (${languageController!.language.englishName})',
                              ),
                              trailing: const Icon(
                                Icons.chevron_right_rounded,
                                size: 20,
                              ),
                              onTap: () {
                                showLanguageSelectorSheet(
                                  context: context,
                                  languageController: languageController!,
                                );
                              },
                            ),
                          ],
                          if (helpCenterController != null) ...[
                            const Divider(height: 1),
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                              leading: Icon(
                                Icons.help_outline_rounded,
                                color: colorScheme.primary,
                              ),
                              title: const Text('Help Centre'),
                              subtitle: const Text(
                                'FAQs, support, feedback & reports',
                              ),
                              trailing: const Icon(
                                Icons.chevron_right_rounded,
                                size: 20,
                              ),
                              onTap: () {
                                Navigator.of(context).push<void>(
                                  MaterialPageRoute(
                                    builder: (_) => HelpCenterPage(
                                      helpController: helpCenterController!,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // 5. Logout Button
                  OutlinedButton.icon(
                    onPressed: () => _confirmLogout(context, isGuest),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colorScheme.error,
                      side: BorderSide(
                        color: colorScheme.error.withValues(alpha: 0.45),
                      ),
                    ),
                    icon: Icon(
                      isGuest ? Icons.login_rounded : Icons.logout_rounded,
                      size: 19,
                    ),
                    label: Text(isGuest ? strings.exitGuest : strings.logOut),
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

class _ProfileStatBox extends StatelessWidget {
  const _ProfileStatBox({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: AppColors.white,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.8),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuizScoreRow extends StatelessWidget {
  const _QuizScoreRow({
    required this.title,
    required this.record,
  });

  final String title;
  final QuizRecord? record;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final rec = record;
    final hasRecord = rec != null;
    final double ratio = hasRecord
        ? (rec.totalQuestions == 0
            ? 0.0
            : (rec.bestScore / rec.totalQuestions).clamp(0.0, 1.0))
        : 0.0;
    final scoreLabel = hasRecord
        ? '${rec.bestScore}/${rec.totalQuestions}'
        : 'Not tried';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              scoreLabel,
              style: theme.textTheme.labelSmall?.copyWith(
                color: hasRecord
                    ? (ratio >= 0.6 ? AppColors.success : AppColors.warning)
                    : colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 6,
            backgroundColor: colorScheme.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation<Color>(
              ratio >= 0.6 ? AppColors.success : colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }
}
