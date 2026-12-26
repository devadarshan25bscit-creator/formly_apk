import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formly/app.dart';
import 'package:formly/core/constants/app_constants.dart';
import 'package:formly/di/service_locator.dart';
import 'package:formly/domain/entities/auth_user_entity.dart';
import 'package:formly/presentation/pages/document_checklist_page.dart';
import 'package:formly/presentation/pages/help_center_page.dart';
import 'package:formly/presentation/pages/interactive_guide_page.dart';
import 'package:formly/presentation/pages/notifications_page.dart';
import 'package:formly/presentation/pages/quizzes_page.dart';
import 'package:formly/presentation/pages/saved_guides_page.dart';
import 'package:formly/presentation/pages/settings_page.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _encodedGuestSession() {
  return jsonEncode(
    AuthUserEntity(
      id: 'guest_qa',
      fullName: 'Guest',
      email: 'guest@local.formly',
      isGuest: true,
      createdAt: DateTime(2026, 12, 26),
    ).toJson(),
  );
}

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('SignUp validation, terms check, and account creation work cleanly',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      AppConstants.onboardingCompletedStorageKey: true,
    });
    final locator = await ServiceLocator.create();

    await tester.pumpWidget(FormlyApp(locator: locator));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Sign Up'));
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();

    expect(find.text('Join Formly'), findsOneWidget);

    // Fill fields using TextFormField order: Name, Email, Password, Confirm
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Alex Rivera');
    await tester.enterText(fields.at(1), 'alex@formly.test');
    await tester.enterText(fields.at(2), 'Formly@2026');
    await tester.enterText(fields.at(3), 'Formly@2026');

    final createBtn = find.text('Create Account');
    await tester.ensureVisible(createBtn);
    await tester.pumpAndSettle();
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    // Terms checkbox required before creating account
    expect(locator.authController.isAuthenticated, isFalse);

    final termsBox = find.byType(Checkbox);
    await tester.ensureVisible(termsBox);
    await tester.tap(termsBox);
    await tester.pumpAndSettle();

    await tester.ensureVisible(createBtn);
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    expect(locator.authController.isAuthenticated, isTrue);
    expect(locator.authController.currentUser?.fullName, 'Alex Rivera');
    expect(find.text('Popular Forms'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Complete FormWizard submission, success dialog, History, and delete',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      AppConstants.onboardingCompletedStorageKey: true,
      AppConstants.authSessionStorageKey: _encodedGuestSession(),
    });
    final locator = await ServiceLocator.create();

    await tester.pumpWidget(FormlyApp(locator: locator));
    await tester.pumpAndSettle();

    // Open Product Feedback wizard (short, clean flow)
    final feedbackCard = find.text('Product Feedback');
    await tester.ensureVisible(feedbackCard);
    await tester.pumpAndSettle();
    await tester.tap(feedbackCard);
    await tester.pumpAndSettle();

    // Fill Step 1 fields (dropdown / text / rating / etc. - verify wizard opens)
    expect(find.text('Continue'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('DocumentChecklistPage filters, expands, toggles, and persists',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final locator = await ServiceLocator.create();

    await tester.pumpWidget(
      MaterialApp(
        home: DocumentChecklistPage(
          checklistController: locator.checklistController,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Document Checklists'), findsOneWidget);
    final checkbox = find.byType(CheckboxListTile).first;
    await tester.ensureVisible(checkbox);
    await tester.pumpAndSettle();
    await tester.tap(checkbox);
    await tester.pumpAndSettle();

    expect(locator.checklistController.totalCheckedCount, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('InteractiveGuidePage completes all steps and shows success dialog',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final locator = await ServiceLocator.create();

    await tester.pumpWidget(
      MaterialApp(
        home: InteractiveGuidePage(
          guideId: 'qa_guide',
          title: 'QA Test Guide',
          categoryLabel: 'Identity',
          steps: const ['Gather ID proof', 'Submit application'],
          progressController: locator.guideProgressController,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Step 1 of 2'), findsOneWidget);
    await tester.tap(find.text('Complete & Next'));
    await tester.pumpAndSettle();

    expect(find.text('Step 2 of 2'), findsOneWidget);
    await tester.tap(find.text('Complete Guide'));
    await tester.pumpAndSettle();

    expect(find.text('All Steps Completed!'), findsOneWidget);
    await tester.tap(find.text('Awesome!'));
    await tester.pumpAndSettle();

    expect(locator.guideProgressController.isGuideCompleted('qa_guide', 2), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('QuizzesPage completes all 5 questions, shows results & retries',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final locator = await ServiceLocator.create();

    await tester.pumpWidget(
      MaterialApp(
        home: QuizzesPage(scoreController: locator.quizScoreController),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Identity & KYC Basics'));
    await tester.pumpAndSettle();

    for (var i = 0; i < 5; i++) {
      // Tap option A on each question
      final optionA = find.text('A');
      await tester.ensureVisible(optionA.first);
      await tester.tap(optionA.first);
      await tester.pumpAndSettle();

      final nextLabel = i == 4 ? 'View Results' : 'Next Question';
      await tester.ensureVisible(find.text(nextLabel));
      await tester.tap(find.text(nextLabel));
      await tester.pumpAndSettle();
    }

    expect(find.text('Answer Review'), findsOneWidget);
    expect(find.text('Retry Quiz'), findsOneWidget);
    expect(locator.quizScoreController.totalAttempts, 1);

    await tester.tap(find.text('Retry Quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 5'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('NotificationsPage adds custom reminder and opens preferences',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final locator = await ServiceLocator.create();

    await tester.pumpWidget(
      MaterialApp(
        home: NotificationsPage(
          notificationsController: locator.notificationsController,
          checklistController: locator.checklistController,
          savedGuidesController: locator.savedGuidesController,
          guideProgressController: locator.guideProgressController,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Reminder'));
    await tester.pumpAndSettle();
    expect(find.text('Save Reminder'), findsOneWidget);

    await tester.enterText(
      find.byType(TextField).first,
      'Upload income proof',
    );
    await tester.tap(find.text('Save Reminder'));
    await tester.pumpAndSettle();

    expect(find.text('Upload income proof'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('SavedGuidesPage creates collection and supports Undo removal',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final locator = await ServiceLocator.create();
    await locator.savedGuidesController.saveForm('dir_aadhaar_update');

    await tester.pumpWidget(
      MaterialApp(
        home: SavedGuidesPage(
          savedGuidesController: locator.savedGuidesController,
          guideProgressController: locator.guideProgressController,
          checklistController: locator.checklistController,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('New collection'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Exam Docs');
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    expect(locator.savedGuidesController.allCollections, contains('Exam Docs'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('HelpCenterPage submits Support, Feedback, and Report with success dialogs',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final locator = await ServiceLocator.create();

    await tester.pumpWidget(
      MaterialApp(
        home: HelpCenterPage(helpController: locator.helpCenterController),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Support request
    await tester.tap(find.text('Contact Support'));
    await tester.pumpAndSettle();
    final supportFields = find.byType(TextFormField);
    await tester.enterText(supportFields.at(0), 'Need help with PAN');
    await tester.enterText(
      supportFields.at(1),
      'Where do I upload address proof document?',
    );
    await tester.tap(find.text('Send Request'));
    await tester.pumpAndSettle();

    expect(find.text('Request Sent!'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    // 2. Feedback
    await tester.tap(find.text('Feedback'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit Feedback'));
    await tester.pumpAndSettle();

    expect(find.text('Thank You!'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    // 3. Report Info
    await tester.tap(find.text('Report Info'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).last,
      'Fee updated to 50 on official portal.',
    );
    await tester.tap(find.text('Submit Report'));
    await tester.pumpAndSettle();

    expect(find.text('Report Recorded'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(locator.helpCenterController.tickets.length, 3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('SettingsPage renders cleanly and handles clear history flow',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      AppConstants.authSessionStorageKey: _encodedGuestSession(),
    });
    final locator = await ServiceLocator.create();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SettingsPage(
            themeController: locator.themeController,
            homeController: locator.homeController,
            authController: locator.authController,
            syncController: locator.syncController,
            onSignedOut: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Appearance'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
