// K150 of lib/features/diary/CRITERIA.md: new macro goals show on the open
// day at once. The diary day stays open; the macro settings are saved through
// the real controller, as the settings sheet does. Only repositories are fake.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/application/macro_goal_settings_controller.dart';
import 'package:yamt/features/calories/domain/macro_goal_settings.dart';
import 'package:yamt/features/diary/presentation/models/diary_budget_card_data.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';

import 'acceptance_harness.dart';

/// Monday, the first day of the run: 2.200 goal, 1.000 eaten, 1.200 left.
DiaryAcceptanceHarness _account() =>
    DiaryAcceptanceHarness(now: morningOf(runDay(0)), eaten: {runDay(0): 1000});

/// "eaten / target g" of [kind] in the opened details.
String _macroTotal(WidgetTester tester, DiaryBudgetMacroKind kind) =>
    textUnder(tester, find.byKey(DiaryBudgetCardKeys.macroTotal(kind)));

double _target(String total) {
  final match = RegExp(r'^([\d.,]+) / ([\d.,]+) g$').firstMatch(total);
  expect(match, isNotNull, reason: 'macro total "$total"');
  return double.parse(
    match!.group(2)!.replaceAll('.', '').replaceAll(',', '.'),
  );
}

String _eaten(String total) => total.split(' / ').first;

Map<DiaryBudgetMacroKind, String> _totals(WidgetTester tester) => {
  for (final kind in DiaryBudgetMacroKind.values)
    kind: _macroTotal(tester, kind),
};

void main() {
  testWidgets('K150: raising the protein multiplier while the day is open '
      'shows the new targets at once, as a fresh open shows them', (
    tester,
  ) async {
    final account = _account();
    await account.pumpDiary(tester);
    await toggleDetails(tester);
    expect(budgetKcalText(tester), '1.200');
    expect(budgetUnitText(tester), 'kcal übrig');
    final before = _totals(tester);
    final proteinBefore = _target(before[DiaryBudgetMacroKind.protein]!);

    // The settings sheet's save: the real controller, no reload of the day.
    await account.container
        .read(macroGoalSettingsControllerProvider.notifier)
        .updateSettings(const MacroGoalSettings(customProteinMultiplier: 3));
    await settle(tester);
    final open = _totals(tester);
    final openKcal = budgetKcalText(tester);
    final openUnit = budgetUnitText(tester);

    // The same account, opened again: what the card shows after a restart.
    await account.restart(tester);
    await toggleDetails(tester);
    final fresh = _totals(tester);

    expect(
      _target(fresh[DiaryBudgetMacroKind.protein]!),
      greaterThan(proteinBefore),
      reason: 'a freshly opened day shows the higher Eiweiß target',
    );
    expect(
      _target(open[DiaryBudgetMacroKind.protein]!),
      greaterThan(proteinBefore),
      reason: 'the open day shows the higher Eiweiß target',
    );
    expect(open, fresh, reason: 'open day equals freshly opened day');
    expect(openKcal, '1.200');
    expect(openUnit, 'kcal übrig');
    for (final kind in DiaryBudgetMacroKind.values) {
      expect(_eaten(open[kind]!), _eaten(before[kind]!), reason: '$kind');
    }
  });
}
