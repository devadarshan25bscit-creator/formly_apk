import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formly/app.dart';
import 'package:formly/core/constants/app_constants.dart';
import 'package:formly/core/theme/responsive_layout.dart';
import 'package:formly/di/service_locator.dart';
import 'package:formly/domain/entities/auth_user_entity.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _encodedGuestSession() {
  return jsonEncode(
    AuthUserEntity(
      id: 'guest_responsive',
      fullName: 'Guest',
      email: 'guest@local.formly',
      isGuest: true,
      createdAt: DateTime(2026, 12, 26),
    ).toJson(),
  );
}

void main() {
  test('ResponsiveLayout adapts columns for narrow phones and large text', () {
    expect(
      ResponsiveLayout.adaptiveColumns(maxWidth: 300, textScale: 1.0),
      1,
    );
    expect(
      ResponsiveLayout.adaptiveColumns(maxWidth: 360, textScale: 1.6),
      1,
    );
    expect(
      ResponsiveLayout.adaptiveColumns(maxWidth: 390, textScale: 1.0),
      2,
    );
    expect(
      ResponsiveLayout.adaptiveColumns(maxWidth: 720, textScale: 1.0),
      3,
    );
    expect(
      ResponsiveLayout.adaptiveColumns(maxWidth: 720, textScale: 1.6),
      2,
    );
  });

  testWidgets('App renders without overflow on 320px narrow phone with 1.6x font',
      (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({
      AppConstants.onboardingCompletedStorageKey: true,
      AppConstants.authSessionStorageKey: _encodedGuestSession(),
    });
    final locator = await ServiceLocator.create();

    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(320, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    await tester.pumpWidget(FormlyApp(locator: locator));
    await tester.pumpAndSettle();

    expect(find.text('Quick Actions'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Visit every main tab to verify no overflow at 320dp + 1.6x text scale
    await tester.tap(find.widgetWithText(NavigationDestination, 'Directory'));
    await tester.pumpAndSettle();
    expect(find.text('Form Directory'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.widgetWithText(NavigationDestination, 'History'));
    await tester.pumpAndSettle();
    expect(find.text('Submission History'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.widgetWithText(NavigationDestination, 'Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Saved Guides'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tablet landscape uses NavigationRail without overflow',
      (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({
      AppConstants.onboardingCompletedStorageKey: true,
      AppConstants.authSessionStorageKey: _encodedGuestSession(),
    });
    final locator = await ServiceLocator.create();

    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(1024, 768);
    tester.platformDispatcher.textScaleFactorTestValue = 1.25;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    await tester.pumpWidget(FormlyApp(locator: locator));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Login screen buttons meet comfortable touch target heights',
      (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({
      AppConstants.onboardingCompletedStorageKey: true,
    });
    final locator = await ServiceLocator.create();

    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(FormlyApp(locator: locator));
    await tester.pumpAndSettle();

    final signInSize = tester.getSize(find.widgetWithText(FilledButton, 'Sign In'));
    final forgotSize = tester.getSize(
      find.widgetWithText(TextButton, 'Forgot password?'),
    );
    expect(signInSize.height, greaterThanOrEqualTo(48));
    expect(forgotSize.height, greaterThanOrEqualTo(44));
    expect(tester.takeException(), isNull);
  });
}
