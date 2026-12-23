// K10, part "Amount and name on the tile": when the cook sets the amount in
// "Menge für dieses Kochen", a line whose text has its own measure and no
// parsed amount ("1 Prise Salz", "etwas Öl") shows that amount once before
// its food, never two amounts and never the old text as the name.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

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
    int? own,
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
    final base0 = guideRun(recipe, 0);
    final base = own == null ? base0 : base0.withAmount('line-0', own);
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

  InventoryItem inGrams(String id, String name, int amount) =>
      stockItem(id, amount).copyWith(name: name);

  Finder tile() => find.byKey(tileKey('line-0'));

  void expectTile(WidgetTester tester, String title) {
    expect(
      find.descendant(of: tile(), matching: textExactly(title)),
      findsOneWidget,
      reason: 'the tile shows ${textsIn(tester, tile())}',
    );
    expect(
      textsIn(tester, tile()).where((text) => text.contains(title)),
      hasLength(1),
      reason: 'the tile shows ${textsIn(tester, tile())}',
    );
  }

  testWidgets('K10: "1 Prise Salz" kept in g, amount set to 5, reads '
      '"5 g Salz"', (tester) async {
    await open(
      tester,
      '1 Prise Salz',
      'Salz',
      food: inGrams('salt', 'Salz', 500),
      take: 5,
      own: 5,
    );
    expectTile(tester, '5 g Salz');
    await closePage(tester);
  });

  testWidgets('K10: "etwas Öl" kept in g, amount set to 20, reads "20 g Öl"', (
    tester,
  ) async {
    await open(
      tester,
      'etwas Öl',
      'Öl',
      food: inGrams('oil', 'Öl', 500),
      take: 20,
      own: 20,
    );
    expectTile(tester, '20 g Öl');
    await closePage(tester);
  });

  testWidgets('K10: "etwas Öl" kept in pieces, amount set to 2, reads '
      '"2 Öl", never "2 etwas Öl"', (tester) async {
    await open(
      tester,
      'etwas Öl',
      'Öl',
      food: stockItem(
        'oil',
        6000,
        unit: InventoryAmountUnit.piece,
        scale: 1000,
      ).copyWith(name: 'Öl'),
      take: 2000,
      own: 2,
    );
    expectTile(tester, '2 Öl');
    await closePage(tester);
  });

  // Guards: what stays as it is.
  testWidgets('K10: "2 EL Öl" set to 3 reads "3 EL Öl"', (tester) async {
    await open(
      tester,
      '2 EL Öl',
      'Öl',
      food: inGrams('oil', 'Öl', 500),
      take: 45,
      own: 3,
    );
    expectTile(tester, '3 EL Öl');
    await closePage(tester);
  });

  testWidgets('K10: "Butter zum Braten" set to 30 g reads '
      '"30 g Butter zum Braten"', (tester) async {
    await open(
      tester,
      'Butter zum Braten',
      'Butter',
      food: inGrams('butter', 'Butter', 250),
      take: 30,
      own: 30,
      estimates: const {'Butter zum Braten': 20},
    );
    expectTile(tester, '30 g Butter zum Braten');
    await closePage(tester);
  });
}
