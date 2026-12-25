// How the tests of the new eat page (#1062) reach each page: a Vorrat item,
// a cooked meal, and the ways in from the search. Expected values never come
// from here; they come from the criteria.
import 'package:flutter_riverpod/flutter_riverpod.dart' show AsyncData;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/inventory_activity_event_repository.dart'
    show
        inventoryActivityActorProvider,
        inventoryActivityEventRepositoryProvider;

import '../../../helpers/prepared_meal_service_fakes.dart'
    show NoActivityEvents;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/provider/app_version_provider.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import '../../product_search_hub/acceptance/collect_scenario.dart';
import '../../product_search_hub/acceptance/generic_scenario.dart';
import '../../product_search_hub/acceptance/search_hub_scenario.dart';
import 'acceptance_harness.dart'
    show VorratAcceptance, acceptanceNow, pumpVorrat;
import 'eat_dock_handles.dart';
import 'eat_memory.dart';

export '../../product_search_hub/acceptance/collect_scenario.dart'
    show CollectApp, collect, essen, openCollecting, today;
export '../../product_search_hub/acceptance/generic_scenario.dart'
    show serverApfel, serverMilchFettarm, serverWith;
export '../../product_search_hub/acceptance/search_hub_scenario.dart'
    show hit, rowOf, typeSearch, vorratFood;
export 'acceptance_harness.dart' show VorratAcceptance, acceptanceNow;
export 'eat_memory.dart' show EatMemory, EatenBefore;

const _openItem = Key('inventory_acceptance_open_item');
const _openMeal = Key('inventory_acceptance_open_meal');

/// A food of the Vorrat. [left] and [initial] count in the unit of [unit]
/// (pieces: whole pieces). [serving] is the portion "Portion" in grams, or
/// for pieces the weight of one piece.
InventoryItem stockFood(
  String name, {
  String id = 'food',
  String? brand,
  int left = 500,
  int? initial,
  int quantity = 1,
  String? weight,
  InventoryAmountUnit unit = InventoryAmountUnit.gram,
  double? serving,
  double kcal = 67,
}) {
  final scale = unit == InventoryAmountUnit.piece ? 1000 : 1;
  return InventoryItem.create(
    id: id,
    name: name,
    brand: brand,
    entryDate: DateTime.utc(2026, 11),
    storeName: 'Aldi',
    quantity: quantity,
    initialQuantity: quantity,
    weight: weight,
    initialAmount: (initial ?? left) * scale,
    currentAmount: left * scale,
    amountScale: scale,
    amountUnit: unit,
    servingSize: serving == null ? null : '${serving.round()} g',
    servingQuantity: serving,
    servingQuantityUnit: serving == null ? null : 'g',
    nutrition: GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.verified,
      per100Kcal: kcal,
      per100Fat: 0.2,
      per100Carbs: 4,
      per100Sugar: 4,
      per100Protein: 12,
      per100Salt: 0.1,
    ),
  );
}

/// "Bio Magerquark Natur": 320 g left, portion 150 g, 67 kcal per 100 g.
InventoryItem magerquark({int left = 320}) => stockFood(
  'Bio Magerquark Natur',
  id: 'quark',
  left: left,
  initial: 500,
  weight: '500 g',
  serving: 150,
);

/// "Skyr Natur" with [left] g, in one pack of 500 g.
InventoryItem skyr({
  int left = 97,
  int? initial,
  int quantity = 1,
  double? serving = 150,
  double kcal = 62,
}) => stockFood(
  'Skyr Natur',
  id: 'skyr',
  left: left,
  initial: initial ?? 500,
  quantity: quantity,
  weight: '500 g',
  serving: serving,
  kcal: kcal,
);

/// "Milch" in a pack of 1000 ml with [left] ml.
InventoryItem milch({int left = 600}) => stockFood(
  'Milch',
  id: 'milch',
  left: left,
  initial: 1000,
  weight: '1000 ml',
  unit: InventoryAmountUnit.milliliter,
  kcal: 47,
);

/// "Eier": 10 Stück, [left] of them, [pieceWeight] grams each when known.
InventoryItem eier({int left = 10, double? pieceWeight}) => stockFood(
  'Eier',
  id: 'eier',
  left: left,
  initial: 10,
  unit: InventoryAmountUnit.piece,
  serving: pieceWeight,
  kcal: 140,
);

/// "Chili sin Carne": cooked and weighed as 3 portions of 380 g (1140 g),
/// 121 kcal per 100 g, [portions] of them left.
PreparedMeal chili({num portions = 3}) => PreparedMeal(
  id: 'chili',
  name: 'Chili sin Carne',
  totalPortions: 3,
  remainingPortions: portions,
  totalKcal: 1379.4,
  totalProtein: 90,
  totalCarbs: 120,
  totalFat: 40,
  createdAt: acceptanceNow,
  updatedAt: acceptanceNow,
  components: const [],
  finalNetWeight: 1140,
);

