import 'package:flutter_test/flutter_test.dart';
import 'package:formly/core/localization/app_strings.dart';
import 'package:formly/core/localization/language_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('LanguageController & AppStrings', () {
    test('defaults to English, switches to Tamil & Hindi, and persists',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = LanguageController(prefs: prefs);
      await controller.load();

      expect(controller.language, AppLanguage.english);
      expect(AppStrings.of(controller.language).navHome, 'Home');

      await controller.setLanguage(AppLanguage.tamil);
      expect(controller.locale.languageCode, 'ta');
      expect(AppStrings.of(controller.language).navHome, 'முகப்பு');
      expect(AppStrings.of(controller.language).tagline, 'படிவங்கள் எளிமையாக');

      final reloadedTa = LanguageController(prefs: prefs);
      await reloadedTa.load();
      expect(reloadedTa.language, AppLanguage.tamil);

      await reloadedTa.setLanguage(AppLanguage.hindi);
      expect(reloadedTa.locale.languageCode, 'hi');
      expect(AppStrings.of(reloadedTa.language).navHome, 'होम');
      expect(AppStrings.of(reloadedTa.language).tagline, 'फ़ॉर्म अब आसान');

      final reloadedHi = LanguageController(prefs: prefs);
      await reloadedHi.load();
      expect(reloadedHi.language, AppLanguage.hindi);
    });
  });
}
