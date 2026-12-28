// N4 and N5 of lib/features/settings/CRITERIA.md (#1064): the preview of the
// sheet "Nährwert-Verteilung" counts with the base goal of today, as the
// diary's "Tagesbudget-Details" show it, and follows when the daily Verbrauch
// finishes loading. A whole account runs; only the repositories are fake.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';

import 'macro_goals_harness.dart';

final DateTime _monday = runDay(0);
final DateTime _tuesday = runDay(1);
final DateTime _thursday = runDay(3);

/// The daily Verbrauch moves the goal of each of [days] by [kcal].
Future<Map<String, double>> Function() _moves(
  Iterable<DateTime> days,
  double kcal,
) =>
    () async => {for (final day in days) localDayKey(day): kcal};

/// Opens the diary, reads the base goal of today, opens Einstellungen and the
/// sheet, and expects the preview kcal to be [expectedBase]: the diary's rows
/// say [expectedBase] first (so the fixture is what the criterion says), the
/// stored goal differs from it when [storedDiffers].
Future<Preview> _previewAgainstDiary(
  WidgetTester tester,
  DiaryAcceptanceHarness account, {
  required int expectedBase,
  Future<Map<String, double>> Function()? tdee,
  bool storedDiffers = true,
  int? expectedAverage,
}) async {
  await pumpAccountDiary(tester, account, tdee: tdee);
  final rows = await readDiaryBaseRows(tester);
  expect(
    diaryBase(rows),
    expectedBase,
    reason: 'fixture: the diary shows the base goal $expectedBase ($rows)',
  );
  if (expectedAverage != null) {
    expect(
      rows.average,
      expectedAverage,
      reason: 'fixture: the weekly average',
    );
  }
  if (storedDiffers) {
    expect(
      storedGoal(account)?.round(),
      isNot(expectedBase),
      reason:
          'fixture: the stored goal differs from the base goal, else the '
          'row passes with the stored goal too',
    );
  }
  await showSettingsPage(tester, account);
  await openSheet(tester);
  return readPreview(tester);
}

DiaryAcceptanceHarness _account({
  required DateTime now,
  double goalKcal = 2094,
  Map<DateTime, double> eaten = const {},
  Set<DateTime> pauseDays = const {},
  List<int> trainingWeekdays = const [],
  double trainingSessionKcal = 250,
  GoalChange? goalChange,
  bool hasGoal = true,
}) => DiaryAcceptanceHarness(
  now: morningOf(now),
  // The first goal started a week earlier, so a goal set today is a new one.
  goalStart: runDay(-7),
  goalKcal: goalKcal,
  eaten: eaten,
  pauseDays: pauseDays,
  trainingWeekdays: trainingWeekdays,
  trainingSessionKcal: trainingSessionKcal,
  goalChange: goalChange,
  hasGoal: hasGoal,
);

