import 'dart:developer' show log;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/preferences/preference_key.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/diary/data/diary_intro_seen_preference.dart';

part 'diary_intro_controller.g.dart';

/// Whether the sheet that explains the diary is still to be shown to the
/// signed-in user on this device.
@riverpod
class DiaryIntroController extends _$DiaryIntroController {
  late FlagPreference _seen;

  @override
  bool build() {
    final uid = ref.watch(authStateChangesProvider).asData?.value?.uid;
    if (uid == null) {
      return false;
    }
    _seen = diaryIntroSeen.forUser(uid);
    return !_seen.isOnSync(ref.watch(appPreferencesProvider));
  }

  /// Never shows the sheet again.
  Future<void> markSeen() async {
    if (!state) {
      return;
    }
    state = false;
    try {
      await _seen.set(ref.read(appPreferencesProvider), on: true);
    } on Object catch (error, stackTrace) {
      // The sheet stays away until the app starts again.
      log(
        'Failed to store that the diary was explained.',
        name: 'DiaryIntroController',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
