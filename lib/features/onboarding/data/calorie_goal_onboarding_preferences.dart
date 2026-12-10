import 'package:yamt/core/preferences/preference_key.dart';

/// Whether a user finished the calorie goal onboarding on this device. Any
/// user's marker tells that the app was used here before.
final PerUserPreference<FlagPreference> calorieGoalOnboardingCompletion =
    PerUserPreference(
      'calorie_goal_onboarding_completed',
      (name) => FlagPreference.stringMarker(name, '1'),
    );