/// A food eaten before: "last time" for K105, K110. The pages remember it
/// per food (name and brand), not in the diary: [amount] is the TOTAL, and
/// [portion] the name of the portion it was counted in (null: a plain
/// amount).
EatenBefore ateBefore(
  String name, {
  required double amount,
  String? brand,
  ConsumedUnit unit = ConsumedUnit.grams,
  String? portion,
}) => EatenBefore(
  name: name,
  brand: brand,
  total: amount,
  unit: unit,
  portion: portion,
);

/// The memory of a page: [memory] when the test keeps one (to read it or to
/// open a second page on it), else a new one that holds [before].
EatMemory _memoryOf(EatMemory? memory, List<EatenBefore> before) {
  final result = memory ?? EatMemory();
  before.forEach(result.seed);
  return result;
}

/// Opens the eat page of the Vorrat item [item].
Future<VorratAcceptance> openItemPage(
  WidgetTester tester,
  InventoryItem item, {
  List<EatenBefore> before = const [],
  EatMemory? memory,
  DateTime? now,
}) async {
  final world = await pumpVorrat(
    tester,
    items: [item],
    openItemId: item.id,
    extraOverrides: [
      _memoryOf(memory, before).provide,
      appVersionProvider.overrideWithValue(const AsyncData('1.0.0+1')),
    ],
    now: now,
  );
  await tester.tap(find.byKey(_openItem));
  await dockSettle(tester);
  return world;
}

/// Opens the eat page of the cooked meal [meal] from the Vorrat.
///
/// [items] are the Vorrat items; a food taken out of the meal goes back to
/// its item, so a test that takes one out needs it there.
Future<VorratAcceptance> openMealPage(
  WidgetTester tester,
  PreparedMeal meal, {
  List<InventoryItem> items = const [],
  List<EatenBefore> before = const [],
  EatMemory? memory,
}) async {
  final world = await pumpVorrat(
    tester,
    items: items,
    openItemId: 'none',
    preparedMeals: [meal],
    openMealId: meal.id,
    extraOverrides: [
      _memoryOf(memory, before).provide,
      appVersionProvider.overrideWithValue(const AsyncData('1.0.0+1')),
      inventoryActivityActorProvider.overrideWithValue(null),
      // Taking a food out of the meal writes an activity event.
      inventoryActivityEventRepositoryProvider.overrideWithValue(
        NoActivityEvents(),
      ),
    ],
  );
  await tester.tap(find.byKey(_openMeal));
  await dockSettle(tester);
  return world;
}

/// The search server with Apfel (Klein 90 g, Mittel 125 g, Groß 165 g).
Future<CollectApp> openApfelPage(
  WidgetTester tester, {
  List<EatenBefore> before = const [],
  EatMemory? memory,
  String typed = 'Apfel',
  ProductSearchHubRouteArgs? args,
  Map<String, Object?> server = serverApfel,
  String row = 'Apfel',
}) async {
  final app = await openCollecting(
    tester,
    args ?? essen,
    moreOverrides: [_memoryOf(memory, before).provide],
    theme: AppTheme.light(),
    off: await serverWith(eaten: [server], perWord: true),
  );
  tester.testTextInput.register();
  await typeSearch(tester, typed);
  await tapSearchRow(tester, row);
  return app;
}

/// Opens the page of a food that the search finds, a brand food ([hits]) or
/// an own pack ([vorrat]), with [typed] in the search field.
Future<CollectApp> openSearchPage(
  WidgetTester tester,
  String name, {
  List<InventoryItem> vorrat = const [],
  List<OffProductSearchResult> hits = const [],
  List<EatenBefore> before = const [],
  EatMemory? memory,
  String? typed,
  bool collectingFirst = false,
}) async {
  final app = await openCollecting(
    tester,
    essen,
    vorrat: vorrat,
    hits: hits,
    moreOverrides: [_memoryOf(memory, before).provide],
    theme: AppTheme.light(),
  );
  tester.testTextInput.register();
  if (collectingFirst) {
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
  }
  await typeSearch(tester, typed ?? name);
  await tapSearchRow(tester, name);
  return app;
}

/// Taps the row of [name] outside its plus and lets the page open.
Future<void> tapSearchRow(WidgetTester tester, String name) async {
  expect(rowOf(name), findsWidgets, reason: 'the row $name stands there');
  await tester.tap(
    find.descendant(of: rowOf(name), matching: find.text(name)).first,
  );
  await dockSettle(tester);
}
