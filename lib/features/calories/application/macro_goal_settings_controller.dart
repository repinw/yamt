import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/preferences/preference_key.dart';
import 'package:yamt/core/utils/log_failure.dart';
import 'package:yamt/features/calories/domain/macro_goal_settings.dart';

part 'macro_goal_settings_controller.g.dart';

const _macroGoalSettings = StringPreference('macro_goal_settings_v1');

/// Manages persisted macro goal settings.
@Riverpod(keepAlive: true)
class MacroGoalSettingsController extends _$MacroGoalSettingsController {
  @override
  MacroGoalSettings build() {
    final preferences = ref.watch(appPreferencesProvider);
    final storedJson = _macroGoalSettings.readSync(preferences);
    if (storedJson != null) {
      final parsed = MacroGoalSettings.fromJsonString(storedJson);
      if (parsed != null) {
        return parsed;
      }
    }

    unawaited(_loadSavedSettings());
    return const MacroGoalSettings();
  }

  Future<void> _loadSavedSettings() async {
    final storedJson = await _macroGoalSettings.read(
      ref.read(appPreferencesProvider),
    );
    if (!ref.mounted || storedJson == null) {
      return;
    }
    final parsed = MacroGoalSettings.fromJsonString(storedJson);
    if (parsed != null) {
      state = parsed;
    }
  }

  /// Persists [nextSettings] and then shows them. Returns false, keeping the
  /// old settings, when the device did not store them.
  Future<bool> updateSettings(MacroGoalSettings nextSettings) async {
    try {
      final stored = await _macroGoalSettings.write(
        ref.read(appPreferencesProvider),
        nextSettings.toJsonString(),
      );
      if (!stored) return false;
    } on Object catch (error, stackTrace) {
      logFailure(
        'Could not save the macro settings.',
        'MacroGoalSettingsController',
        error,
        stackTrace,
      );
      return false;
    }
    if (ref.mounted) state = nextSettings;
    return true;
  }
}
