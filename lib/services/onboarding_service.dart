import 'package:shared_preferences/shared_preferences.dart';

/// Tracks whether the user has already seen (and dismissed) the onboarding
/// flow.
///
/// Persisted with [SharedPreferences] so the intro screens only ever appear on
/// the very first launch of the app and never again afterwards.
class OnboardingService {
  static const String _prefsKey = 'onboarding_completed';

  /// Returns `false` on the first launch, `true` once the user has gone
  /// through (or skipt) the onboarding.
  Future<bool> isCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_prefsKey) ?? false;
  }

  /// Persists that the user has seen the onboarding.
  Future<void> markCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefsKey, true);
  }
}

/// Globally shared onboarding state store.
final OnboardingService onboardingService = OnboardingService();
