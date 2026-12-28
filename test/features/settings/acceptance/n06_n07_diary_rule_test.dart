// N6 and N7 of lib/features/settings/CRITERIA.md (#1064): the grams of the
// preview are the diary's own rule for the base goal, and the warning shows
// only when that rule cannot make protein and fat fit. The diary runs in the
// same account, through the real providers; the expected grams are the ones
// that the diary shows after "Speichern", never a number computed here.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/local_day_window.dart';

import 'macro_goals_harness.dart';

/// A day without adjustment and without carryover: no training days, one
/// goal of [goalKcal] (plus `moveKcal` of the daily Verbrauch today).
DiaryAcceptanceHarness _account(double goalKcal) =>
    DiaryAcceptanceHarness(now: morningOf(runDay(0)), goalKcal: goalKcal);

typedef _Case = ({
  String name,
  double goalKcal,
  double move,
  double? protein,
  double? fat,
});

const _cases = <_Case>[
  (
    name: 'untouched sliders',
    goalKcal: 2200,
    move: 0,
    protein: null,
    fat: null,
  ),
  (name: 'protein 2,0, fat 0,8', goalKcal: 2000, move: 0, protein: 2, fat: 0.8),
  (
    name: 'protein 2,5, fat 1,0 on 1.500 (fat lowered by the rule)',
    goalKcal: 1500,
    move: 0,
    protein: 2.5,
    fat: 1,
  ),
  (
    name: 'protein 3,0, fat 1,0 on 1.000 (cannot fit)',
    goalKcal: 1000,
    move: 0,
    protein: 3,
    fat: 1,
  ),
  (
    name: 'protein 2,5, fat 0,8 on 1.700 (fat lowered)',
    goalKcal: 1700,
    move: 0,
    protein: 2.5,
    fat: 0.8,
  ),
  (
    name: 'protein 2,5, fat 0,8 on 3.000 (fat raised)',
    goalKcal: 3000,
    move: 0,
    protein: 2.5,
    fat: 0.8,
  ),
  (
    name: 'protein 1,2, fat 1,6 on 2.480 (base from the daily Verbrauch)',
    goalKcal: 2094,
    move: 386,
    protein: 1.2,
    fat: 1.6,
  ),
];

/// Opens the sheet of [c], sets its sliders, reads the preview and whether
/// the warning shows, saves, and reads what the diary shows for today.
Future<({Preview preview, bool warning, Map<Macro, int> diary})> _throughDiary(
  WidgetTester tester,
  _Case c,
) async {
  final account = _account(c.goalKcal);
  await pumpAccountDiary(
    tester,
    account,
    tdee: c.move == 0 ? null : () async => {localDayKey(runDay(0)): c.move},
  );
  await showSettingsPage(tester, account);
  await openSheet(tester);
  if (c.protein != null) await setProtein(tester, c.protein!);
  if (c.fat != null) await setFat(tester, c.fat!);
  final preview = readPreview(tester);
  final warning = warningShows(tester);

  await tapSave(tester);
  expect(sheetIsOpen(), isFalse, reason: 'the sheet closes after saving');
  await account.pop(tester);
  await waitForSnackBarToPass(tester);
  return (
    preview: preview,
    warning: warning,
    diary: await diaryMacroTargets(tester),
  );
}

void main() {
  group('N6', () {
    for (final c in _cases) {
      testWidgets('N6: ${c.name}: the preview shows the grams that the diary '
          'shows after "Speichern"', (tester) async {
        final run = await _throughDiary(tester, c);

        expect(
          run.preview.grams,
          [
            run.diary[Macro.fat],
            run.diary[Macro.carbs],
            run.diary[Macro.protein],
          ],
          reason:
              'fat, carbs, protein of the preview (${run.preview.kcal} kcal) '
              'against the diary',
        );
      });
    }
  });

  group('N7', () {
    // The diary's grams, after its rule, say whether protein plus fat still
    // hold more kcal than the base goal: the warning shows exactly then.
    for (final c in _cases) {
      testWidgets('N7: ${c.name}: the warning shows exactly when protein and '
          'fat after the diary rule hold more kcal than the base goal', (
        tester,
      ) async {
        final run = await _throughDiary(tester, c);

        final held = run.diary[Macro.protein]! * 4 + run.diary[Macro.fat]! * 9;
        expect(
          run.warning,
          held > run.preview.kcal!,
          reason:
              'the diary gives protein ${run.diary[Macro.protein]} g and fat '
              '${run.diary[Macro.fat]} g = $held kcal against a base goal of '
              '${run.preview.kcal} kcal',
        );
      });
    }

    testWidgets('N7: protein 2,5 and fat 1,0 on a base goal of 1.500: the '
        'rule lowers fat, so no warning and not 0 g carbs', (tester) async {
      final account = _account(1500);
      await pumpAccountDiary(tester, account);
      await showSettingsPage(tester, account);
      await openSheet(tester);
      await setProtein(tester, 2.5);
      await setFat(tester, 1);

      expect(warningShows(tester), isFalse);
      final preview = readPreview(tester);
      expect(
        preview.macros[Macro.carbs]!.grams,
        greaterThan(0),
        reason: 'the preview must not keep the set fat and show 0 g carbs',
      );
      expect(
        preview.macros[Macro.fat]!.grams,
        lessThan(80),
        reason: 'fat is lowered from the set 80 g',
      );
    });

    testWidgets('N7: base goal 2.000, protein 2,5 and fat 0,8: no warning', (
      tester,
    ) async {
      final account = _account(2000);
      await pumpAccountDiary(tester, account);
      await showSettingsPage(tester, account);
      await openSheet(tester);
      await setProtein(tester, 2.5);
      await setFat(tester, 0.8);

      expect(warningShows(tester), isFalse);
    });

    testWidgets('N7: protein 3,0 on a base goal of 1.000 cannot fit even '
        'with the lowest fat: the warning shows', (tester) async {
      final account = _account(1000);
      await pumpAccountDiary(tester, account);
      await showSettingsPage(tester, account);
      await openSheet(tester);
      await setProtein(tester, 3);
      await setFat(tester, 1);

      expect(warningShows(tester), isTrue);
    });
  });
}
