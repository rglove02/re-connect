import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Remembers on the device whether the user has finished onboarding
class OnboardingStorage {
  const OnboardingStorage();

  static const _completedKey = 'onboarding.completed';

  Future<bool> isCompleted() async {
    final store = await SharedPreferences.getInstance();
    return store.getBool(_completedKey) ?? false;
  }

  Future<void> markCompleted() async {
    final store = await SharedPreferences.getInstance();
    await store.setBool(_completedKey, true);
  }

  // For testing onboarding shows again on the next launch
  Future<void> reset() async {
    final store = await SharedPreferences.getInstance();
    await store.remove(_completedKey);
  }
}

final onboardingStorageProvider = Provider<OnboardingStorage>(
  (ref) => const OnboardingStorage(),
);
