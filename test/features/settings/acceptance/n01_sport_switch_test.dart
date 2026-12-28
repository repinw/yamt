// N1 of lib/features/settings/CRITERIA.md (#1064): an untouched "Sportlich
// aktiv" stays automatic after "Speichern". The profile has training days (a
// profile without them hides the old fault). Both what the user sees later
// (the switch follows a later change of the training days) and what the
// device stores (no `is_sport_active`) are looked at.
//
// "Later in the profile" is the Kalorienrechner's save: it replaces the
// profile and so its training weekdays, which is what the sheet reads.
import 'package:flutter_test/flutter_test.dart';

import 'macro_goals_harness.dart';

const int _monday = DateTime.monday;
const int _wednesday = DateTime.wednesday;
const int _friday = DateTime.friday;

/// A goal of 1.700 kcal while losing weight: there the sport recommendation
/// gives more protein than the other one, so a switch that follows the
/// training days shows in the grams, too.
DiaryAcceptanceHarness _account({List<int> weekdays = const []}) =>
    DiaryAcceptanceHarness(
      now: morningOf(runDay(0)),
      goalKcal: 1700,
      trainingWeekdays: weekdays,
    );

int _protein(WidgetTester tester) =>
    readPreview(tester).macros[Macro.protein]!.grams;

/// Saves, waits for the message to pass, and returns the stored JSON.
Future<Map<String, dynamic>?> _saveAndRead(
  WidgetTester tester,
  DiaryAcceptanceHarness account,
) async {
  await tapSave(tester);
  expect(sheetIsOpen(), isFalse, reason: 'the sheet closes after saving');
  await waitForSnackBarToPass(tester);
  return await storedMacroSettings(account.preferences);
}

