import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/onboarding/data/'
    'calorie_goal_onboarding_preferences.dart';

import '../../../helpers/memory_app_preferences.dart';

void main() {
  group('calorie goal onboarding preferences', () {
    test('builds a stable user-specific completion key', () {
      expect(
        calorieGoalOnboardingCompletion.forUser('user-123').name,
        'calorie_goal_onboarding_completed:user-123',
      );
    });

    test('uses a compact completion marker value', () async {
      final preferences = MemoryAppPreferences();
      await calorieGoalOnboardingCompletion
          .forUser('user-123')
          .set(preferences, on: true);
      expect(
        preferences.getStringSync('calorie_goal_onboarding_completed:user-123'),
        '1',
      );
    });
  });
}
