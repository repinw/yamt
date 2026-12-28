import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/calories/domain/calorie_calculator_profile.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/calories/domain/macro_goal_settings.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_macro_goals_sheet/settings_macro_goals_sheet.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_macro_goals_sheet/settings_macro_goals_sheet_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../helpers/memory_app_preferences.dart';
import '../../../calories/support/fake_calories_repositories.dart';

void main() {
  testWidgets('SettingsMacroGoalsSheet renders and updates settings', (
    tester,
  ) async {
    final preferences = MemoryAppPreferences();

    await _pumpSheet(tester, preferences);
    await tester.pumpAndSettle();

    // Verify header and elements exist
    expect(find.text('Nährwert-Verteilung'), findsOneWidget);
    expect(
      find.byKey(SettingsMacroGoalsSheetKeys.sportActiveSwitch),
      findsOneWidget,
    );
    expect(
      find.byKey(SettingsMacroGoalsSheetKeys.proteinSlider),
      findsOneWidget,
    );
    expect(find.byKey(SettingsMacroGoalsSheetKeys.fatSlider), findsOneWidget);
    expect(find.byKey(SettingsMacroGoalsSheetKeys.resetButton), findsOneWidget);
    expect(find.byKey(SettingsMacroGoalsSheetKeys.saveButton), findsOneWidget);

    // Without a goal and a profile: 80 kg at 2500 kcal. The carb cap is
    // 250 g, protein takes the excess up to 2,0 g/kg (160 g), the rest goes
    // to fat: 860 kcal = 96 g = 1,2 g/kg.
    expect(find.textContaining('2,0 g/kg'), findsOneWidget);
    expect(find.textContaining('1,2 g/kg'), findsOneWidget);

    // Toggle sport switch on -> protein stays the same while maintaining
    await tester.tap(find.byKey(SettingsMacroGoalsSheetKeys.sportActiveSwitch));
    await tester.pumpAndSettle();

    expect(find.textContaining('2,0 g/kg'), findsOneWidget);
    expect(find.textContaining('1,2 g/kg'), findsOneWidget);

    // Toggle back off -> inactive defaults again
    await tester.tap(find.byKey(SettingsMacroGoalsSheetKeys.sportActiveSwitch));
    await tester.pumpAndSettle();

    // Reset button should keep inactive defaults
    await tester.ensureVisible(
      find.byKey(SettingsMacroGoalsSheetKeys.resetButton),
    );
    await tester.tap(find.byKey(SettingsMacroGoalsSheetKeys.resetButton));
    await tester.pumpAndSettle();

    expect(find.textContaining('2,0 g/kg'), findsOneWidget);
    expect(find.textContaining('1,2 g/kg'), findsOneWidget);

    // Save
    await tester.ensureVisible(
      find.byKey(SettingsMacroGoalsSheetKeys.saveButton),
    );
    await tester.tap(find.byKey(SettingsMacroGoalsSheetKeys.saveButton));
    await tester.pumpAndSettle();
  });

  testWidgets(
    'displays budget exceeded warning and 0g carbs when goal is exceeded',
    (tester) async {
      // 900 kcal goal with 80kg male without training days:
      // 1.6 P * 80kg = 128g (512 kcal)
      // 0.8 F * 80kg = 64g (576 kcal)
      // Total: 1088 kcal > 900 kcal
      final preferences = MemoryAppPreferences();

      await _pumpSheet(
        tester,
        preferences,
        goal: CalorieGoalSettings.single(
          dailyKcalGoal: 900,
          effectiveDate: DateTime(2026),
          calculatorProfile: const CalorieCalculatorProfile(
            sex: CalorieCalculatorSex.male,
            weightKg: 80,
            heightCm: 180,
            ageYears: 30,
            activityLevel: 1.55,
            goalMode: CalorieGoalMode.maintain,
            goalSpeedKgPerWeek: 0,
          ),
        ),
      );

      // Budget exceeded warning must be visible
      expect(
        find.text('Eiweiß und Fett übersteigen das Tages-Kalorienziel'),
        findsOneWidget,
      );

      // Carbs must be 0g (0%) in the preview pill
      expect(find.text('0 g'), findsOneWidget);
      expect(find.text('0 %'), findsOneWidget);
    },
  );

  testWidgets('saving without moving the protein slider keeps the default', (
    tester,
  ) async {
    final preferences = MemoryAppPreferences();

    await _pumpSheet(tester, preferences);
    await tester.pumpAndSettle();

    // The slider shows the 2,0 g/kg that the carb cap gives, not 1,6 g/kg.
    expect(find.textContaining('2,0 g/kg'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(SettingsMacroGoalsSheetKeys.saveButton),
    );
    await tester.tap(find.byKey(SettingsMacroGoalsSheetKeys.saveButton));
    await tester.pumpAndSettle();

    final saved = MacroGoalSettings.fromJsonString(
      await preferences.getString('macro_goal_settings_v1'),
    );
    expect(saved?.customProteinMultiplier, isNull);
  });

  testWidgets('a double tap on Speichern writes the settings once', (
    tester,
  ) async {
    final preferences = _SlowCountingPreferences();

    await _pumpSheet(tester, preferences);
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(SettingsMacroGoalsSheetKeys.saveButton),
    );

    // The second tap comes while the first write is still running.
    await tester.tap(find.byKey(SettingsMacroGoalsSheetKeys.saveButton));
    await tester.pump(const Duration(milliseconds: 10));
    await tester.tap(find.byKey(SettingsMacroGoalsSheetKeys.saveButton));
    await tester.pumpAndSettle();

    expect(preferences.macroWrites, 1);
  });

  testWidgets('initializes with custom multipliers when previously stored', (
    tester,
  ) async {
    const stored = MacroGoalSettings(
      customProteinMultiplier: 2.5,
      customFatMultiplier: 1.3,
    );
    final preferences = MemoryAppPreferences(
      initialStrings: {'macro_goal_settings_v1': stored.toJsonString()},
    );

    await _pumpSheet(tester, preferences);
    await tester.pumpAndSettle();

    // Custom values should be rendered
    expect(find.textContaining('2,5 g/kg'), findsOneWidget);
    expect(find.textContaining('1,3 g/kg'), findsOneWidget);
  });
}

/// Opens the sheet with a fixed day and the goal in a fake repository.
Future<void> _pumpSheet(
  WidgetTester tester,
  AppPreferences preferences, {
  CalorieGoalSettings? goal,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appPreferencesProvider.overrideWithValue(preferences),
        clockProvider.overrideWithValue(() => DateTime(2026, 2, 10, 9)),
        calorieSettingsRepositoryProvider.overrideWithValue(
          FakeCalorieSettingsRepository(initialSettings: goal),
        ),
      ],
      child: const MaterialApp(
        locale: Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SettingsMacroGoalsSheet()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Counts the writes of the macro settings; each one takes a moment.
class _SlowCountingPreferences extends MemoryAppPreferences {
  int macroWrites = 0;

  @override
  Future<bool> setString(String key, String value) async {
    if (key == 'macro_goal_settings_v1') macroWrites += 1;
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return await super.setString(key, value);
  }
}
