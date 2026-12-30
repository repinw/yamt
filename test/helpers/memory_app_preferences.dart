import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/diary/data/diary_intro_seen_preference.dart';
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
      // Written raw, not through the flag: a subclass may refuse setString.
      _strings[calorieGoalOnboardingCompletion.forUser(userId).name] = '1';
    }
  }

  /// The sheet that explains the diary counts as seen, so it does not cover
  /// the diary in tests of other things; storing '' for it shows it.
  String? _string(String key) =>
      _strings[key] ?? (diaryIntroSeen.owns(key) ? 'true' : null);

  final Map<String, String> _strings = <String, String>{};
  final Map<String, int> _ints = <String, int>{};

  @override
  String? getStringSync(String key) => _string(key);

  @override
  int? getIntSync(String key) => _ints[key];

  @override
  Future<String?> getString(String key) async => _string(key);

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
