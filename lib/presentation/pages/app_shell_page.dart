import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/theme_controller.dart';
import '../../domain/entities/form_submission_entity.dart';
import '../../domain/entities/form_template_entity.dart';
import '../controllers/auth_controller.dart';
import '../controllers/document_checklist_controller.dart';
import '../controllers/guide_progress_controller.dart';
import '../controllers/help_center_controller.dart';
import '../controllers/notifications_controller.dart';
import '../controllers/quiz_score_controller.dart';
import '../controllers/saved_guides_controller.dart';
import '../controllers/sync_controller.dart';
import '../controllers/home_controller.dart';
import '../controllers/search_history_controller.dart';
import '../widgets/formly_logo.dart';
import 'explore_forms_page.dart';
import 'form_directory_page.dart';
import 'form_wizard_page.dart';
import 'history_page.dart';
import 'notifications_page.dart';
import 'profile_page.dart';
import 'saved_guides_page.dart';
import 'submission_detail_page.dart';

/// Root responsive navigation shell using Material 3 NavigationBar / NavigationRail.
class AppShellPage extends StatefulWidget {
  const AppShellPage({
    super.key,
    required this.homeController,
    required this.themeController,
    required this.authController,
    required this.searchHistoryController,
    required this.guideProgressController,
    required this.checklistController,
    required this.quizScoreController,
    required this.savedGuidesController,
    required this.notificationsController,
    required this.helpCenterController,
    required this.syncController,
    required this.onSignedOut,
  });

  final HomeController homeController;
  final ThemeController themeController;
  final AuthController authController;
  final SearchHistoryController searchHistoryController;
  final GuideProgressController guideProgressController;
  final DocumentChecklistController checklistController;
  final QuizScoreController quizScoreController;
  final SavedGuidesController savedGuidesController;
  final NotificationsController notificationsController;
  final HelpCenterController helpCenterController;
  final SyncController syncController;
  final VoidCallback onSignedOut;

  @override
  State<AppShellPage> createState() => _AppShellPageState();
}

class _AppShellPageState extends State<AppShellPage> {
  int _selectedIndex = 0;

