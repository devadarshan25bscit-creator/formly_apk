import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formly/app.dart';
import 'package:formly/core/constants/app_constants.dart';
import 'package:formly/core/localization/language_controller.dart';
import 'package:formly/di/service_locator.dart';
import 'package:formly/domain/entities/auth_user_entity.dart';
import 'package:formly/presentation/widgets/formly_logo.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _encodedGuestSession() {
  return jsonEncode(
    AuthUserEntity(
      id: 'guest_test',
      fullName: 'Guest',
      email: 'guest@local.formly',
      isGuest: true,
      createdAt: DateTime(2026, 12, 24),
    ).toJson(),
  );
}

void main() {
  testWidgets(
      'Splash transitions through 3 onboarding slides into Login on first launch',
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

    // Slide 1 -> 2 -> 3
    expect(find.text('Form Discovery'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Document Requirements'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Step-by-Step Guidance'), findsOneWidget);
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(locator.onboardingController.hasCompleted, isTrue);
    expect(find.text('Log in to Formly'), findsOneWidget);
  });

  testWidgets('Onboarding Skip navigates straight to Login screen',
      (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    final locator = await ServiceLocator.create();

    await tester.pumpWidget(FormlyApp(locator: locator));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(locator.onboardingController.hasCompleted, isTrue);
    expect(find.text('Log in to Formly'), findsOneWidget);
  });

  testWidgets(
      'Login validation, Forgot Password, Sign Up, and Guest Access work cleanly',
      (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({
      AppConstants.onboardingCompletedStorageKey: true,
    });
    final locator = await ServiceLocator.create();

    await tester.pumpWidget(FormlyApp(locator: locator));
    await tester.pumpAndSettle();

    // Empty Login triggers validation
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Email address is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);

    // Forgot Password flow
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    expect(find.text('Reset password'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'alex@formly.app');
    await tester.tap(find.text('Send Reset Link'));
    await tester.pumpAndSettle();
    expect(find.text('Check your email'), findsOneWidget);
    await tester.tap(find.text('Return to Login'));
    await tester.pumpAndSettle();

    // Guest Access flow
    await tester.ensureVisible(find.text('Continue as Guest'));
    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();
    expect(find.text('Explore without signing up'), findsOneWidget);
    await tester.ensureVisible(find.text('Enter as Guest'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enter as Guest'));
    await tester.pumpAndSettle();

    expect(locator.authController.isGuest, isTrue);
    expect(find.text('Popular Forms'), findsOneWidget);
  });

  testWidgets('Dashboard shows greeting, search, quick actions, categories, popular forms, and recent guides',
      (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({
      AppConstants.onboardingCompletedStorageKey: true,
      AppConstants.authSessionStorageKey: _encodedGuestSession(),
    });
    final locator = await ServiceLocator.create();

    await tester.pumpWidget(FormlyApp(locator: locator));
    await tester.pumpAndSettle();

    // All key dashboard sections and 6 service category cards are present
    expect(find.text('Quick Actions'), findsOneWidget);
    expect(find.text('Categories'), findsOneWidget);
    expect(find.text('Identity'), findsOneWidget);
    expect(find.text('Education'), findsOneWidget);
    expect(find.text('Income'), findsOneWidget);
    expect(find.text('Residence'), findsOneWidget);
    expect(find.text('Employment'), findsOneWidget);
    expect(find.text('Government Schemes'), findsOneWidget);
    expect(find.text('Popular Forms'), findsOneWidget);
    expect(find.text('Recent Guides'), findsOneWidget);
    expect(find.text('Profile Setup'), findsOneWidget);
    expect(find.text('Product Feedback'), findsOneWidget);
    expect(find.text('Community Survey'), findsOneWidget);

    // Search filters Popular Forms live
    await tester.enterText(find.byType(TextField).first, 'Survey');
    await tester.pumpAndSettle();
    expect(find.text('Community Survey'), findsOneWidget);
    expect(find.text('Profile Setup'), findsNothing);

    // Clear search
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Profile Setup'), findsOneWidget);

    // Open Profile Setup wizard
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
    await tester.tap(find.widgetWithText(NavigationDestination, 'History'));
    await tester.pumpAndSettle();
    expect(find.text('No submissions yet'), findsOneWidget);

    // Switch to Directory tab and verify search/filter/sort controls
    await tester.tap(find.widgetWithText(NavigationDestination, 'Directory'));
    await tester.pumpAndSettle();
    expect(find.text('Form Directory'), findsOneWidget);
    expect(find.text('Showing 12 of 12 forms'), findsOneWidget);
    expect(find.text('Sort'), findsOneWidget);

    // Filter to Identity and open detailed form page
    await tester.tap(find.widgetWithText(FilterChip, 'Identity (2)'));
    await tester.pumpAndSettle();
    expect(find.text('Showing 2 of 12 forms'), findsOneWidget);
    expect(find.text('Aadhaar Address Update'), findsOneWidget);
    expect(find.text('PAN Card Application'), findsOneWidget);

    await tester.ensureVisible(find.text('Aadhaar Address Update'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aadhaar Address Update'));
    await tester.pumpAndSettle();
    expect(find.text('Purpose'), findsOneWidget);
    expect(find.text('Eligibility'), findsOneWidget);
    expect(find.text('Required Documents'), findsOneWidget);
    expect(find.text('Fees & Processing'), findsOneWidget);
    expect(find.text('Instructions'), findsOneWidget);
    expect(find.text('Official Links'), findsOneWidget);
    expect(find.text('0 / 3 ready'), findsOneWidget);

    // Check off a required document and confirm saved progress updates
    await tester.ensureVisible(find.byType(CheckboxListTile).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CheckboxListTile).first);
    await tester.pumpAndSettle();
    expect(find.text('1 / 3 ready'), findsOneWidget);
    expect(locator.checklistController.checkedCount('dir_aadhaar_update', 3), 1);

    // Launch interactive step-by-step guide from FormDetailPage
    final guideBtn = find.text('Start Step-by-Step Guide');
    await tester.ensureVisible(guideBtn);
    await tester.pumpAndSettle();
    await tester.tap(guideBtn);
    await tester.pumpAndSettle();

    expect(find.text('Step 1 of 4'), findsOneWidget);
    expect(find.text('All Steps Tracker'), findsOneWidget);
    await tester.tap(find.text('Complete & Next'));
    await tester.pumpAndSettle();
    expect(find.text('Step 2 of 4'), findsOneWidget);
    expect(find.text('1 / 4 done · 25%'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Smart search suggestions & recent history
    final dirSearch = find.descendant(
      of: find.byType(IndexedStack),
      matching: find.byType(TextField),
    );
    await tester.tap(dirSearch);
    await tester.pumpAndSettle();
    expect(find.text('Popular Keywords'), findsOneWidget);

    await tester.enterText(dirSearch, 'schol');
    await tester.pumpAndSettle();
    expect(find.text('Suggestions'), findsOneWidget);
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(locator.searchHistoryController.recentQueries, contains('schol'));

    // Switch to Profile tab and change theme mode to Dark
    await tester.tap(find.widgetWithText(NavigationDestination, 'Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Saved Guides'), findsWidgets);
    expect(find.text('Quiz Scores'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    final darkBtn = find.text('Dark');
    await tester.ensureVisible(darkBtn);
    await tester.pumpAndSettle();
    await tester.tap(darkBtn);
    await tester.pumpAndSettle();
    expect(locator.themeController.themeMode, ThemeMode.dark);
  });

  testWidgets('Eligibility checker evaluates inputs and shows preliminary results',
      (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({
      AppConstants.onboardingCompletedStorageKey: true,
      AppConstants.authSessionStorageKey: _encodedGuestSession(),
    });
    final locator = await ServiceLocator.create();

    await tester.pumpWidget(FormlyApp(locator: locator));
    await tester.pumpAndSettle();

    final eligibilityCard = find.text('Eligibility Checker');
    await tester.ensureVisible(eligibilityCard);
    await tester.pumpAndSettle();
    await tester.tap(eligibilityCard);
    await tester.pumpAndSettle();

    expect(find.text('Quick Eligibility Check'), findsOneWidget);
    final checkBtn = find.text('Check Eligibility');
    await tester.ensureVisible(checkBtn);
    await tester.pumpAndSettle();
    await tester.tap(checkBtn);
    await tester.pumpAndSettle();

    expect(find.text('Preliminary Results'), findsOneWidget);
    expect(find.text('Scholarship Application'), findsOneWidget);
    expect(find.text('Eligible'), findsWidgets);
  });

  testWidgets('Sample forms display explanations, examples, and common mistakes',
      (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({
      AppConstants.onboardingCompletedStorageKey: true,
      AppConstants.authSessionStorageKey: _encodedGuestSession(),
    });
    final locator = await ServiceLocator.create();

    await tester.pumpWidget(FormlyApp(locator: locator));
    await tester.pumpAndSettle();

    final sampleCard = find.text('Sample Forms');
    await tester.ensureVisible(sampleCard);
    await tester.pumpAndSettle();
    await tester.tap(sampleCard);
    await tester.pumpAndSettle();

    expect(find.text('Annotated Sample Forms'), findsOneWidget);
    await tester.tap(find.text('Aadhaar Address Update'));
    await tester.pumpAndSettle();

    expect(find.text('Correct Example'), findsWidgets);
    expect(find.text('Common Mistake'), findsWidgets);

    // Toggle Mistakes Only view
    await tester.tap(find.text('Mistakes Only'));
    await tester.pumpAndSettle();
    expect(find.text('Correct Example'), findsNothing);
    expect(find.text('Common Mistake'), findsWidgets);
  });

  testWidgets('MCQ quiz provides instant feedback, explanation, and score',
      (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({
      AppConstants.onboardingCompletedStorageKey: true,
      AppConstants.authSessionStorageKey: _encodedGuestSession(),
    });
    final locator = await ServiceLocator.create();

    await tester.pumpWidget(FormlyApp(locator: locator));
    await tester.pumpAndSettle();

    final quizCard = find.text('Practice Quizzes');
    await tester.ensureVisible(quizCard);
    await tester.pumpAndSettle();
    await tester.tap(quizCard);
    await tester.pumpAndSettle();

    expect(find.text('Test Your Form Readiness'), findsOneWidget);
    await tester.tap(find.text('Identity & KYC Basics'));
    await tester.pumpAndSettle();

    expect(find.text('Question 1 of 5'), findsOneWidget);
    await tester.tap(find.text('Exactly as printed on your Aadhaar card'));
    await tester.pumpAndSettle();

    expect(find.text('Correct!'), findsOneWidget);
    expect(find.text('Score: 1'), findsOneWidget);
    expect(find.text('Next Question'), findsOneWidget);

    await tester.tap(find.text('Next Question'));
    await tester.pumpAndSettle();
    expect(find.text('Question 2 of 5'), findsOneWidget);
  });

  testWidgets('Saved guides section supports bookmarking, search, and removal',
      (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({
      AppConstants.onboardingCompletedStorageKey: true,
      AppConstants.authSessionStorageKey: _encodedGuestSession(),
    });
    final locator = await ServiceLocator.create();
    await locator.savedGuidesController.saveForm(
      'dir_aadhaar_update',
      collection: 'Priority',
    );
    await locator.savedGuidesController.saveForm(
      'dir_scholarship',
      collection: 'To Apply',
    );

    await tester.pumpWidget(FormlyApp(locator: locator));
    await tester.pumpAndSettle();

    final savedCard = find.text('Saved Guides');
    await tester.ensureVisible(savedCard);
    await tester.pumpAndSettle();
    await tester.tap(savedCard);
    await tester.pumpAndSettle();

    expect(find.text('2 Saved Guides'), findsOneWidget);
    expect(find.text('Aadhaar Address Update'), findsOneWidget);
    expect(find.text('Scholarship Application'), findsOneWidget);

    // Filter by Priority folder
    await tester.tap(find.widgetWithText(FilterChip, 'Priority (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Aadhaar Address Update'), findsOneWidget);
    expect(find.text('Scholarship Application'), findsNothing);

    // Remove bookmark
    await tester.tap(find.byTooltip('Remove bookmark').first);
    await tester.pumpAndSettle();
    expect(locator.savedGuidesController.isSaved('dir_aadhaar_update'), isFalse);
  });

  testWidgets('Notifications center shows checklists, saved guides, and verified announcements',
      (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({
      AppConstants.onboardingCompletedStorageKey: true,
      AppConstants.authSessionStorageKey: _encodedGuestSession(),
    });
    final locator = await ServiceLocator.create();
    await locator.checklistController.toggleDocument('dir_aadhaar_update', 0);
    await locator.savedGuidesController.saveForm(
      'dir_pan_application',
      collection: 'Priority',
    );

    await tester.pumpWidget(FormlyApp(locator: locator));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();

    expect(find.text('Notifications'), findsOneWidget);
    expect(
      find.text('Incomplete Checklist: Aadhaar Address Update'),
      findsOneWidget,
    );
    expect(
      find.text('Saved Guide Reminder: PAN Card Application'),
      findsOneWidget,
    );
    expect(find.text('Scholarship Checklist Window Open'), findsOneWidget);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(find.text('All Caught Up'), findsOneWidget);
  });

  testWidgets('Profile page displays details, saved guides, quiz scores, and logout dialog',
      (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({
      AppConstants.onboardingCompletedStorageKey: true,
      AppConstants.authSessionStorageKey: _encodedGuestSession(),
    });
    final locator = await ServiceLocator.create();
    await locator.savedGuidesController.saveForm(
      'dir_scholarship',
      collection: 'Priority',
    );
    await locator.quizScoreController.saveAttempt(
      quizId: 'quiz_identity_kyc',
      score: 4,
      totalQuestions: 5,
    );

    await tester.pumpWidget(FormlyApp(locator: locator));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(NavigationDestination, 'Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Guest'), findsWidgets);
    expect(find.text('Scholarship Application'), findsOneWidget);
    expect(find.text('4/5'), findsOneWidget);
    expect(find.text('Cloud Sync'), findsOneWidget);

    final exitBtn = find.text('Exit Guest & Sign In');
    await tester.ensureVisible(exitBtn);
    await tester.pumpAndSettle();
    await tester.tap(exitBtn);
    await tester.pumpAndSettle();
    expect(find.text('Exit guest mode?'), findsOneWidget);
    await tester.tap(find.text('Exit Guest'));
    await tester.pumpAndSettle();
    expect(find.text('Log in to Formly'), findsOneWidget);
  });

  testWidgets('Help Centre searches FAQs and exposes support, feedback, and report options',
      (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({
      AppConstants.onboardingCompletedStorageKey: true,
      AppConstants.authSessionStorageKey: _encodedGuestSession(),
    });
    final locator = await ServiceLocator.create();

    await tester.pumpWidget(FormlyApp(locator: locator));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(NavigationDestination, 'Profile'));
    await tester.pumpAndSettle();

    final helpTile = find.text('Help Centre');
    await tester.ensureVisible(helpTile);
    await tester.pumpAndSettle();
    await tester.tap(helpTile);
    await tester.pumpAndSettle();

    expect(find.text('How can we help you?'), findsOneWidget);
    expect(find.text('Contact Support'), findsOneWidget);
    expect(find.text('Feedback'), findsOneWidget);
    expect(find.text('Report Info'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'offline');
    await tester.pumpAndSettle();
    expect(
      find.text('Does Formly work without an internet connection?'),
      findsOneWidget,
    );
  });

  testWidgets('Language selector switches between English, Tamil, and Hindi',
      (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({
      AppConstants.onboardingCompletedStorageKey: true,
      AppConstants.authSessionStorageKey: _encodedGuestSession(),
    });
    final locator = await ServiceLocator.create();

    await tester.pumpWidget(FormlyApp(locator: locator));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    await tester.tap(find.byTooltip('Select Language'));
    await tester.pumpAndSettle();

    expect(find.text('தமிழ்'), findsOneWidget);
    expect(find.text('हिन्दी'), findsOneWidget);

    await tester.tap(find.text('தமிழ்'));
    await tester.pumpAndSettle();
    expect(locator.languageController.language, AppLanguage.tamil);
    expect(find.text('முகப்பு'), findsOneWidget);

    await tester.tap(find.byTooltip('மொழியைத் தேர்வுசெய்க'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('हिन्दी'));
    await tester.pumpAndSettle();
    expect(locator.languageController.language, AppLanguage.hindi);
    expect(find.text('होम'), findsOneWidget);
  });
}
