import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/calories/application/macro_goal_settings_controller.dart';
import 'package:yamt/features/calories/domain/macro_goal_settings.dart';

import '../../../helpers/memory_app_preferences.dart';

void main() {
  group('MacroGoalSettingsController', () {
    test('initializes with default settings when preferences are empty', () {
      final preferences = MemoryAppPreferences();
      final container = ProviderContainer(
        overrides: [appPreferencesProvider.overrideWithValue(preferences)],
      );
      addTearDown(container.dispose);

      final settings = container.read(macroGoalSettingsControllerProvider);

      // Sport follows the training days until the user sets it.
      expect(settings.isSportActive, isNull);
      expect(settings.customProteinMultiplier, isNull);
      expect(settings.customFatMultiplier, isNull);
    });

    test('initializes from stored preferences when present', () {
      const stored = MacroGoalSettings(
        isSportActive: false,
        customProteinMultiplier: 2.2,
        customFatMultiplier: 0.9,
      );
      final preferences = MemoryAppPreferences(
        initialStrings: {'macro_goal_settings_v1': stored.toJsonString()},
      );

      final container = ProviderContainer(
        overrides: [appPreferencesProvider.overrideWithValue(preferences)],
      );
      addTearDown(container.dispose);

      final settings = container.read(macroGoalSettingsControllerProvider);

      expect(settings.isSportActive, isFalse);
      expect(settings.customProteinMultiplier, 2.2);
      expect(settings.customFatMultiplier, 0.9);
    });

    test('updateSettings changes the state and stores it', () async {
      final preferences = MemoryAppPreferences();
      final container = ProviderContainer(
        overrides: [appPreferencesProvider.overrideWithValue(preferences)],
      );
      addTearDown(container.dispose);
      const next = MacroGoalSettings(
        isSportActive: true,
        customProteinMultiplier: 2,
      );

      await container
          .read(macroGoalSettingsControllerProvider.notifier)
          .updateSettings(next);

      expect(container.read(macroGoalSettingsControllerProvider), next);
      expect(
        MacroGoalSettings.fromJsonString(
          await preferences.getString('macro_goal_settings_v1'),
        ),
        next,
      );
    });

    for (final failByFalse in [true, false]) {
      test('updateSettings returns false and keeps the state when the write '
          '${failByFalse ? 'returns false' : 'throws'}', () async {
        final preferences = _FailingPreferences(failByFalse: failByFalse);
        final container = ProviderContainer(
          overrides: [appPreferencesProvider.overrideWithValue(preferences)],
        );
        addTearDown(container.dispose);
        final before = container.read(macroGoalSettingsControllerProvider);
        final states = <MacroGoalSettings>[];
        container.listen(
          macroGoalSettingsControllerProvider,
          (_, next) => states.add(next),
        );

        final saved = await container
            .read(macroGoalSettingsControllerProvider.notifier)
            .updateSettings(
              const MacroGoalSettings(
                isSportActive: true,
                customProteinMultiplier: 2,
              ),
            );

        expect(saved, isFalse);
        expect(states, isEmpty);
        expect(container.read(macroGoalSettingsControllerProvider), before);
        expect(await preferences.getString('macro_goal_settings_v1'), isNull);
      });
    }

    test('updateSettings returns true when the write works', () async {
      final container = ProviderContainer(
        overrides: [
          appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
        ],
      );
      addTearDown(container.dispose);

      final saved = await container
          .read(macroGoalSettingsControllerProvider.notifier)
          .updateSettings(const MacroGoalSettings(isSportActive: true));

      expect(saved, isTrue);
    });
  });
}

class _FailingPreferences extends MemoryAppPreferences {
  new({required this.failByFalse});

  final bool failByFalse;

  @override
  Future<bool> setString(String key, String value) async {
    if (failByFalse) return false;
    throw StateError('write failed');
  }
}
