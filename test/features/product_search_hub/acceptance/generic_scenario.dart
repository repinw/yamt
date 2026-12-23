// Support of the acceptance tests of the generic foods on the new search
// (#940, K14, K17, K20, K21, K23 to K40). The foods are the real ones of the
// search server, as `generic_food_server_examples.dart` holds them, plus the
// few that the criteria name and that file lacks.

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';

import '../../inventory/support/generic_food_server_examples.dart';
import '../support/fake_product_search_sources.dart';
import 'search_hub_scenario.dart';

export '../../inventory/support/generic_food_server_examples.dart';

/// One plain food as the server sends it. [portions] are
/// `(id, name, amount, counted)`.
Map<String, Object?> serverFood({
  required String id,
  required String name,
  required String? note,
  required String icon,
  required double kcal,
  required double fat,
  required double carbs,
  required double protein,
  String basis = 'g',
  List<(String, String, double, bool)> portions = const [],
}) => {
  'id': id,
  'name': name,
  'note': note,
  'icon': icon,
  'basis': basis,
  'nutrition': {
    'energy_kcal': kcal,
    'fat': fat,
    'saturated_fat': 0.0,
    'carbohydrates': carbs,
    'sugars': 0.0,
    'proteins': protein,
    'salt': 0.0,
  },
  'portions': [
    for (final (id, name, amount, counted) in portions)
      {'id': id, 'name': name, 'amount': amount, 'counted': counted},
  ],
};

/// Birne: 58 kcal, two counted pieces and no medium one.
final Map<String, Object?> serverBirne = serverFood(
  id: 'birne',
  name: 'Birne',
  note: 'roh',
  icon: 'birne',
  kcal: 58,
  fat: 0.3,
  carbs: 12.4,
  protein: 0.5,
  portions: const [
    ('small', '1 Stück, klein', 145.0, true),
    ('large', '1 Stück, groß', 205.0, true),
  ],
);

/// Brot, "Mischbrot": 207 kcal, a slice of 40 g that is not counted.
final Map<String, Object?> serverBrot = serverFood(
  id: 'brot',
  name: 'Brot',
  note: 'Mischbrot',
  icon: 'brot',
  kcal: 207,
  fat: 1.2,
  carbs: 41,
  protein: 6.5,
  portions: const [('slice', '1 Scheibe', 40.0, false)],
);

/// Milch, "fettarm, 1,5 % Fett": 44 kcal per 100 ml, a glass of 150 ml.
final Map<String, Object?> serverMilchFettarm = serverFood(
  id: 'milch_fettarm',
  name: 'Milch',
  note: 'fettarm, 1,5 % Fett',
  icon: 'milch',
  basis: 'ml',
  kcal: 44,
  fat: 1.5,
  carbs: 4.8,
  protein: 3.4,
  portions: const [('glass_small', '1 Glas, klein', 150.0, false)],
);

/// Knoblauch: 97 kcal per 100 g.
final Map<String, Object?> serverKnoblauch = serverFood(
  id: 'knoblauch',
  name: 'Knoblauch',
  note: null,
  icon: 'knoblauch',
  kcal: 97,
  fat: 0.1,
  carbs: 16.3,
  protein: 6.1,
  portions: const [('clove', '1 Zehe', 5.0, false)],
);

/// Invented for the test of K23 "portions under 5 g are ignored": a spice
/// whose portions are 1 g, 3 g and 8 g. The server has no such food.
final Map<String, Object?> serverZimt = serverFood(
  id: 'zimt',
  name: 'Zimt',
  note: null,
  icon: 'zimt',
  kcal: 261,
  fat: 3.2,
  carbs: 55.5,
  protein: 3.9,
  portions: const [
    ('pinch', '1 Prise', 1.0, false),
    ('tsp', '1 TL', 3.0, false),
    ('tbsp', '1 EL', 8.0, false),
  ],
);

/// Invented fillers for "never more than three": plain foods of the word
/// "Brot" beyond the real ones, with the name [name].
Map<String, Object?> serverFiller(String name) => serverFood(
  id: name.toLowerCase(),
  name: name,
  note: null,
  icon: 'brot',
  kcal: 250,
  fat: 1,
  carbs: 50,
  protein: 8,
  portions: const [('slice', '1 Scheibe', 40.0, false)],
);

/// The plain foods that [servers] give, read by the real repository.
Future<List<GenericFood>> foodsOf(List<Map<String, Object?>> servers) async => [
  for (final server in servers) await genericFoodFromServer(server),
];

/// The search source that answers [eaten] for the order "as eaten" and
/// [raw] for the order "as bought" (K14); without [raw] the same list.
Future<FakeOffProductSearchRepository> serverWith({
  List<Map<String, Object?>> eaten = const [],
  List<Map<String, Object?>>? raw,
  List<OffProductSearchResult> hits = const [],
  bool fails = false,
  bool perWord = false,
}) async => FakeOffProductSearchRepository(
  results: hits,
  fails: fails,
  genericPerWord: perWord,
  genericFoods: {
    GenericFoodOrder.eaten: await foodsOf(eaten),
    GenericFoodOrder.raw: await foodsOf(raw ?? eaten),
  },
);

/// The icon of the generic food [icon] inside [row].
Finder drawnIconIn(Finder row, String icon) => find.descendant(
  of: row,
  matching: find.byKey(AppItemPicture.iconKey(icon)),
);

/// What the row of [name] says, once its row and its drawn icon are
/// proven to stand there.
String genericRowText(WidgetTester tester, String name, String icon) {
  expect(rowOf(name), findsOneWidget, reason: 'the row "$name" stands there');
  expect(
    drawnIconIn(rowOf(name), icon),
    findsOneWidget,
    reason: 'the row "$name" shows the drawn icon "$icon"',
  );
  return rowText(tester, rowOf(name));
}

/// The package sizes and stock texts that a row text holds, after the
/// "je 100 g" or "je 100 ml" basis is taken away.
List<String> sizesIn(String rowText) =>
    RegExp(r'\d[\d.,]*\s?(g|kg|ml|l|Stück)\b')
        .allMatches(rowText.replaceAll(RegExp('je 100 (g|ml)'), ''))
        .map((m) {
          return m.group(0)!;
        })
        .toList();

/// A generic food that was eaten before, as the Vorrat keeps it for
/// "Zuletzt": nothing left, picked by hand. [grams] is the amount eaten.
Future<InventoryItem> eatenBefore(
  Map<String, Object?> server, {
  required String name,
  required double grams,
}) async {
  final result = genericFoodResult(
    baseItem: InventoryItem.create(
      id: 'before-$name',
      name: '',
      entryDate: DateTime.utc(2026, 12, 20),
      storeName: 'Manual',
      quantity: 1,
    ),
    food: await genericFoodFromServer(server),
    name: name,
    amount: GenericFoodMeasure(grams),
    action: InventoryReceiptManualProductAction.eatNow,
  );
  return result.item.copyWith(
    origin: InventoryItemOrigin.manualAdd,
    currentAmount: 0,
    neverStocked: true,
  );
}
