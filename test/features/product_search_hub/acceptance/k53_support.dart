// Shared by the tests of K53 (#940, round 3): the foods of the table, the
// list with its top row, and the sheet "Für welche Tage?".
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_when_menu.dart';
import 'package:yamt/features/product_search_hub/data/'
    'food_estimate_repository.dart';

import '../support/fake_product_search_sources.dart';
import 'acceptance_harness.dart';
import 'collect_scenario.dart';
import 'generic_scenario.dart';
import 'round3_harness.dart';
import 'search_hub_scenario.dart';

/// The arrow beside "Planen" (the keys of the eat page, inventory K29).
const planArrowKey = Key('eat_page_plan_days_button');

/// The confirm button of the sheet "Für welche Tage?".
const planConfirmKey = Key('eat_plan_days_confirm');

/// The cell of December [day] 2026 in the grid of the sheet.
Key dayCellKey(int day) => Key('eat_plan_days_2026-12-$day');

const String _joghurtCode = '4001234567890';

/// The Vorrat of the table: an own pack "Skyr" (500 g, serving 150 g) and a
/// pack "Joghurt", Ehrmann, whose barcode a brand hit shares.
List<InventoryItem> k53Vorrat() => [
  vorratFood('Skyr', initial: 500, serving: 150, weight: '500 g'),
  vorratFood(
    'Joghurt',
    brand: 'Ehrmann',
    initial: 500,
    serving: 150,
    barcode: _joghurtCode,
  ),
];

/// The search sources of the table: generic Apfel, and a brand hit "Joghurt",
/// Ehrmann, with the barcode of the pack in the Vorrat.
Future<FakeOffProductSearchRepository> k53Sources() => serverWith(
  eaten: [serverApfel],
  raw: [serverApfel],
  perWord: true,
  hits: [
    hit(
      'Joghurt',
      brand: 'Ehrmann',
      code: _joghurtCode,
      serving: 150,
      nutrition: fullLabel(63),
    ),
  ],
);

/// The AI of the table.
final Override k53Estimates = foodEstimateRepositoryProvider.overrideWithValue(
  const FixedEstimates('Gemischter Salat'),
);

/// Opens the list's search for the table, in Essen, today, "Snack".
Future<Round3App> openK53(
  WidgetTester tester, {
  List<InventoryItem>? vorrat,
  FlakyPlans? planned,
  FlakyDiary? diary,
  bool offline = false,
}) async => await openRound3(
  tester,
  essenSnack,
  vorrat: vorrat ?? k53Vorrat(),
  off: await k53Sources(),
  planned: planned,
  diary: diary,
  offline: offline,
  moreOverrides: [k53Estimates],
);

/// The kinds of collected food of K53, each as `(name in the plan, grams)`.
enum Kind {
  generic('Apfel', 90),
  ownPack('Skyr', 150),
  brandInVorrat('Joghurt', 150),
  estimate('Gemischter Salat', 250),
  ownProduct('Test', 75);

  new(this.planName, this.grams);

  /// The name the plan carries.
  final String planName;

  /// The amount the list is set to, in grams.
  final double grams;
}

/// Collects a food of [kind] from the search and leaves it on the search.
/// An estimate and an own product need a collection to join (K52): the caller
/// collects something first.
Future<void> collectKind(WidgetTester tester, Kind kind) async {
  switch (kind) {
    case Kind.generic:
      await typeAndCollect(tester, 'Apfel', 'Apfel');
    case Kind.ownPack:
      await typeAndCollect(tester, 'Skyr', 'Skyr');
    case Kind.brandInVorrat:
      await typeSearch(tester, 'Quark');
      expect(plusLike('Joghurt'), findsOneWidget, reason: 'the brand hit');
      await tester.tap(plusLike('Joghurt'));
      await settle(tester);
    case Kind.estimate:
      await askTheAi(tester, description: 'Gemischter Salat');
      await confirmMainButton(tester);
    case Kind.ownProduct:
      await enterOwnFood(tester, 'Test');
      await confirmMainButton(tester);
  }
}

/// Sets the amount of [food] in the list to [grams].
Future<void> setListAmount(WidgetTester tester, String food, num grams) async {
  await tester.tap(find.bySemanticsLabel('Menge $food ändern'));
  await settle(tester);
  await typeInSheet(tester, '$grams');
  await tester.tap(find.text('Übernehmen'));
  await settle(tester);
}

/// Collects [kinds] in this order, opens the list, and sets the amounts of
/// the table. A first food that only primes the collection for an estimate
/// or an own product is taken out again.
Future<void> collectKinds(WidgetTester tester, List<Kind> kinds) async {
  final needsPrime =
      kinds.first == Kind.estimate || kinds.first == Kind.ownProduct;
  if (needsPrime) await collectKind(tester, Kind.generic);
  for (final kind in kinds) {
    await collectKind(tester, kind);
  }
  await openList(tester, kinds.length + (needsPrime ? 1 : 0));
  if (needsPrime) {
    await tester.tap(find.bySemanticsLabel('Apfel entfernen'));
    await settle(tester);
  }
  for (final kind in kinds) {
    if (kind == Kind.estimate || kind == Kind.ownProduct) {
      await setListAmount(tester, kind.planName, kind.grams);
    }
  }
}

/// Picks the meal [meal] in the list's day and meal menu.
Future<void> pickMealInList(WidgetTester tester, MealType meal) async {
  await tester.tap(find.byKey(EatWhenMenu.buttonKey).last);
  await settle(tester);
  await tester.tap(find.byKey(EatWhenMenu.mealKey(meal)));
  await settle(tester);
}

/// Picks December [day] 2026 in the list's day and meal menu.
Future<void> pickDayInList(WidgetTester tester, int day) async {
  await tester.tap(find.byKey(EatWhenMenu.buttonKey).last);
  await settle(tester);
  await tester.tap(find.byKey(EatWhenMenu.pickDayKey));
  await settle(tester);
  await tester.tap(find.text('$day'));
  await tester.pump();
  await tester.tap(find.text('OK'));
  await settle(tester);
}

/// Taps "Planen" in the top row of the list.
Future<void> tapPlanen(WidgetTester tester) async {
  expect(find.text('Planen'), findsOneWidget, reason: 'the part "Planen"');
  await tester.tap(find.text('Planen'));
  await settle(tester);
}

/// Opens the sheet "Für welche Tage?" with the arrow beside "Planen".
Future<void> openDaysSheet(WidgetTester tester) async {
  expect(find.byKey(planArrowKey), findsOneWidget, reason: 'the arrow');
  await tester.tap(find.byKey(planArrowKey));
  await settle(tester);
  expect(find.text('Für welche Tage?'), findsOneWidget, reason: 'the sheet');
}

/// Picks the December days [days] 2026 in the sheet and confirms.
Future<void> pickDaysAndConfirm(WidgetTester tester, List<int> days) async {
  for (final day in days) {
    final cell = find.byKey(dayCellKey(day));
    expect(cell, findsOneWidget, reason: 'the grid offers December $day');
    await tester.ensureVisible(cell);
    await tester.tap(cell);
    await tester.pump();
  }
  await tester.tap(find.byKey(planConfirmKey));
  await settle(tester);
}

/// What the Vorrat holds, per item id.
Map<String, int> stockBefore(Round3App app) => {
  for (final item in app.vorrat.items) item.id: item.currentAmount,
};
