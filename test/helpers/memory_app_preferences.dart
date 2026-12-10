import 'dart:async';

import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/onboarding/data/'
    'calorie_goal_onboarding_preferences.dart';

class MemoryAppPreferences implements AppPreferences {
  new({
    Set<String> completedCalorieGoalOnboardingUserIds = const <String>{},
    Map<String, String>? initialStrings,
    Map<String, int>? initialInts,
  }) {
    if (initialStrings != null) {
      _strings.addAll(initialStrings);
    }
    if (initialInts != null) {
      _ints.addAll(initialInts);
    }
    for (final userId in completedCalorieGoalOnboardingUserIds) {
      // This store saves at once, so the marker is there when the
      // constructor returns.
      unawaited(
        calorieGoalOnboardingCompletion.forUser(userId).set(this, on: true),
      );
    }
  }

  final Map<String, String> _strings = <String, String>{};
  final Map<String, int> _ints = <String, int>{};

  @override
  String? getStringSync(String key) => _strings[key];

  @override
  int? getIntSync(String key) => _ints[key];

  @override
  Future<String?> getString(String key) async => _strings[key];

  @override
  Future<int?> getInt(String key) async => _ints[key];

  @override
  Future<bool> setString(String key, String value) async {
    _strings[key] = value;
    return true;
  }

  @override
  Future<bool> setInt(String key, int value) async {
    _ints[key] = value;
    return true;
  }

  @override
  Future<bool> remove(String key) async {
    _strings.remove(key);
    _ints.remove(key);
    return true;
  }

  @override
  Future<Set<String>> keys() async => {..._strings.keys, ..._ints.keys};
}