void main() {
  testWidgets('N1: automatic, training days Mo and Mi: protein moved, switch '
      'untouched; Speichern; training days all removed: the switch shows '
      'off', (tester) async {
    final account = _account(weekdays: [_monday, _wednesday]);
    await openSettings(tester, account);
    await openSheet(tester);
    expect(sportSwitchOn(tester), isTrue, reason: 'fixture: Mo, Mi give on');
    await setProtein(tester, 2.3);

    final stored = await _saveAndRead(tester, account);
    expect(
      stored?.containsKey('is_sport_active') ?? false,
      isFalse,
      reason: 'the switch was not touched, so nothing says it was set',
    );
    await saveProfileWithTrainingWeekdays(tester, account, const []);
    await reopenSheet(tester);

    expect(sportSwitchOn(tester), isFalse);
  });

  testWidgets('N1: automatic, no training days: nothing changed; Speichern; '
      'training days Mo, Mi, Fr added: the switch shows on and protein '
      'follows the recommendation for sport', (tester) async {
    final account = _account();
    await openSettings(tester, account);
    await openSheet(tester);
    expect(sportSwitchOn(tester), isFalse, reason: 'fixture: no days, off');

    final stored = await _saveAndRead(tester, account);
    expect(
      stored?.containsKey('is_sport_active') ?? false,
      isFalse,
      reason: 'nothing was set, so the switch stays automatic',
    );
    await saveProfileWithTrainingWeekdays(tester, account, [
      _monday,
      _wednesday,
      _friday,
    ]);
    await reopenSheet(tester);

    expect(sportSwitchOn(tester), isTrue, reason: 'the switch follows');
    final proteinOnOpening = _protein(tester);
    await tapSportSwitch(tester);
    final proteinWithoutSport = _protein(tester);
    await tapSportSwitch(tester);
    final proteinWithSport = _protein(tester);
    expect(
      proteinWithSport,
      greaterThan(proteinWithoutSport),
      reason: 'fixture: the sport recommendation gives more protein',
    );
    expect(
      proteinOnOpening,
      proteinWithSport,
      reason: 'protein on opening is the recommendation for sport',
    );
  });

  testWidgets('N1: set to on, no training days: switch untouched; Speichern; '
      'days added, then all removed again: the switch stays on', (
    tester,
  ) async {
    final account = _account();
    await seedMacroSettings(account, {'is_sport_active': true});
    await openSettings(tester, account);
    await openSheet(tester);
    expect(sportSwitchOn(tester), isTrue, reason: 'fixture: set to on');

    final stored = await _saveAndRead(tester, account);
    expect(stored?['is_sport_active'], isTrue, reason: 'the choice stays');
    await saveProfileWithTrainingWeekdays(tester, account, [
      _monday,
      _wednesday,
      _friday,
    ]);
    await saveProfileWithTrainingWeekdays(tester, account, const []);
    await reopenSheet(tester);

    expect(sportSwitchOn(tester), isTrue);
  });

  testWidgets('N1: set to off, training days Mo, Mi: switch untouched; '
      'Speichern; training day Fr added: the switch stays off', (tester) async {
    final account = _account(weekdays: [_monday, _wednesday]);
    await seedMacroSettings(account, {'is_sport_active': false});
    await openSettings(tester, account);
    await openSheet(tester);
    expect(sportSwitchOn(tester), isFalse, reason: 'fixture: set to off');

    final stored = await _saveAndRead(tester, account);
    expect(stored?['is_sport_active'], isFalse, reason: 'the choice stays');
    await saveProfileWithTrainingWeekdays(tester, account, [
      _monday,
      _wednesday,
      _friday,
    ]);
    await reopenSheet(tester);

    expect(sportSwitchOn(tester), isFalse);
  });

  testWidgets('N1: automatic, training days Mo, Mi: switch tapped to off; '
      'Speichern; training day Fr added: the switch stays off', (tester) async {
    final account = _account(weekdays: [_monday, _wednesday]);
    await openSettings(tester, account);
    await openSheet(tester);
    expect(sportSwitchOn(tester), isTrue, reason: 'fixture: Mo, Mi give on');
    await tapSportSwitch(tester);
    expect(sportSwitchOn(tester), isFalse);

    final stored = await _saveAndRead(tester, account);
    expect(stored?['is_sport_active'], isFalse, reason: 'tapped, so set');
    await saveProfileWithTrainingWeekdays(tester, account, [
      _monday,
      _wednesday,
      _friday,
    ]);
    await reopenSheet(tester);

    expect(sportSwitchOn(tester), isFalse);
  });

  testWidgets('N1: automatic, training days Mo, Mi: switch tapped to off and '
      'on again; Speichern; training days all removed: the switch stays on', (
    tester,
  ) async {
    final account = _account(weekdays: [_monday, _wednesday]);
    await openSettings(tester, account);
    await openSheet(tester);
    await tapSportSwitch(tester);
    await tapSportSwitch(tester);
    expect(sportSwitchOn(tester), isTrue);

    final stored = await _saveAndRead(tester, account);
    expect(stored?['is_sport_active'], isTrue, reason: 'tapped, so set');
    await saveProfileWithTrainingWeekdays(tester, account, const []);
    await reopenSheet(tester);

    expect(sportSwitchOn(tester), isTrue);
  });

  testWidgets('N1: automatic, training days Mo, Mi: switch tapped to off, '
      'sheet closed without Speichern: nothing changed', (tester) async {
    final account = _account(weekdays: [_monday, _wednesday]);
    await openSettings(tester, account);
    await openSheet(tester);
    await tapSportSwitch(tester);
    expect(sportSwitchOn(tester), isFalse);

    await closeSheetWithoutSaving(tester);
    expect(
      (await storedMacroSettings(account.preferences))
              ?.containsKey('is_sport_active') ??
          false,
      isFalse,
      reason: 'nothing was saved',
    );
    await reopenSheet(tester);
    expect(sportSwitchOn(tester), isTrue, reason: 'on again when reopened');
    await closeSheetWithoutSaving(tester);

    await saveProfileWithTrainingWeekdays(tester, account, const []);
    await reopenSheet(tester);
    expect(sportSwitchOn(tester), isFalse, reason: 'still follows the days');
  });
}
