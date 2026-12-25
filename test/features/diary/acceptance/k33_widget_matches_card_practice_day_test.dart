// K33 (added 2026-12-25) of lib/features/diary/CRITERIA.md: on a practice day
// the home screen widget shows the same kcal target and kcal left as the
// budget card of today.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/presentation/diary_home_widget_summary_provider.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';

import 'acceptance_harness.dart';

/// Thursday: a goal set today counts from Saturday, so today is a practice
/// day (K49). In the second test the only goal starts on Saturday.
final DateTime _today = runDay(3);

double _number(String text) =>
    double.parse(text.replaceAll('.', '').replaceAll(',', '.'));

Future<void> _compare(
  WidgetTester tester,
  DiaryAcceptanceHarness account,
) async {
  await account.pumpDiary(tester);
  final sub = account.container.listen(
    diaryHomeWidgetSummaryProvider,
    (_, _) {},
  );
  addTearDown(sub.close);
  await settle(tester);
  await toggleDetails(tester);

  final summary = sub.read();
  expect(summary, isNotNull, reason: 'the widget summary has loaded');
  final total = textUnder(tester, find.byKey(DiaryBudgetCardKeys.kcalTotal));
  final match = RegExp(r'^([\d.,]+) / ([\d.,]+) kcal$').firstMatch(total);
  expect(match, isNotNull, reason: 'kcal total "$total"');
  final cardTarget = _number(match!.group(2)!);
  final cardLeft = _number(budgetKcalText(tester));

  expect(summary!.targetKcal, cardTarget, reason: 'kcal target');
  expect(
    summary.targetKcal - summary.eatenKcal,
    cardLeft,
    reason:
        'kcal left (card says "${budgetKcalText(tester)}" '
        '${budgetUnitText(tester)})',
  );
}

void main() {
  testWidgets('K33: practice day, an older goal is active: widget target and '
      'left equal the budget card', (tester) async {
    await _compare(
      tester,
      DiaryAcceptanceHarness(
        now: morningOf(_today),
        eaten: {_today: 500},
        goalChange: GoalChange(
          setOn: _today,
          countsFrom: runDay(5),
          kcal: 2000,
        ),
      ),
    );
  });

  testWidgets('K33: practice day, no goal is active yet today: widget target '
      'and left equal the budget card', (tester) async {
    await _compare(
      tester,
      DiaryAcceptanceHarness(
        now: morningOf(_today),
        goalStart: runDay(5),
        eaten: {_today: 500},
      ),
    );
  });
}
