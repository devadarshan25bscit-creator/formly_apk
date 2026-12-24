import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formly/app.dart';
import 'package:formly/core/constants/app_constants.dart';
import 'package:formly/di/service_locator.dart';
import 'package:formly/presentation/widgets/formly_logo.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
      'Splash transitions to 3-screen onboarding on first launch and saves completion',
      (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    final locator = await ServiceLocator.create();

    await tester.pumpWidget(FormlyApp(locator: locator));
    await tester.pump(const Duration(milliseconds: 1200));

    expect(find.byType(FormlyLogo), findsOneWidget);
    expect(find.text('Formly'), findsOneWidget);
    expect(find.text('forms made simple'), findsOneWidget);

    await tester.pumpAndSettle();

    // Slide 1: Form Discovery
    expect(find.text('Form Discovery'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Slide 2: Document Requirements
    expect(find.text('Document Requirements'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Slide 3: Step-by-Step Guidance
    expect(find.text('Step-by-Step Guidance'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(locator.onboardingController.hasCompleted, isTrue);
    expect(find.text('Form Wizards'), findsOneWidget);
  });

  testWidgets('Onboarding Skip jumps straight to Explore', (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    final locator = await ServiceLocator.create();

    await tester.pumpWidget(FormlyApp(locator: locator));
    await tester.pumpAndSettle();

    expect(find.text('Form Discovery'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(locator.onboardingController.hasCompleted, isTrue);
    expect(find.text('Form Wizards'), findsOneWidget);
  });

  testWidgets('Formly renders wizards, switches tabs, and validates step 1',
      (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({
      AppConstants.onboardingCompletedStorageKey: true,
    });
    final locator = await ServiceLocator.create();

    await tester.pumpWidget(FormlyApp(locator: locator));
    await tester.pumpAndSettle();

    // Explore shows all three built-in wizards
    expect(find.text('Form Wizards'), findsOneWidget);
    expect(find.text('Profile Setup'), findsOneWidget);
    expect(find.text('Product Feedback'), findsOneWidget);
    expect(find.text('Community Survey'), findsOneWidget);

    // Filter to Feedback
    await tester.tap(find.widgetWithText(FilterChip, 'Feedback'));
    await tester.pumpAndSettle();
    expect(find.text('Product Feedback'), findsOneWidget);
    expect(find.text('Profile Setup'), findsNothing);

    // Reset filter and open Profile Setup wizard
    await tester.tap(find.widgetWithText(FilterChip, 'All'));
    await tester.pumpAndSettle();
    final profileCard = find.text('Profile Setup');
    await tester.ensureVisible(profileCard);
    await tester.pumpAndSettle();
    await tester.tap(profileCard);
    await tester.pumpAndSettle();

    expect(find.text('Personal Info'), findsWidgets);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Inline validation blocks advancing
    expect(find.text('Full Name is required'), findsOneWidget);
    expect(find.text('Email Address is required'), findsOneWidget);

    // Close wizard cleanly
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    // Switch to History tab
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('No submissions yet'), findsOneWidget);

    // Switch to Settings tab and change theme mode to Dark
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(locator.themeController.themeMode, ThemeMode.dark);
  });
}
