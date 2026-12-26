import 'package:shared_preferences/shared_preferences.dart';

import '../core/localization/language_controller.dart';
import '../core/theme/theme_controller.dart';
import '../data/datasources/firestore_sync_service.dart';
import '../data/datasources/submission_local_datasource.dart';
import '../data/repositories/form_template_repository_impl.dart';
import '../data/repositories/submission_repository_impl.dart';
import '../domain/repositories/form_template_repository.dart';
import '../domain/repositories/submission_repository.dart';
import '../domain/usecases/clear_submissions.dart';
import '../domain/usecases/delete_submission.dart';
import '../domain/usecases/get_form_templates.dart';
import '../domain/usecases/get_submissions.dart';
import '../domain/usecases/save_submission.dart';
import '../presentation/controllers/auth_controller.dart';
import '../presentation/controllers/document_checklist_controller.dart';
import '../presentation/controllers/guide_progress_controller.dart';
import '../presentation/controllers/help_center_controller.dart';
import '../presentation/controllers/notifications_controller.dart';
import '../presentation/controllers/quiz_score_controller.dart';
import '../presentation/controllers/saved_guides_controller.dart';
import '../presentation/controllers/sync_controller.dart';
import '../presentation/controllers/home_controller.dart';
import '../presentation/controllers/onboarding_controller.dart';
import '../presentation/controllers/search_history_controller.dart';

/// Simple dependency injection container wiring Clean Architecture layers.
class ServiceLocator {
  ServiceLocator({
    required this.themeController,
    required this.languageController,
    required this.onboardingController,
    required this.authController,
    required this.searchHistoryController,
    required this.guideProgressController,
    required this.checklistController,
    required this.quizScoreController,
    required this.savedGuidesController,
    required this.notificationsController,
    required this.helpCenterController,
    required this.syncController,
    required this.templateRepository,
    required this.submissionRepository,
    required this.getFormTemplates,
    required this.getSubmissions,
    required this.saveSubmission,
    required this.deleteSubmission,
    required this.clearSubmissions,
    required this.homeController,
  });

  final ThemeController themeController;
  final LanguageController languageController;
  final OnboardingController onboardingController;
  final AuthController authController;
  final SearchHistoryController searchHistoryController;
  final GuideProgressController guideProgressController;
  final DocumentChecklistController checklistController;
  final QuizScoreController quizScoreController;
  final SavedGuidesController savedGuidesController;
  final NotificationsController notificationsController;
  final HelpCenterController helpCenterController;
  final SyncController syncController;
  final FormTemplateRepository templateRepository;
  final SubmissionRepository submissionRepository;
  final GetFormTemplates getFormTemplates;
  final GetSubmissions getSubmissions;
  final SaveSubmission saveSubmission;
  final DeleteSubmission deleteSubmission;
  final ClearSubmissions clearSubmissions;
  final HomeController homeController;

  /// Creates and initializes all application dependencies.
  static Future<ServiceLocator> create({SharedPreferences? prefs}) async {
    final sharedPrefs = prefs ?? await SharedPreferences.getInstance();

    final themeController = ThemeController(prefs: sharedPrefs);
    await themeController.load();

    final languageController = LanguageController(prefs: sharedPrefs);
    await languageController.load();

    final onboardingController = OnboardingController(prefs: sharedPrefs);
    await onboardingController.load();

    final authController = AuthController(prefs: sharedPrefs);
    await authController.load();

    final searchHistoryController = SearchHistoryController(prefs: sharedPrefs);
    await searchHistoryController.load();

    final guideProgressController = GuideProgressController(prefs: sharedPrefs);
    await guideProgressController.load();

    final checklistController =
        DocumentChecklistController(prefs: sharedPrefs);
    await checklistController.load();

    final quizScoreController = QuizScoreController(prefs: sharedPrefs);
    await quizScoreController.load();

    final savedGuidesController = SavedGuidesController(prefs: sharedPrefs);
    await savedGuidesController.load();

    final notificationsController = NotificationsController(prefs: sharedPrefs);
    await notificationsController.load();

    final helpCenterController = HelpCenterController(prefs: sharedPrefs);
    await helpCenterController.load();

    final syncController = SyncController(
      cloudRepository: FirestoreSyncService(),
      authController: authController,
      savedGuidesController: savedGuidesController,
      checklistController: checklistController,
      guideProgressController: guideProgressController,
      quizScoreController: quizScoreController,
    );

    final localDataSource = SharedPrefsSubmissionLocalDataSource(
      prefs: sharedPrefs,
    );
    const templateRepository = FormTemplateRepositoryImpl();
    final submissionRepository = SubmissionRepositoryImpl(localDataSource);

    final getFormTemplates = GetFormTemplates(templateRepository);
    final getSubmissions = GetSubmissions(submissionRepository);
    final saveSubmission = SaveSubmission(submissionRepository);
    final deleteSubmission = DeleteSubmission(submissionRepository);
    final clearSubmissions = ClearSubmissions(submissionRepository);

    final homeController = HomeController(
      getFormTemplates: getFormTemplates,
      getSubmissions: getSubmissions,
      saveSubmission: saveSubmission,
      deleteSubmission: deleteSubmission,
      clearSubmissions: clearSubmissions,
    );
    await homeController.initialize();

    return ServiceLocator(
      themeController: themeController,
      languageController: languageController,
      onboardingController: onboardingController,
      authController: authController,
      searchHistoryController: searchHistoryController,
      guideProgressController: guideProgressController,
      checklistController: checklistController,
      quizScoreController: quizScoreController,
      savedGuidesController: savedGuidesController,
      notificationsController: notificationsController,
      helpCenterController: helpCenterController,
      syncController: syncController,
      templateRepository: templateRepository,
      submissionRepository: submissionRepository,
      getFormTemplates: getFormTemplates,
      getSubmissions: getSubmissions,
      saveSubmission: saveSubmission,
      deleteSubmission: deleteSubmission,
      clearSubmissions: clearSubmissions,
      homeController: homeController,
    );
  }
}
