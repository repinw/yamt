// N3 of lib/features/settings/CRITERIA.md (#1064): protein and fat that the
// user did not set stay automatic after "Speichern", also when the app itself
// lowered or raised them in the preview. What the device stores says which
// is which; what the sheet shows when it opens again says that they follow.
// "Auf Empfehlung zurücksetzen" makes them and the switch automatic again.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_macro_goals_sheet/settings_macro_goals_sheet_keys.dart';

import 'macro_goals_harness.dart';

const Key _fatSlider = SettingsMacroGoalsSheetKeys.fatSlider;
const Key _proteinSlider = SettingsMacroGoalsSheetKeys.proteinSlider;

/// Losing weight at [goalKcal]; 1.300 kcal is so small that the preview lowers
/// fat from 64 g to keep 100 g of carbs (N10).
DiaryAcceptanceHarness _account(
  double goalKcal, {
  bool newGoalRun = false,
  List<int> weekdays = const [],
}) => DiaryAcceptanceHarness(
  trainingWeekdays: weekdays,
  now: morningOf(runDay(0)),
  goalKcal: goalKcal,
  // The first goal started a week ago, so a goal set today is a new one.
  goalStart: newGoalRun ? runDay(-7) : null,
);

Future<Map<String, dynamic>> _save(
  WidgetTester tester,
  DiaryAcceptanceHarness account,
) async {
  await tapSave(tester);
  expect(sheetIsOpen(), isFalse, reason: 'the sheet closes after saving');
  await waitForSnackBarToPass(tester);
  return await storedMacroSettings(account.preferences) ?? const {};
}

double _perKg(WidgetTester tester, Key key) =>
    double.parse(gramsPerKgText(tester, key).replaceAll(',', '.'));

