import 'package:flutter/material.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'di/service_locator.dart';
import 'presentation/pages/app_shell_page.dart';
import 'presentation/pages/auth/login_page.dart';
import 'presentation/pages/onboarding_page.dart';
import 'presentation/pages/splash_page.dart';
import 'presentation/widgets/auth_scaffold.dart';

/// Root Material 3 application widget for Formly.
class FormlyApp extends StatefulWidget {
  const FormlyApp({
    super.key,
    required this.locator,
  });

  final ServiceLocator locator;

  @override
  State<FormlyApp> createState() => _FormlyAppState();
}

class _FormlyAppState extends State<FormlyApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  Widget _buildAppShell() {
    return AppShellPage(
      homeController: widget.locator.homeController,
      themeController: widget.locator.themeController,
      languageController: widget.locator.languageController,
      authController: widget.locator.authController,
      searchHistoryController: widget.locator.searchHistoryController,
      guideProgressController: widget.locator.guideProgressController,
      checklistController: widget.locator.checklistController,
      quizScoreController: widget.locator.quizScoreController,
      savedGuidesController: widget.locator.savedGuidesController,
      notificationsController: widget.locator.notificationsController,
      helpCenterController: widget.locator.helpCenterController,
      syncController: widget.locator.syncController,
      onSignedOut: _goToLogin,
    );
  }

  Widget _buildLoginPage() {
    return LoginPage(
      authController: widget.locator.authController,
      onAuthenticated: _goToAppShell,
    );
  }

  void _goToAppShell() {
    _navigatorKey.currentState?.pushAndRemoveUntil<void>(
      buildAuthRoute(_buildAppShell()),
      (_) => false,
    );
  }

  void _goToLogin() {
    _navigatorKey.currentState?.pushAndRemoveUntil<void>(
      buildAuthRoute(_buildLoginPage()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final locator = widget.locator;
    final afterSplash = !locator.onboardingController.hasCompleted
        ? OnboardingPage(
            onComplete: locator.onboardingController.complete,
            nextPage: locator.authController.isAuthenticated
                ? _buildAppShell()
                : _buildLoginPage(),
          )
        : locator.authController.isAuthenticated
            ? _buildAppShell()
            : _buildLoginPage();

    return ListenableBuilder(
      listenable: Listenable.merge([
        locator.themeController,
        locator.languageController,
      ]),
      builder: (context, _) {
        return MaterialApp(
          navigatorKey: _navigatorKey,
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          locale: locator.languageController.locale,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: locator.themeController.themeMode,
          builder: (context, child) {
            final media = MediaQuery.of(context);
            final clampedScaler = media.textScaler.clamp(
              minScaleFactor: 0.85,
              maxScaleFactor: 2.0,
            );
            return MediaQuery(
              data: media.copyWith(textScaler: clampedScaler),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: SplashPage(nextPage: afterSplash),
        );
      },
    );
  }
}
