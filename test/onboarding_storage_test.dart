import 'package:flutter_test/flutter_test.dart';
import 'package:re_connect/backend/onboarding/onboarding_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // Every test starts with empty, in-memory storage
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('a new install has not finished onboarding', () async {
    expect(await const OnboardingStorage().isCompleted(), isFalse);
  });

  test('finishing is remembered, and reset clears it', () async {
    const storage = OnboardingStorage();
    await storage.markCompleted();
    expect(await storage.isCompleted(), isTrue);

    await storage.reset();
    expect(await storage.isCompleted(), isFalse);
  });
}