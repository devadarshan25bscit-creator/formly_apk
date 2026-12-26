/// Application-wide constants and storage keys.
class AppConstants {
  AppConstants._();

  static const String appName = 'Formly';
  static const String appTagline = 'forms made simple';
  static const String appVersion = '1.0.0';

  // Local storage keys
  static const String submissionsStorageKey = 'formly_submissions_v1';
  static const String themeModeStorageKey = 'formly_theme_mode_v1';
  static const String onboardingCompletedStorageKey =
      'formly_onboarding_completed_v1';
  static const String authSessionStorageKey = 'formly_auth_session_v1';
  static const String authUsersStorageKey = 'formly_auth_users_v1';
  static const String recentSearchesStorageKey = 'formly_recent_searches_v1';
  static const String guideProgressStorageKey = 'formly_guide_progress_v1';
  static const String documentChecklistStorageKey =
      'formly_document_checklists_v1';
  static const String quizScoresStorageKey = 'formly_quiz_scores_v1';
  static const String savedGuidesStorageKey = 'formly_saved_guides_v1';
  static const String notificationsStorageKey = 'formly_notifications_v1';
  static const String helpTicketsStorageKey = 'formly_help_tickets_v1';
  static const String appLanguageStorageKey = 'formly_app_language_v1';

  // Responsive layout breakpoints
  static const double wideBreakpoint = 840;
  static const double maxContentWidth = 960;
  static const double maxWizardWidth = 720;
}
