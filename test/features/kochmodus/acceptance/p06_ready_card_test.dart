import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../kochmodus_fixtures.dart';
import 'vorbereiten_harness.dart';

// P6 and P30: "Alles bereit" shows the kcal with the three macros and
// "Kochen"; a line answered "Kaufen" keeps today's page.

// Per 100 g: 100 kcal, 20 g fat, 10 g carbs, 5 g protein; distinct values, so
// the order of the macros can fail.
const _nutrition = GlobalFoodNutrition(
  qualityStatus: GlobalFoodNutritionQualityStatus.verified,
  per100Kcal: 100,
  per100Protein: 5,
  per100Carbs: 10,
  per100Fat: 20,
);

InventoryItem _stock(String id, String name) =>
    stockItem(id, 2000, nutrition: _nutrition).copyWith(name: name);

// 800 g of the food make 800 kcal, 160 g fat, 80 g carbs and 40 g protein:
// per portion of 4, 200 kcal, F 40 g, KH 20 g, E 10 g.
CookRun _ready({int portions = 4, String line = '800 g Hackfleisch'}) =>
    vorbereitenRun([pickedLine('a', line, 'hack', 800)], portions: portions);

Future<Vorbereiten> _open(WidgetTester tester, CookRun run) =>
    Vorbereiten.open(tester, run: run, stock: [_stock('hack', 'Hackfleisch')]);

void main() {
  testWidgets('P6: the card reads "Alles bereit", the kcal with F, KH and E, '
      '"pro Portion · 4 Portionen" and "Kochen", in this order', (
    tester,
  ) async {
    final v = await _open(tester, _ready());

    final texts = v.flat(v.card);
    expect(texts, contains('Alles bereit'));
    expect(texts, matches(RegExp('200 kcal.*F.*40 g.*KH.*20 g.*E.*10 g')));
    expect(texts, contains('pro Portion · 4 Portionen'));
    expect(texts, contains('Kochen'));
    expect(texts, isNot(contains('≈')));
    final order = [
      'Alles bereit',
      '200 kcal',
      'pro Portion · 4 Portionen',
      'Kochen',
    ].map(texts.indexOf).toList();
    expect(order, [...order]..sort());
  });

  testWidgets('P6: for one portion "pro Portion · 1 Portion"', (tester) async {
    final v = await _open(tester, _ready(portions: 1));

    expect(v.flat(v.card), contains('pro Portion · 1 Portion'));
  });

  testWidgets('P6: while a value is estimated, "≈ " stands before the kcal', (
    tester,
  ) async {
    // A spoon taken from a food kept in grams is only a guess.
    final v = await Vorbereiten.open(
      tester,
      run: vorbereitenRun([pickedLine('a', '2 EL Öl', 'oel', 30)]),
      stock: [_stock('oel', 'Öl')],
    );

    expect(v.flat(v.card), matches(RegExp(r'≈ \d+ kcal')));
  });

  testWidgets('P6: "Mit Anleitung" stays where it is, for a recipe with '
      'steps', (tester) async {
    final v = await _open(tester, _ready());

    expect(v.flat(v.card), contains('Mit Anleitung'));
  });

  testWidgets('P30: a line answered "Kaufen" gives no "Alles bereit" card, '
      'and stays on the shopping list', (tester) async {
    final v = await Vorbereiten.open(
      tester,
      run: vorbereitenRun([
        pickedLine('a', '800 g Hackfleisch', 'hack', 800),
        textLine('b', '1 Päckchen Hefe', settlement: const LineShopping()),
      ]),
      stock: [_stock('hack', 'Hackfleisch')],
    );

    expect(find.text('Alles bereit'), findsNothing);
    expect(v.flat(v.card), isNot(contains('kcal')));
    expect((await v.stored()).lineOf('b')!.settlement, isA<LineShopping>());
  });
}
