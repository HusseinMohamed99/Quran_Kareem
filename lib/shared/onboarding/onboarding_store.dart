import 'package:shared_preferences/shared_preferences.dart';

/// Persistent seen flag for the 3-page onboarding flow.
class OnboardingStore {
  static const String onboardingSeenKey = 'onboarding_seen';

  static Future<bool> isSeen() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(onboardingSeenKey) ?? false;
  }

  static Future<void> markSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(onboardingSeenKey, true);
  }
}
