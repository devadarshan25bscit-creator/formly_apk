import 'package:flutter_test/flutter_test.dart';
import 'package:formly/core/utils/form_validators.dart';
import 'package:formly/presentation/controllers/auth_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('AuthController & auth validators', () {
    test('registers user, prevents duplicates, signs out, and logs back in',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final auth = AuthController(prefs: prefs);
      await auth.load();

      expect(auth.isAuthenticated, isFalse);

      final signUp = await auth.signUp(
        fullName: 'Jordan Patel',
        email: 'Jordan@Formly.App',
        password: 'Password1!',
      );
      expect(signUp.isSuccess, isTrue);
      expect(auth.isAuthenticated, isTrue);
      expect(auth.isGuest, isFalse);
      expect(auth.currentUser?.initials, 'JP');

      final duplicate = await auth.signUp(
        fullName: 'Other User',
        email: 'jordan@formly.app',
        password: 'Password2!',
      );
      expect(duplicate.isSuccess, isFalse);

      await auth.signOut();
      expect(auth.isAuthenticated, isFalse);

      final wrongPass = await auth.signIn(
        email: 'jordan@formly.app',
        password: 'WrongPassword1',
      );
      expect(wrongPass.isSuccess, isFalse);

      final signIn = await auth.signIn(
        email: 'jordan@formly.app',
        password: 'Password1!',
      );
      expect(signIn.isSuccess, isTrue);
      expect(auth.currentUser?.fullName, 'Jordan Patel');
    });

    test('supports guest session creation', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final auth = AuthController(prefs: prefs);
      await auth.continueAsGuest(displayName: 'Alex');

      expect(auth.isAuthenticated, isTrue);
      expect(auth.isGuest, isTrue);
      expect(auth.currentUser?.fullName, 'Alex');
    });

    test('validates strong passwords and confirmation match', () {
      expect(FormValidators.validatePassword('weak', requireStrong: true),
          'Use at least 8 characters');
      expect(FormValidators.validatePassword('lowercase1', requireStrong: true),
          'Include at least 1 uppercase letter');
      expect(FormValidators.validatePassword('Uppercase', requireStrong: true),
          'Include at least 1 number');
      expect(
        FormValidators.validatePassword('Strong123', requireStrong: true),
        isNull,
      );
      expect(
        FormValidators.validateConfirmPassword('Strong123', 'Strong124'),
        'Passwords do not match',
      );
      expect(FormValidators.passwordStrength('Strong123!'), 4);
    });
  });
}
