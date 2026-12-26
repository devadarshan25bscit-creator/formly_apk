import 'language_controller.dart';

/// Clean offline localization dictionary for English, Tamil, and Hindi.
class AppStrings {
  const AppStrings._(this.language);

  final AppLanguage language;

  static AppStrings of(AppLanguage language) => AppStrings._(language);

  String _pick({
    required String en,
    required String ta,
    required String hi,
  }) =>
      switch (language) {
        AppLanguage.english => en,
        AppLanguage.tamil => ta,
        AppLanguage.hindi => hi,
      };

  // Brand & common
  String get tagline => _pick(
        en: 'forms made simple',
        ta: 'படிவங்கள் எளிமையாக',
        hi: 'फ़ॉर्म अब आसान',
      );

  // Navigation tabs
  String get navHome => _pick(en: 'Home', ta: 'முகப்பு', hi: 'होम');
  String get navDirectory => _pick(en: 'Directory', ta: 'பட்டியல்', hi: 'निर्देशिका');
  String get navHistory => _pick(en: 'History', ta: 'வரலாறு', hi: 'इतिहास');
  String get navProfile => _pick(en: 'Profile', ta: 'சுயவிவரம்', hi: 'प्रोफ़ाइल');

  // Greetings
  String greetingForHour(int hour) {
    if (hour < 12) {
      return _pick(en: 'Good morning', ta: 'காலை வணக்கம்', hi: 'सुप्रभात');
    }
    if (hour < 17) {
      return _pick(en: 'Good afternoon', ta: 'மதிய வணக்கம்', hi: 'नमस्कार');
    }
    return _pick(en: 'Good evening', ta: 'மாலை வணக்கம்', hi: 'शुभ संध्या');
  }

  // Dashboard
  String get searchHint => _pick(
        en: 'Search forms, guides, or categories...',
        ta: 'படிவங்கள், வழிகாட்டிகள் அல்லது வகைகளைத் தேடு...',
        hi: 'फ़ॉर्म, गाइड या श्रेणियाँ खोजें...',
      );
  String get quickActions => _pick(
        en: 'Quick Actions',
        ta: 'விரைவு செயல்கள்',
        hi: 'त्वरित कार्य',
      );
  String get quickActionsSubtitle => _pick(
        en: 'Jump straight into your most-used workflows.',
        ta: 'அதிகம் பயன்படுத்தும் படிவங்களுக்கு உடனே செல்லுங்கள்.',
        hi: 'अपने मुख्य फ़ॉर्म पर तुरंत जाएँ।',
      );
  String get newProfile => _pick(en: 'New Profile', ta: 'புதிய சுயவிவரம்', hi: 'नई प्रोफ़ाइल');
  String get feedback => _pick(en: 'Feedback', ta: 'கருத்து', hi: 'फ़ीडबैक');
  String get survey => _pick(en: 'Survey', ta: 'கணக்கெடுப்பு', hi: 'सर्वेक्षण');
  String get checklists => _pick(en: 'Checklists', ta: 'சரிபார்ப்பு', hi: 'चेकलिस्ट');

  String get eligibilityChecker => _pick(
        en: 'Eligibility Checker',
        ta: 'தகுதி சரிபார்ப்பி',
        hi: 'पात्रता जाँच',
      );
  String get eligibilitySubtitle => _pick(
        en: 'Check age, income & residence for instant preliminary results.',
        ta: 'வயது, வருமானம் மற்றும் வசிப்பிடம் மூலம் தகுதியை அறியுங்கள்.',
        hi: 'उम्र, आय और निवास से तुरंत प्रारंभिक परिणाम जानें।',
      );
  String get sampleForms => _pick(
        en: 'Sample Forms',
        ta: 'மாதிரி படிவங்கள்',
        hi: 'नमूना फ़ॉर्म',
      );
  String get sampleFormsSubtitle => _pick(
        en: 'Field explanations, correct examples & common mistakes.',
        ta: 'விளக்கங்கள், சரியான உதாரணங்கள் மற்றும் பொதுவான தவறுகள்.',
        hi: 'फ़ील्ड विवरण, सही उदाहरण और सामान्य गलतियाँ।',
      );
  String get practiceQuizzes => _pick(
        en: 'Practice Quizzes',
        ta: 'பயிற்சி வினாடிவினா',
        hi: 'अभ्यास क्विज़',
      );
  String get practiceQuizzesSubtitle => _pick(
        en: 'Interactive MCQs with instant feedback & explanations.',
        ta: 'உடனடி முடிவு மற்றும் விளக்கத்துடன் வினாடிவினா.',
        hi: 'तुरंत परिणाम और व्याख्या के साथ MCQ क्विज़।',
      );
  String get savedGuides => _pick(
        en: 'Saved Guides',
        ta: 'சேமித்த வழிகாட்டிகள்',
        hi: 'सहेजे गए गाइड',
      );
  String get categories => _pick(en: 'Categories', ta: 'வகைகள்', hi: 'श्रेणियाँ');
  String get popularForms => _pick(
        en: 'Popular Forms',
        ta: 'பிரபல படிவங்கள்',
        hi: 'लोकप्रिय फ़ॉर्म',
      );
  String get recentGuides => _pick(
        en: 'Recent Guides',
        ta: 'சமீபத்திய வழிகாட்டிகள்',
        hi: 'हाल के गाइड',
      );
  String get seeDirectory => _pick(
        en: 'See Directory',
        ta: 'பட்டியலைப் பார்க்க',
        hi: 'निर्देशिका देखें',
      );

  // Language & Settings
  String get languageTitle => _pick(en: 'Language', ta: 'மொழி', hi: 'भाषा');
  String get languageSubtitle => _pick(
        en: 'Choose your preferred app language.',
        ta: 'உங்கள் விருப்பமான மொழியைத் தேர்ந்தெடுக்கவும்.',
        hi: 'अपनी पसंदीदा ऐप भाषा चुनें।',
      );
  String get selectLanguage => _pick(
        en: 'Select Language',
        ta: 'மொழியைத் தேர்வுசெய்க',
        hi: 'भाषा चुनें',
      );
  String languageSavedMessage(AppLanguage lang) => switch (language) {
        AppLanguage.english => 'Language switched to ${lang.englishName}.',
        AppLanguage.tamil => 'மொழி ${lang.nativeName} ஆக மாற்றப்பட்டது.',
        AppLanguage.hindi => 'भाषा बदलकर ${lang.nativeName} कर दी गई है।',
      };
  String get settings => _pick(en: 'Settings', ta: 'அமைப்புகள்', hi: 'सेटिंग्स');
  String get appearance => _pick(en: 'Appearance', ta: 'தோற்றம்', hi: 'दिखावट');
  String get quizScores => _pick(en: 'Quiz Scores', ta: 'வினாடிவினா மதிப்பெண்', hi: 'क्विज़ स्कोर');
  String get helpCentre => _pick(en: 'Help Centre', ta: 'உதவி மையம்', hi: 'सहायता केंद्र');
  String get logOut => _pick(en: 'Log Out', ta: 'வெளியேறு', hi: 'लॉग आउट');
  String get exitGuest => _pick(
        en: 'Exit Guest & Sign In',
        ta: 'விருந்தினரிலிருந்து வெளியேறு',
        hi: 'गेस्ट से बाहर आएँ',
      );
}
