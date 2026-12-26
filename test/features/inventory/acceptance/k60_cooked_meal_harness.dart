import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import 'acceptance_harness.dart' show settle;
import 'meal_edit_harness.dart';

/// The kitchen of K60's table: the meal "Gulasch", cooked in the cooking
/// mode. "Zwiebeln" 200 g were real stock; "Hackfleisch" 400 g and
/// "Paprikapulver" 3 g were made only for the cooking (an estimate, "Mit KI
/// schätzen": `InventoryItem.neverStocked`).
///
/// The meal is built the way the finish of a cooking builds it: from the
/// items as they were before, with the made-up foods marked. Then the
/// finish deleted the made-up foods from the Vorrat again; only the real
/// "Zwiebeln" stay. So the Vorrat holds no Hackfleisch and no Paprikapulver
/// while the meal still lists both.
Future<MealEditApp> pumpGulasch(
  WidgetTester tester, {
  // How much of the real "Zwiebeln" pack is left after the cooking; 0 is a
  // pack that is empty by now.
  int zwiebelnLeft = 300,
  // Whether the empty real pack still stands in the Vorrat (the finish keeps
  // it); false when it was deleted meanwhile.
  bool zwiebelnRowStays = true,
  // The grams of the made-up "Paprikapulver".
  int paprikaGrams = 3,
}) async {
  final app = await pumpMealEdit(
    tester,
    items: [
      flour('zwiebeln', zwiebelnLeft + 200, name: 'Zwiebeln'),
      flour('hack', 400, name: 'Hackfleisch').copyWith(neverStocked: true),
      flour(
        'paprika',
        paprikaGrams,
        name: 'Paprikapulver',
      ).copyWith(neverStocked: true),
    ],
    rows: [
      (name: 'Zwiebeln', grams: 200, from: ['zwiebeln']),
      (name: 'Hackfleisch', grams: 400, from: ['hack']),
      (name: 'Paprikapulver', grams: paprikaGrams, from: ['paprika']),
    ],
  );
  await app.meals.save(app.meal.copyWith(name: 'Gulasch'));
  // The finish of the cooking deleted what was made only for it.
  await tester.runAsync(
    () => app.vorrat.replaceItems([
      for (final item in app.vorrat.items)
        if (item.id == 'zwiebeln' && zwiebelnRowStays) item,
    ]),
  );
  await settle(tester);
  expect(app.meal.name, 'Gulasch');
  expect(app.meal.components, hasLength(3));
  expect(
    app.meal.components
        .where((c) => c.name != 'Zwiebeln')
        .every((c) => c.sourceItemSnapshot.neverStocked),
    isTrue,
    reason: 'the meal itself stores which foods were made for the cooking',
  );
  return app;
}

/// The Vorrat items named [name].
List<InventoryItem> inVorrat(MealEditApp app, String name) => [
  for (final item in app.vorrat.items)
    if (item.name == name) item,
];

/// Expects that the Vorrat holds no food made only for the cooking.
void expectNoMadeUpFoods(MealEditApp app) {
  expect(inVorrat(app, 'Hackfleisch'), isEmpty, reason: 'no Hackfleisch');
  expect(inVorrat(app, 'Paprikapulver'), isEmpty, reason: 'no Paprikapulver');
}
