import '../models/user_profile.dart';

/// Simple localization map so Tamil (`ta`) and Hindi (`hi`) can be added
/// later without changing widget code.
class AppStrings {
  AppStrings._();

  static const Map<AppLanguage, Map<String, String>> _strings =
      <AppLanguage, Map<String, String>>{
    AppLanguage.en: <String, String>{
      'appName': 'Legal Awareness',
      'tabHome': 'Home',
      'tabCases': 'My Cases',
      'tabLearn': 'Learn',
      'tabMe': 'Me',
      'homeQuestion': 'What do you need today?',
      'homeActionBreached': "I think I've been breached",
      'homeActionReadiness': 'Check my readiness',
      'homeActionLearn': 'I want to learn',
      'onboardingSkip': 'Skip',
      'onboardingNext': 'Next',
      'onboardingStart': 'Get Started',
      'newCase': 'New case',
      'disclaimerShort': 'Educational information, not legal advice.',
    },
    AppLanguage.ta: <String, String>{
      // Future Tamil translations fall back to English until populated.
    },
    AppLanguage.hi: <String, String>{
      // Future Hindi translations fall back to English until populated.
    },
  };

  static String t(String key, [AppLanguage lang = AppLanguage.en]) {
    return _strings[lang]?[key] ?? _strings[AppLanguage.en]?[key] ?? key;
  }
}
