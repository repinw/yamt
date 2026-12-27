// RP12, a second tap before the question shows: the tick of a day plan whose
// cooking has several meals asks once, books once, and takes the portions
// once; the same holds for a tap while "Alle wie geplant gegessen" asks for
// that plan (the second one is skipped and is not counted as failed). Leaving
// the question frees the plan, so it can be ticked again.
//
// Written against the wanted behaviour on 2026-12-24 while the builder was
// fixing `acceptDiaryPlanFlow`; see the report for what was red.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/presentation/diary_plan_accept_flow.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';

import '../../cookbook_new/acceptance/list_harness.dart';
import '../../cookbook_new/acceptance/recipe_plan_harness.dart';

const _nudeln = Pot('nudeln', 4, 1800, fat: 80, carbs: 200, protein: 60);
const _sosse = Pot('sosse', 4, 1000, fat: 40, carbs: 100, protein: 20);

/// The diary of Thursday with the plan `id` of Shakshuka (cooked in two
/// pots) and, when [withLinsen], a second plan that needs no question.
Future<({PlanWorld world, String id, String? linsen})> _open(
  WidgetTester tester, {
  bool withLinsen = false,
}) async {
  final world = await PlanWorld.open(
    tester,
    recipes: [shakshuka(), listRecipe('linsen', 'Linsen', kcal: 200)],
  );
  await world.start(tester);
  final id = (await world.planOnPage(tester, [24])).single;
  final linsen = withLinsen
      ? (await world.planOnPage(tester, [24], recipeId: 'linsen')).single
      : null;
  if (withLinsen) {
    await world.cook(
      tester,
      recipeId: 'linsen',
      name: 'Linsen',
      pots: [const Pot('l1', 2, 800)],
      runPortions: 2,
    );
  }
  await world.cook(tester, pots: [_nudeln, _sosse]);
  await world.openDiaryOn(tester, 24);
  return (world: world, id: id, linsen: linsen);
}

Future<String> _mealOf(PlanWorld world, String pot) async =>
    (await world.mealIds()).singleWhere((id) => id.endsWith('-$pot'));

/// The page and its ref, as the tick button of the plan [id] has them.
Future<(BuildContext, WidgetRef)> _host(
  WidgetTester tester,
  PlanWorld world,
  String id,
) async {
  // Opens the meal time, so that the row is built.
  await world.rowTexts(tester, id);
  final context = tester.element(
    find.byKey(DiaryMealsSectionKeys.plannedEntryTile(id)),
  );
  WidgetRef? ref;
  context.visitAncestorElements((ancestor) {
    if (ancestor is WidgetRef) {
      ref = ancestor as WidgetRef;
      return false;
    }
    return true;
  });
  return (context, ref!);
}

/// The plan [id] as the data layer holds it.
Future<CalorieEntry> _entry(PlanWorld world, String id) async {
  final plans = await world.real(
    () => world.app.container
        .read(plannedEntryRepositoryProvider)
        .loadPlannedEntries(dec(1), dec(31)),
  );
  return plans.singleWhere((plan) => plan.id == id);
}

/// Ticks the plan [id] twice in one event, as a second tap does that comes
/// before the first one has changed anything on the page (the flow, not the
/// button, must hold).
Future<void> _tickTwice(WidgetTester tester, PlanWorld world, String id) async {
  final (context, ref) = await _host(tester, world, id);
  final plan = await _entry(world, id);
  unawaited(acceptDiaryPlanFlow(context, ref, plan: plan));
  unawaited(acceptDiaryPlanFlow(context, ref, plan: plan));
  await world.app.settle(tester);
}

/// "Alle wie geplant gegessen" of [all] and the tick of [id] in one event, in
/// the order [tickFirst] says.
Future<void> _tickAndAll(
  WidgetTester tester,
  PlanWorld world,
  String id,
  List<String> all, {
  required bool tickFirst,
}) async {
  final (context, ref) = await _host(tester, world, id);
  final plan = await _entry(world, id);
  final plans = [for (final one in all) await _entry(world, one)];
  void tick() => unawaited(acceptDiaryPlanFlow(context, ref, plan: plan));
  void everything() =>
      unawaited(acceptAllDiaryPlansFlow(context, ref, plans: plans));
  if (tickFirst) {
    tick();
    everything();
  } else {
    everything();
    tick();
  }
  await world.app.settle(tester);
}