void main() {
  testWidgets('N3: both automatic, nothing touched, the preview shows fat '
      'lowered: after Speichern both stay automatic; a higher base goal '
      'later: fat at the recommendation; the switch turning on later: '
      'protein at the recommendation for sport', (tester) async {
    final account = _account(1300, newGoalRun: true);
    await openSettings(tester, account);
    await openSheet(tester);
    expect(
      readPreview(tester).macros[Macro.fat]!.grams,
      lessThan(64),
      reason: 'fixture: the preview lowers fat from the recommended 64 g',
    );

    final stored = await _save(tester, account);
    expect(stored.containsKey('custom_fat_multiplier'), isFalse);
    expect(stored.containsKey('custom_protein_multiplier'), isFalse);
    expect(stored.containsKey('is_sport_active'), isFalse);

    // The base goal rises so far that no adjustment is needed (2.000 kcal:
    // carbs exactly at the cap, fat 64 g).
    await account.setGoalChange(
      tester,
      GoalChange(setOn: runDay(0), countsFrom: runDay(0), kcal: 2000),
    );
    await reopenSheet(tester);
    expect(gramsBesideSlider(tester, _fatSlider), 64);
    expect(_perKg(tester, _fatSlider), 0.8, reason: 'the recommendation');
    expect(fatThumb(tester), closeTo(0.8, 0.01));

    // The training days arrive later: the switch turns on by itself.
    await saveProfileWithTrainingWeekdays(tester, account, [
      DateTime.monday,
      DateTime.wednesday,
      DateTime.friday,
    ]);
    await closeSheetWithoutSaving(tester);
    await reopenSheet(tester);
    expect(sportSwitchOn(tester), isTrue);
    final proteinOnOpening = readPreview(tester).macros[Macro.protein]!.grams;
    await tapSportSwitch(tester);
    await tapSportSwitch(tester);
    expect(
      readPreview(tester).macros[Macro.protein]!.grams,
      proteinOnOpening,
      reason: 'protein on opening is the recommendation for sport',
    );
  });

  testWidgets('N3: both automatic, only the switch tapped: protein and fat '
      'automatic, the switch set', (tester) async {
    final account = _account(2200);
    await openSettings(tester, account);
    await openSheet(tester);
    await tapSportSwitch(tester);

    final stored = await _save(tester, account);

    expect(stored.containsKey('custom_protein_multiplier'), isFalse);
    expect(stored.containsKey('custom_fat_multiplier'), isFalse);
    expect(stored['is_sport_active'], isTrue);
  });

  testWidgets('N3: fat automatic, protein moved to 2,4 g/kg: protein set to '
      '2,4, fat automatic', (tester) async {
    final account = _account(2200);
    await openSettings(tester, account);
    await openSheet(tester);
    await setProtein(tester, 2.4);

    final stored = await _save(tester, account);

    expect(stored['custom_protein_multiplier'], 2.4);
    expect(stored.containsKey('custom_fat_multiplier'), isFalse);
  });

  testWidgets('N3: protein set 2,2 g/kg, nothing touched: protein stays set to '
      '2,2', (tester) async {
    final account = _account(2200);
    await seedMacroSettings(account, {'custom_protein_multiplier': 2.2});
    await openSettings(tester, account);
    await openSheet(tester);

    final stored = await _save(tester, account);

    expect(stored['custom_protein_multiplier'], 2.2);
  });

  testWidgets('N3: fat set 1,0 g/kg, nothing touched, the preview shows fat '
      'adjusted: fat stays set to 1,0, not the adjusted value', (tester) async {
    final account = _account(1300);
    await seedMacroSettings(account, {'custom_fat_multiplier': 1.0});
    await openSettings(tester, account);
    await openSheet(tester);
    expect(
      readPreview(tester).macros[Macro.fat]!.grams,
      lessThan(80),
      reason: 'fixture: the preview lowers the set 80 g of fat',
    );

    final stored = await _save(tester, account);

    expect(stored['custom_fat_multiplier'], 1.0);
  });

  testWidgets('N3: fat moved away and back onto the value the thumb showed: '
      'fat set to that value', (tester) async {
    final account = _account(3000, newGoalRun: true);
    await openSettings(tester, account);
    await openSheet(tester);
    final shown = fatThumb(tester);
    await setFat(tester, shown == 1.0 ? 1.2 : 1.0);
    await setFat(tester, shown);

    final stored = await _save(tester, account);

    expect(
      stored['custom_fat_multiplier'],
      closeTo(shown, 0.001),
      reason: 'a slider moved and put back counts as set',
    );
  });

  testWidgets('N3: protein moved away and back onto the value the thumb '
      'showed: protein set to that value', (tester) async {
    final account = _account(2200);
    await openSettings(tester, account);
    await openSheet(tester);
    final shown = double.parse(
      sliderValue(tester, _proteinSlider).toStringAsFixed(1),
    );
    await setProtein(tester, shown == 2.0 ? 2.4 : 2.0);
    await setProtein(tester, shown);

    final stored = await _save(tester, account);

    expect(
      stored['custom_protein_multiplier'],
      closeTo(shown, 0.001),
      reason: 'a slider moved and put back counts as set',
    );
  });

  testWidgets('N3: protein and fat set: "Auf Empfehlung zurücksetzen", then '
      'Speichern: protein and fat automatic', (tester) async {
    final account = _account(2200);
    await seedMacroSettings(account, {
      'custom_protein_multiplier': 2.2,
      'custom_fat_multiplier': 1.0,
    });
    await openSettings(tester, account);
    await openSheet(tester);
    await tapReset(tester);

    final stored = await _save(tester, account);

    expect(stored.containsKey('custom_protein_multiplier'), isFalse);
    expect(stored.containsKey('custom_fat_multiplier'), isFalse);
  });

  for (final (set, before, later) in [
    (true, <int>[], [DateTime.monday, DateTime.wednesday]),
    (false, [DateTime.monday, DateTime.wednesday], <int>[]),
  ]) {
    testWidgets('N3: switch set to ${set ? 'on' : 'off'}: "Auf Empfehlung '
        'zurücksetzen" then Speichern makes it follow the training days '
        'again', (tester) async {
      final account = _account(2200, newGoalRun: true, weekdays: before);
      await seedMacroSettings(account, {'is_sport_active': set});
      await openSettings(tester, account);
      await openSheet(tester);
      expect(sportSwitchOn(tester), set, reason: 'fixture: the set choice');

      await tapReset(tester);
      expect(sportSwitchOn(tester), !set, reason: 'follows the training days');

      final stored = await _save(tester, account);
      expect(stored.containsKey('is_sport_active'), isFalse);

      await saveProfileWithTrainingWeekdays(tester, account, later);
      await reopenSheet(tester);
      expect(sportSwitchOn(tester), set, reason: 'follows the later change');
    });
  }

  testWidgets('N3: "Auf Empfehlung zurücksetzen" without Speichern: the '
      'switch stays set', (tester) async {
    final account = _account(2200);
    await seedMacroSettings(account, {'is_sport_active': true});
    await openSettings(tester, account);
    await openSheet(tester);
    await tapReset(tester);
    await closeSheetWithoutSaving(tester);

    await reopenSheet(tester);
    expect(sportSwitchOn(tester), isTrue);
    final stored = await storedMacroSettings(account.preferences);
    expect(stored?['is_sport_active'], isTrue);
  });
}