  Future<void> _openWizard(FormTemplateEntity template) async {
    final result = await Navigator.of(context).push<FormSubmissionEntity>(
      MaterialPageRoute(
        builder: (_) => FormWizardPage(
          template: template,
          onSubmit: widget.homeController.addSubmission,
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() => _selectedIndex = 2);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${result.templateTitle} saved to History.'),
          action: SnackBarAction(
            label: 'View',
            onPressed: () => _openSubmissionDetail(result),
          ),
        ),
      );
    }
  }

  void _openNotifications() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => NotificationsPage(
          notificationsController: widget.notificationsController,
          checklistController: widget.checklistController,
          savedGuidesController: widget.savedGuidesController,
          guideProgressController: widget.guideProgressController,
          onStartTemplateId: (templateId) {
            final template =
                widget.homeController.findTemplateById(templateId);
            if (template != null) _openWizard(template);
          },
        ),
      ),
    );
  }

  void _openSavedGuides() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => SavedGuidesPage(
          savedGuidesController: widget.savedGuidesController,
          guideProgressController: widget.guideProgressController,
          checklistController: widget.checklistController,
          onStartTemplateId: (templateId) {
            final template =
                widget.homeController.findTemplateById(templateId);
            if (template != null) _openWizard(template);
          },
          onBrowseDirectory: () => setState(() => _selectedIndex = 1),
        ),
      ),
    );
  }

  Future<void> _openSubmissionDetail(FormSubmissionEntity submission) async {
    final template = widget.homeController.findTemplateById(
      submission.templateId,
    );
    final deleted = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => SubmissionDetailPage(
          submission: submission,
          template: template,
          onDelete: () => widget.homeController.removeSubmission(submission.id),
        ),
      ),
    );

    if (deleted == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Submission deleted.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide =
        MediaQuery.sizeOf(context).width >= AppConstants.wideBreakpoint;

    return ListenableBuilder(
      listenable: widget.homeController,
      builder: (context, _) {
        final historyCount = widget.homeController.submissions.length;

        final body = IndexedStack(
          index: _selectedIndex,
          children: [
            ExploreFormsPage(
              controller: widget.homeController,
              authController: widget.authController,
              guideProgressController: widget.guideProgressController,
              checklistController: widget.checklistController,
              quizScoreController: widget.quizScoreController,
              savedGuidesController: widget.savedGuidesController,
              onStartTemplate: _openWizard,
              onOpenHistory: () => setState(() => _selectedIndex = 2),
              onOpenDirectory: () => setState(() => _selectedIndex = 1),
            ),
            FormDirectoryPage(
              homeController: widget.homeController,
              searchHistoryController: widget.searchHistoryController,
              guideProgressController: widget.guideProgressController,
              checklistController: widget.checklistController,
              savedGuidesController: widget.savedGuidesController,
              onStartTemplate: _openWizard,
            ),
            HistoryPage(
              controller: widget.homeController,
              onOpenSubmission: _openSubmissionDetail,
              onExploreForms: () => setState(() => _selectedIndex = 0),
            ),
            ProfilePage(
              authController: widget.authController,
              homeController: widget.homeController,
              themeController: widget.themeController,
              savedGuidesController: widget.savedGuidesController,
              quizScoreController: widget.quizScoreController,
              checklistController: widget.checklistController,
              guideProgressController: widget.guideProgressController,
              syncController: widget.syncController,
              helpCenterController: widget.helpCenterController,
              onSignedOut: widget.onSignedOut,
              onOpenDirectory: () => setState(() => _selectedIndex = 1),
              onStartTemplateId: (templateId) {
                final template =
                    widget.homeController.findTemplateById(templateId);
                if (template != null) _openWizard(template);
              },
            ),
          ],
        );

        final destinations = [
          const NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.folder_copy_outlined),
            selectedIcon: Icon(Icons.folder_copy_rounded),
            label: 'Directory',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: historyCount > 0,
              label: Text('$historyCount'),
              child: const Icon(Icons.history_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: historyCount > 0,
              label: Text('$historyCount'),
              child: const Icon(Icons.history_rounded),
            ),
            label: 'History',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ];

        return Scaffold(
          appBar: isWide
              ? null
              : AppBar(
                  title: const Text(AppConstants.appName),
                  actions: [
                    ListenableBuilder(
                      listenable: Listenable.merge([
                        widget.notificationsController,
                        widget.checklistController,
                        widget.savedGuidesController,
                      ]),
                      builder: (context, _) {
                        final unread =
                            widget.notificationsController.unreadCount(
                          checklistController: widget.checklistController,
                          savedGuidesController: widget.savedGuidesController,
                        );
                        return IconButton(
                          tooltip: 'Notifications',
                          icon: Badge(
                            isLabelVisible: unread > 0,
                            label: Text('$unread'),
                            child: const Icon(Icons.notifications_outlined),
                          ),
                          onPressed: _openNotifications,
                        );
                      },
                    ),
                    ListenableBuilder(
                      listenable: widget.savedGuidesController,
                      builder: (context, _) {
                        final savedCount =
                            widget.savedGuidesController.savedCount;
                        return IconButton(
                          tooltip: 'Saved guides',
                          icon: Badge(
                            isLabelVisible: savedCount > 0,
                            label: Text('$savedCount'),
                            child: const Icon(Icons.bookmarks_outlined),
                          ),
                          onPressed: _openSavedGuides,
                        );
                      },
                    ),
                    ListenableBuilder(
                      listenable: widget.themeController,
                      builder: (context, _) {
                        final isDark =
                            Theme.of(context).brightness == Brightness.dark;
                        return IconButton(
                          tooltip: isDark
                              ? 'Switch to light mode'
                              : 'Switch to dark mode',
                          icon: Icon(
                            isDark
                                ? Icons.light_mode_outlined
                                : Icons.dark_mode_outlined,
                          ),
                          onPressed: () {
                            widget.themeController.setThemeMode(
                              isDark ? ThemeMode.light : ThemeMode.dark,
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
          body: isWide
              ? Row(
                  children: [
                    NavigationRail(
                      selectedIndex: _selectedIndex,
                      onDestinationSelected: (index) {
                        setState(() => _selectedIndex = index);
                      },
                      leading: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: FormlyLogo(size: 44),
                      ),
                      trailing: Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: ListenableBuilder(
                              listenable: widget.themeController,
                              builder: (context, _) {
                                final isDark = Theme.of(context).brightness ==
                                    Brightness.dark;
                                return IconButton(
                                  tooltip: isDark
                                      ? 'Switch to light mode'
                                      : 'Switch to dark mode',
                                  icon: Icon(
                                    isDark
                                        ? Icons.light_mode_outlined
                                        : Icons.dark_mode_outlined,
                                  ),
                                  onPressed: () {
                                    widget.themeController.setThemeMode(
                                      isDark ? ThemeMode.light : ThemeMode.dark,
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                      destinations: [
                        const NavigationRailDestination(
                          icon: Icon(Icons.explore_outlined),
                          selectedIcon: Icon(Icons.explore_rounded),
                          label: Text('Home'),
                        ),
                        const NavigationRailDestination(
                          icon: Icon(Icons.folder_copy_outlined),
                          selectedIcon: Icon(Icons.folder_copy_rounded),
                          label: Text('Directory'),
                        ),
                        NavigationRailDestination(
                          icon: Badge(
                            isLabelVisible: historyCount > 0,
                            label: Text('$historyCount'),
                            child: const Icon(Icons.history_outlined),
                          ),
                          selectedIcon: Badge(
                            isLabelVisible: historyCount > 0,
                            label: Text('$historyCount'),
                            child: const Icon(Icons.history_rounded),
                          ),
                          label: const Text('History'),
                        ),
                        const NavigationRailDestination(
                          icon: Icon(Icons.person_outline_rounded),
                          selectedIcon: Icon(Icons.person_rounded),
                          label: Text('Profile'),
                        ),
                      ],
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: SafeArea(child: body)),
                  ],
                )
              : body,
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (index) {
                    setState(() => _selectedIndex = index);
                  },
                  destinations: destinations,
                ),
        );
      },
    );
  }
}
