/// Application-wide constants and storage keys.
class AppConstants {
  AppConstants._();

  static const String appName = 'Formly';
  static const String appTagline = 'Dynamic multi-step forms, built clean';
  static const String appVersion = '1.0.0';

  // Local storage keys
  static const String submissionsStorageKey = 'formly_submissions_v1';
  static const String themeModeStorageKey = 'formly_theme_mode_v1';

  // Responsive layout breakpoints
  static const double wideBreakpoint = 840;
  static const double maxContentWidth = 960;
  static const double maxWizardWidth = 720;
}