void main() {
  group('N4', () {
    testWidgets('N4: the stored goal 2.094, the daily Verbrauch has moved the '
        "diary's goal to 2.480: the preview shows 2.480 kcal", (tester) async {
      final account = _account(now: _monday, eaten: {_monday: 1000});
      final preview = await _previewAgainstDiary(
        tester,
        account,
        expectedBase: 2480,
        tdee: _moves([_monday], 386),
      );
      expect(preview.kcal, 2480);
    });

    testWidgets('N4: a check-in today accepted a new goal: the preview shows '
        '2.300 kcal', (tester) async {
      // The goal is stored as 2.250; the daily Verbrauch of today adds 50.
      final account = _account(
        now: _monday,
        goalChange: GoalChange(setOn: _monday, countsFrom: _monday, kcal: 2250),
      );
      final preview = await _previewAgainstDiary(
        tester,
        account,
        expectedBase: 2300,
        tdee: _moves([_monday], 50),
      );
      expect(preview.kcal, 2300);
    });

    testWidgets('N4: a new goal saved in the Kalorienrechner today: the '
        'preview shows 1.950 kcal', (tester) async {
      final account = _account(
        now: _monday,
        goalChange: GoalChange(setOn: _monday, countsFrom: _monday, kcal: 1900),
      );
      final preview = await _previewAgainstDiary(
        tester,
        account,
        expectedBase: 1950,
        tdee: _moves([_monday], 50),
      );
      expect(preview.kcal, 1950);
    });

    testWidgets('N4: training day, three training days a week: the preview '
        'shows the weekly average 2.480, not 2.680', (tester) async {
      final account = _account(
        now: _monday,
        goalKcal: 2400,
        trainingWeekdays: const [
          DateTime.monday,
          DateTime.wednesday,
          DateTime.friday,
        ],
        trainingSessionKcal: 350,
      );
      final preview = await _previewAgainstDiary(
        tester,
        account,
        expectedBase: 2480,
        expectedAverage: 2480,
        tdee: _moves(List.generate(7, runDay), 80),
      );
      expect(preview.kcal, 2480);
    });

    testWidgets('N4: normal day of the same week: the preview shows the '
        'weekly average 2.480, not 2.330', (tester) async {
      final account = _account(
        now: _tuesday,
        goalKcal: 2400,
        trainingWeekdays: const [
          DateTime.monday,
          DateTime.wednesday,
          DateTime.friday,
        ],
        trainingSessionKcal: 350,
      );
      final preview = await _previewAgainstDiary(
        tester,
        account,
        expectedBase: 2480,
        expectedAverage: 2480,
        tdee: _moves(List.generate(7, runDay), 80),
      );
      expect(preview.kcal, 2480);
    });

    testWidgets('N4: mode „Mit Übertrag“, carryover −125: the preview shows '
        '2.480 kcal', (tester) async {
      // Monday to Wednesday eat 125 kcal more than the goal 2.480 in sum.
      final account = _account(
        now: _thursday,
        eaten: {_monday: 2480, _tuesday: 2480, runDay(2): 2605},
      );
      await pumpAccountDiary(
        tester,
        account,
        tdee: _moves(List.generate(7, runDay), 386),
      );
      await chooseModeInDiary(tester, WeekBalanceMode.carryover);
      final rows = await readDiaryBaseRows(tester);
      expect(diaryBase(rows), 2480, reason: 'fixture: the diary base ($rows)');
      expect(storedGoal(account)?.round(), isNot(2480), reason: 'fixture');
      await showSettingsPage(tester, account);
      await openSheet(tester);

      expect(readPreview(tester).kcal, 2480);
    });

    testWidgets('N4: a pause day: the preview shows 2.480 kcal', (
      tester,
    ) async {
      final account = _account(now: _monday, pauseDays: {_monday});
      final preview = await _previewAgainstDiary(
        tester,
        account,
        expectedBase: 2480,
        tdee: _moves([_monday], 386),
      );
      expect(preview.kcal, 2480);
    });

    testWidgets('N4: a new goal of 2.100 takes effect today and counts from '
        'a Zielstart in 3 days: the preview shows 2.100 kcal', (tester) async {
      final account = _account(
        now: _monday,
        goalChange: GoalChange(
          setOn: _monday,
          countsFrom: runDay(3),
          kcal: 2100,
        ),
      );
      final preview = await _previewAgainstDiary(
        tester,
        account,
        expectedBase: 2100,
        storedDiffers: false,
      );
      expect(preview.kcal, 2100);
    });

    testWidgets(
      'N4: no goal gives the diary a goal today, a goal with the base '
      'goal 2.100 takes effect later: the preview shows 2.100 kcal',
      (tester) async {
        final account = DiaryAcceptanceHarness(
          now: morningOf(_monday),
          goalKcal: 2100,
          goalStart: runDay(1),
        );
        await pumpAccountDiary(tester, account);
        await showSettingsPage(tester, account);
        await openSheet(tester);

        expect(readPreview(tester).kcal, 2100);
      },
    );

    testWidgets('N4: no goal at all: the preview shows what the diary counts '
        'such a day with, 2.500 kcal', (tester) async {
      final account = _account(now: _monday, hasGoal: false);
      await pumpAccountDiary(tester, account);
      await toggleDetails(tester);
      final total = textUnder(
        tester,
        find.byKey(DiaryBudgetCardKeys.kcalTotal),
      );
      final diaryGoal = RegExp(r'/\s*(\d[\d.,]*)\s*kcal').firstMatch(total);
      expect(
        diaryGoal,
        isNotNull,
        reason: 'fixture: the diary shows a goal without a goal: "$total"',
      );
      expect(
        wholeNumber(diaryGoal!.group(1)!),
        2500,
        reason: 'fixture: the diary counts such a day with 2.500 kcal',
      );
      await toggleDetails(tester);
      await showSettingsPage(tester, account);
      await openSheet(tester);

      expect(readPreview(tester).kcal, 2500);
    });
  });

  group('N5', () {
    testWidgets('N5: the daily Verbrauch finishes loading while the sheet is '
        'open: the preview follows to 2.480 kcal, grams as the diary rule '
        'gives them', (tester) async {
      final account = _account(now: _monday, eaten: {_monday: 1000});
      final gate = Completer<Map<String, double>>();
      await pumpAccountDiary(tester, account, tdee: () => gate.future);
      await showSettingsPage(tester, account);
      await openSheet(tester);
      expect(gate.isCompleted, isFalse, reason: 'fixture: still loading');

      gate.complete({localDayKey(_monday): 386});
      await settle(tester);

      expect(sheetIsOpen(), isTrue, reason: 'the sheet stays open');
      final preview = readPreview(tester);
      expect(preview.kcal, 2480);
      // The diary's own macro targets for 2.480 kcal, with the same settings
      // (untouched, saved nothing): the preview's grams are those.
      await account.pop(tester);
      await account.pop(tester);
      final diary = await diaryMacroTargets(tester);
      expect(preview.grams, [
        diary[Macro.fat],
        diary[Macro.carbs],
        diary[Macro.protein],
      ]);
    });
  });
}
