import 'package:flutter/material.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'di/service_locator.dart';
import 'presentation/pages/app_shell_page.dart';
import 'presentation/pages/onboarding_page.dart';
import 'presentation/pages/splash_page.dart';

/// Root Material 3 application widget for Formly.
class FormlyApp extends StatelessWidget {
  const FormlyApp({
    super.key,
    required this.locator,
  });

  final ServiceLocator locator;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: locator.themeController,
      builder: (context, _) {
        final appShell = AppShellPage(
          homeController: locator.homeController,
          themeController: locator.themeController,
        );
        final firstScreen = locator.onboardingController.hasCompleted
            ? appShell
            : OnboardingPage(
                onComplete: locator.onboardingController.complete,
                nextPage: appShell,
              );

        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: locator.themeController.themeMode,
          home: SplashPage(nextPage: firstScreen),
        );
      },
    );
  }
}