/// Takes one portion of each pot and presses "Eintragen".
Future<void> _takeOneOfEach(WidgetTester tester, PlanWorld world) async {
  for (final pot in ['nudeln', 'sosse']) {
    await tester.enterText(
      find.byKey(PlanKeys.takeAmount(await _mealOf(world, pot))),
      '1',
    );
  }
  await world.app.settle(tester);
  await world.app.tapText(tester, 'Eintragen');
}

void main() {
  testWidgets('RP12: two quick taps on the tick ask once, book once and take '
      'each portion once', (tester) async {
    final (:world, :id, linsen: _) = await _open(tester);

    await _tickTwice(tester, world, id);

    expect(find.byKey(PlanKeys.takeSheet), findsOneWidget, reason: 'one sheet');
    await _takeOneOfEach(tester, world);

    expect(
      find.byKey(PlanKeys.takeSheet),
      findsNothing,
      reason: 'no 2nd sheet',
    );
    expect((await world.eaten(24)).map((e) => e.totalKcal), [700]);
    for (final pot in ['nudeln', 'sosse']) {
      expect(
        (await world.meal(await _mealOf(world, pot)))!.remainingPortions,
        3,
        reason: 'one portion of $pot, taken once',
      );
    }
  });

  testWidgets('RP12: the tick tapped twice, then "Rückgängig": one entry goes '
      'and every portion is back', (tester) async {
    final (:world, :id, linsen: _) = await _open(tester);
    await _tickTwice(tester, world, id);
    await _takeOneOfEach(tester, world);

    await world.app.tapText(tester, 'Rückgängig');

    expect(await world.eaten(24), isEmpty);
    expect((await world.plan(id)).linkedMealId, isNotNull);
    for (final pot in ['nudeln', 'sosse']) {
      expect(
        (await world.meal(await _mealOf(world, pot)))!.remainingPortions,
        4,
      );
    }
  });

  testWidgets('RP12: leaving the question frees the plan: it can be ticked '
      'again and then books once', (tester) async {
    final (:world, :id, linsen: _) = await _open(tester);
    await _tickTwice(tester, world, id);
    expect(find.byKey(PlanKeys.takeSheet), findsOneWidget);

    await tester.tap(find.byKey(AppSheet.closeKey).last);
    await world.app.settle(tester);
    expect(find.byKey(PlanKeys.takeSheet), findsNothing, reason: 'left');
    expect(await world.eaten(24), isEmpty);

    await world.tickOff(tester, id);
    expect(find.byKey(PlanKeys.takeSheet), findsOneWidget, reason: 'again');
    await _takeOneOfEach(tester, world);
    expect((await world.eaten(24)).map((e) => e.totalKcal), [700]);
  });

  for (final tickFirst in [false, true]) {
    testWidgets('RP12: the tick and "Alle wie geplant gegessen" at once '
        '(${tickFirst ? 'tick' : '"alle"'} first): one question for the '
        'plan, nothing counted as failed', (tester) async {
      final (:world, :id, :linsen) = await _open(tester, withLinsen: true);

      await _tickAndAll(tester, world, id, [id, linsen!], tickFirst: tickFirst);

      expect(
        find.byKey(PlanKeys.takeSheet),
        findsOneWidget,
        reason: 'one sheet',
      );
      await _takeOneOfEach(tester, world);

      expect(find.byKey(PlanKeys.takeSheet), findsNothing);
      final eaten = await world.eaten(24);
      expect(eaten.map((e) => e.name).toList()..sort(), [
        'Linsen',
        'Shakshuka',
      ]);
      expect(eaten.singleWhere((e) => e.name == 'Shakshuka').totalKcal, 700);
      expect(find.text('Plan konnte nicht eingetragen werden'), findsNothing);
      expect(find.textContaining('Plänen gegessen'), findsNothing);
    });
  }
}
