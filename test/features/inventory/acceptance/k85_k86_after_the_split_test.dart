import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_portion_formatter.dart';
import 'package:yamt/l10n/app_localizations.dart';

import 'split_harness.dart';

// Source: K85 and K86 in lib/features/inventory/CRITERIA.md, section "Anders
// teilen" (#321, Paket 2). Phone only (K86): a plan of another member of the
// household; only its owner can read or change it.

void main() {
  testWidgets('K85: a portion of 631 g eaten after the split: the entry says '
      '1 portion of 3, 651 kcal; the meal has 2 portions, 1261 g and no '
      '"Anders teilen"', (tester) async {
    final world = await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);
    await splitInto(tester, 3);

    await eatOnPage(tester);
    await openMealPage(tester);

    final entry = world.diary.entries.single;
    expect(entry.bundleConsumedPortions, 1);
    expect(entry.bundleTotalPortions, 3);
    expect(entry.totalKcal.round(), 651);
    expect(entry.totalFat.round(), 21);
    expect(entry.totalCarbs.round(), 69);
    expect(entry.totalProtein.round(), 45);
    expect(world.meal().remainingPortions, 2);
    expect(world.meal().remainingNetWeight, 1261);
    await expectSplitRow(tester, shown: false, reason: 'a portion is gone');
  });

  testWidgets('K85: deleting that entry gives the meal back: 3 portions, '
      '1892 g, and "Anders teilen" is there again', (tester) async {
    final world = await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);
    await splitInto(tester, 3);
    await eatOnPage(tester);
    await openMealPage(tester);
    await expectSplitRow(tester, shown: false, reason: 'no row after eating');

    await deleteEntry(tester, world, world.diary.entries.single);

    expect(world.diary.entries, isEmpty, reason: 'the entry is gone');
    final meal = world.meal();
    expect(meal.totalPortions, 3);
    expect(meal.remainingPortions, 3);
    expect(meal.remainingNetWeight, 1892);
    expect(meal.totalKcal, 1952);
    await expectSplitRow(tester, shown: true, reason: 'all 3 are there again');
  });

  testWidgets('K86: a plan of 1 portion (488 kcal) made before the split '
      'keeps 1 portion, 488 kcal, 16 g fat, 52 g carbs, 34 g protein', (
    tester,
  ) async {
    final world = await pumpSplit(tester, meals: [pfanne()]);
    final plan = await planForTomorrow(tester, world);
    expect(plan.totalKcal.round(), 488, reason: 'planned as 1 of 4');
    await openMealPage(tester);

    await splitInto(tester, 3);

    expect(world.meal().totalPortions, 3, reason: 'the split worked');
    final kept = world.plans.plans.single;
    expect(kept.bundleConsumedPortions, 1);
    expect(kept.totalKcal.round(), 488);
    expect(kept.totalFat.round(), 16);
    expect(kept.totalCarbs.round(), 52);
    expect(kept.totalProtein.round(), 34);
  });

  testWidgets('K86: its owner accepts the plan after the split: the entry '
      'has 488 kcal; the meal loses 473 g and keeps 1419 g', (tester) async {
    final world = await pumpSplit(tester, meals: [pfanne()]);
    final plan = await planForTomorrow(tester, world);
    await openMealPage(tester);
    await splitInto(tester, 3);
    expect(world.meal().totalPortions, 3, reason: 'the split worked');

    final entry = await acceptPlan(tester, world, plan);

    expect(entry.totalKcal.round(), 488);
    expect(entry.totalFat.round(), 16);
    expect(entry.totalCarbs.round(), 52);
    expect(entry.totalProtein.round(), 34);
    expect(world.meal().remainingNetWeight, 1419);
    expect(
      world.meal().remainingNetWeight,
      isNot(1261),
      reason: 'not a whole new portion of 631 g',
    );
  });

  testWidgets('K86: I plan anew after the split: 1 portion is 631 g and '
      '651 kcal', (tester) async {
    final world = await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);
    await splitInto(tester, 3);
    expect(world.meal().totalPortions, 3, reason: 'the split worked');

    final plan = await planForTomorrow(tester, world);

    expect(plan.totalKcal.round(), 651);
    expect(plan.bundleConsumedPortions, 1);
    expect(plan.bundleTotalPortions, 3);
  });

  testWidgets('K86: the diary shows a plan made after the split as "1 von 3 '
      'Portionen"', (tester) async {
    final world = await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);
    await splitInto(tester, 3);
    final fresh = await planForTomorrow(tester, world);
    final l10n = await AppLocalizations.delegate.load(const Locale('de'));

    expect(
      diaryPlanPortionText(l10n, fresh, world.meal()),
      '1 von 3 Portionen',
    );
  });

  // The diary writes a share of a portion in its own way: "¾".
  testWidgets('K86: the diary shows the old plan as "¾ von 3 Portionen" with '
      '488 kcal', (tester) async {
    final world = await pumpSplit(tester, meals: [pfanne()]);
    final old = await planForTomorrow(tester, world);
    await openMealPage(tester);
    await splitInto(tester, 3);
    expect(world.meal().totalPortions, 3, reason: 'the split worked');
    final l10n = await AppLocalizations.delegate.load(const Locale('de'));

    final kept = world.plans.plans.single;
    expect(kept.id, old.id);
    expect(kept.totalKcal.round(), 488);
    expect(diaryPlanPortionText(l10n, kept, world.meal()), '¾ von 3 Portionen');
  });
}
