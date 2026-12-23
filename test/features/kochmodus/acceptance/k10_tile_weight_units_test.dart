// K10, part "Amount and name on the tile" (user decision 2026-12-22, wording
// rules 2026-12-23): a weight that the title already says (g and ml count 1:1
// here) is not shown a second time, also when the Vorrat keeps the food in
// the other unit; a line without an amount of its own takes the weighed
// amount before its name without repeating itself; a rough weight and a
// piece amount keep their weight line.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';
import 'recipe_step_acceptance_harness.dart';
import 'step_text_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  /// Opens the guide on a step that uses the one line [line] (food [name]),
  /// which takes [take] of [food] from the Vorrat; [weighed] is what the cook
  /// weighed; [estimates] are the recipe's rough weights.
  Future<void> open(
    WidgetTester tester,
    String line,
    String name, {
    required InventoryItem food,
    required int take,
    int? weighed,
    Map<String, int> estimates = const {},
  }) async {
    final recipe = assignedRecipe(
      ingredients: [line],
      steps: ['$name zugeben.'],
      symbols: [noodleSymbols.first],
      stepLines: [
        [(0, name)],
      ],
      lineWeights: estimates,
    );
    addRecipe(harness, recipe);
    await harness.stock(tester, [food]);
    final base = guideRun(recipe, 0);
    final run = base.copyWith(
      lines: [
        for (final each in base.lines)
          each.copyWith(
            settlement: assigned({food.id: take}),
            weighed: () => weighed,
          ),
      ],
    );
    await harness.store(tester, run);
    await harness.pumpRun(
      tester,
      run.id,
      locale: const Locale('de'),
      theme: AppTheme.light(),
    );
  }

  InventoryItem inMl(String id, String name, int amount) => stockItem(
    id,
    amount,
    unit: InventoryAmountUnit.milliliter,
  ).copyWith(name: name);

  InventoryItem inGrams(String id, String name, int amount) =>
      stockItem(id, amount).copyWith(name: name);

  Finder tile() => find.byKey(tileKey('line-0'));

  void expectTile(WidgetTester tester, List<String> texts) {
    expect(
      textsIn(tester, tile()),
      texts,
      reason: 'the tile shows ${textsIn(tester, tile())}',
    );
  }

  testWidgets('K10: "2 EL Olivenöl" from a bottle kept in ml, weighed 30, '
      'reads "30 g Olivenöl" with no "30 ml" under it', (tester) async {
    await open(
      tester,
      '2 EL Olivenöl',
      'Olivenöl',
      food: inMl('oil', 'Olivenöl', 500),
      take: 30,
      weighed: 30,
    );

    expect(
      find.descendant(of: tile(), matching: textExactly('30 g Olivenöl')),
      findsOneWidget,
      reason: 'the tile shows ${textsIn(tester, tile())}',
    );
    expect(
      textsIn(tester, tile()).where((text) => text.contains('30')),
      hasLength(1),
      reason: '"30" stands once, in the title: ${textsIn(tester, tile())}',
    );
    await closePage(tester);
  });

  testWidgets('K10: "200 ml Milch" from a carton kept in ml, weighed 180, '
      'reads "180 g Milch" with no "180 ml" under it', (tester) async {
    await open(
      tester,
      '200 ml Milch',
      'Milch',
      food: inMl('milk', 'Milch', 1000),
      take: 180,
      weighed: 180,
    );

    expect(
      find.descendant(of: tile(), matching: textExactly('180 g Milch')),
      findsOneWidget,
      reason: 'the tile shows ${textsIn(tester, tile())}',
    );
    expect(
      textsIn(tester, tile()).where((text) => text.contains('180')),
      hasLength(1),
      reason: '"180" stands once, in the title: ${textsIn(tester, tile())}',
    );
    await closePage(tester);
  });

  testWidgets('K10: "etwas Öl" on an oil kept in grams, weighed 10, reads '
      '"10 g Öl", nothing repeated', (tester) async {
    await open(
      tester,
      'etwas Öl',
      'Öl',
      food: inGrams('oil', 'Öl', 500),
      take: 10,
      weighed: 10,
    );

    expect(
      find.descendant(of: tile(), matching: textExactly('10 g Öl')),
      findsOneWidget,
      reason: 'the tile shows ${textsIn(tester, tile())}',
    );
    expect(
      textsIn(tester, tile()).where((text) => text.contains('etwas')),
      isEmpty,
      reason: 'the line "etwas" is not repeated: ${textsIn(tester, tile())}',
    );
    expect(
      textsIn(tester, tile()).where((text) => text.contains('10')),
      hasLength(1),
      reason: '"10" stands once, in the title: ${textsIn(tester, tile())}',
    );
    await closePage(tester);
  });

  testWidgets('K10: "200 g Sahne" on cream kept in ml shows no "200 ml" '
      'under it', (tester) async {
    await open(
      tester,
      '200 g Sahne',
      'Sahne',
      food: inMl('cream', 'Sahne', 1000),
      take: 200,
    );

    expect(
      find.descendant(of: tile(), matching: textExactly('200 g Sahne')),
      findsOneWidget,
      reason: 'the tile shows ${textsIn(tester, tile())}',
    );
    expect(
      textsIn(tester, tile()).where((text) => text.contains('200')),
      hasLength(1),
      reason: '"200" stands once, in the title: ${textsIn(tester, tile())}',
    );
    await closePage(tester);
  });

  // Guards: what stays as it is.
  testWidgets('K10: a line with only the rough weight of the recipe shows '
      'the name as title and "≈ 20 g" under it', (tester) async {
    await open(
      tester,
      'Butter zum Braten',
      'Butter',
      food: inGrams('butter', 'Butter', 250),
      take: 20,
      estimates: const {'Butter zum Braten': 20},
    );

    expectTile(tester, ['Butter zum Braten', '≈ 20 g', 'wiegen']);
    await closePage(tester);
  });

  testWidgets('K10: an onion kept in pieces, weighed 90, keeps "1 Zwiebel" '
      'and shows "90 g" under it', (tester) async {
    await open(
      tester,
      '1 Zwiebel',
      'Zwiebel',
      food: stockItem(
        'onion',
        6000,
        unit: InventoryAmountUnit.piece,
        scale: 1000,
        servingQuantity: 80,
        servingQuantityUnit: 'g',
      ).copyWith(name: 'Zwiebel'),
      take: 1000,
      weighed: 90,
    );

    expect(
      find.descendant(of: tile(), matching: textExactly('1 Zwiebel')),
      findsOneWidget,
      reason: 'the tile shows ${textsIn(tester, tile())}',
    );
    expect(
      find.descendant(of: tile(), matching: textExactly('90 g')),
      findsOneWidget,
      reason: 'the tile shows ${textsIn(tester, tile())}',
    );
    await closePage(tester);
  });
}
