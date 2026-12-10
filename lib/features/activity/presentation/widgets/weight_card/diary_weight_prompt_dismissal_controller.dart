import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/preferences/preference_key.dart';
import 'package:yamt/features/auth/data/auth_service.dart';

part 'diary_weight_prompt_dismissal_controller.g.dart';

const _dismissedDay = PerUserPreference<StringPreference>(
  'calorie_today_weight_prompt_dismissed_day',
  StringPreference.new,
);

/// Stores the last diary day where the user dismissed the weight prompt.
@riverpod
class DiaryWeightPromptDismissalController
    extends _$DiaryWeightPromptDismissalController {
  @override
  String? build() {
    ref.watch(authStateChangesProvider);
    return _preference.readSync(ref.read(appPreferencesProvider));
  }

  /// Dismiss prompt for [day].
  Future<void> dismissForDay(DateTime day) async {
    final dayKey = localDayKey(day);
    if (state == dayKey) {
      return;
    }

    state = dayKey;
    await _preference.write(ref.read(appPreferencesProvider), dayKey);
  }

  StringPreference get _preference =>
      _dismissedDay.forUserOrLocal(_currentUserId());

  String? _currentUserId() {
    try {
      return ref.read(authStateChangesProvider).asData?.value?.uid;
    } on Object catch (_) {
      // Treat missing auth context as local-only dismissal state.
      return null;
    }
  }
}
