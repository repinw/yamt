// B39, B40, LK4 (the row) and LK8 (the row): the value line of a recipe row.
//
// The macro order is not asserted anywhere (user decision 2026-12-23: fat,
// carbs, protein; the order of the shared line is covered by B6). The
// numbers are found by their fixed colours, the letters are asserted in one
// test of their own.
//
// Red for the right reason today: there is no row with a value line; the card
// shows the estimate only and never the last cooking, so a cooked recipe
// still reads "≈ 324 kcal" instead of "351 kcal", and a recipe without values
// shows no "kcal offen".
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import '../../kochmodus/kochmodus_fixtures.dart';
import '../../recipes/cook_run_fixtures.dart';
import 'acceptance_harness.dart';
import 'list_harness.dart';

final _d20 = DateTime.utc(2026, 12, 20, 18);
final _d22 = DateTime.utc(2026, 12, 22, 18);

Future<CookbookAcceptance> _open(
  WidgetTester tester, {
  required List<RecipeLastCook> cooked,
  double? estimate = 324,
  List<InventoryItem> stock = const [],
}) async {
  final app = await CookbookAcceptance.open(
    recipes: [listRecipe('r1', 'Shakshuka', kcal: estimate)],
    stock: stock,
  );
  app.listOptions();
  await app.seedLastCooks(tester, cooked);
  return app;
}

void main() {
  group('B39 the row shows the last cooking, else the estimate with "≈"', () {
    testWidgets('B39: never cooked: the estimate, with "≈"', (tester) async {
      final app = await _open(tester, cooked: []);
      await app.start(tester);

      expectValues(
        tester,
        'r1',
        kcalText: '≈ 324 kcal',
        fat: '21',
        carbs: '16',
        protein: '19',
      );
    });

    testWidgets('B39: cooked once: its values, no "≈", not the estimate', (
      tester,
    ) async {
      final app = await _open(
        tester,
        cooked: [
          lastCookOf(
            'r1',
            cookedAt: _d22,
            kcal: 351,
            fat: 22,
            carbs: 17,
            protein: 22,
          ),
        ],
      );
      await app.start(tester);

      expectValues(
        tester,
        'r1',
        kcalText: '351 kcal',
        fat: '22',
        carbs: '17',
        protein: '22',
      );
    });

    testWidgets('B39: the original never cooked, version "Scharf" cooked: '
        '410 kcal, no "≈"', (tester) async {
      final app = await _open(
        tester,
        cooked: [
          lastCookOf('r1', cookedAt: _d22, versionId: 'scharf', kcal: 410),
        ],
      );
      await app.start(tester);

      expect(valuesOfRow(tester, 'r1').kcalText, '410 kcal');
    });

    testWidgets('B39: original 20.12. (351), "Scharf" 22.12. (410): the '
        'version cooked last, 410 kcal', (tester) async {
      final app = await _open(
        tester,
        cooked: [
          lastCookOf('r1', cookedAt: _d20, kcal: 351),

          lastCookOf(
            'r1',
            cookedAt: _d22,
            versionId: 'scharf',
            kcal: 410,
            cookingId: 'c2',
          ),
        ],
      );
      await app.start(tester);

      expect(valuesOfRow(tester, 'r1').kcalText, '410 kcal');
    });

    testWidgets('B39: "Scharf" 20.12. (410), original 22.12. (351): 351 '
        'kcal', (tester) async {
      final app = await _open(
        tester,
        cooked: [
          lastCookOf('r1', cookedAt: _d20, versionId: 'scharf', kcal: 410),

          lastCookOf('r1', cookedAt: _d22, kcal: 351, cookingId: 'c2'),
        ],
      );
      await app.start(tester);

      expect(valuesOfRow(tester, 'r1').kcalText, '351 kcal');
    });

    testWidgets('B39/LK7: the record cannot be read: the estimate with "≈"', (
      tester,
    ) async {
      final app = await _open(tester, cooked: []);
      await app.seedLastCooks(tester, [
        lastCookOf('r1', cookedAt: _d22, kcal: 351),
      ], sealedWith: PayloadCipher(await PayloadCipher.newDataKey()));
      await app.start(tester);

      expect(valuesOfRow(tester, 'r1').kcalText, '≈ 324 kcal');
    });

    testWidgets('B39: a run is running (its lines count 422 kcal), the last '
        'cooking says 699: 699 kcal, no "≈"', (tester) async {
      final app = await _open(
        tester,
        cooked: [lastCookOf('r1', cookedAt: _d22, kcal: 699)],
        stock: [_pasta()],
      );
      await tester.runAsync(() => app.kitchen.start(_runOf422()));
      await app.start(tester);

      expect(valuesOfRow(tester, 'r1').kcalText, '699 kcal');
    });

    testWidgets('B39: a run is running, never cooked, estimate 324: '
        '"≈ 324 kcal", not the run\'s 422', (tester) async {
      final app = await _open(tester, cooked: [], stock: [_pasta()]);
      await tester.runAsync(() => app.kitchen.start(_runOf422()));
      await app.start(tester);

      expect(valuesOfRow(tester, 'r1').kcalText, '≈ 324 kcal');
    });

    testWidgets('B39: the Vorrat holds foods of the same names: the estimate '
        'stays until the first cooking', (tester) async {
      final app = await _open(
        tester,
        cooked: [],
        stock: [
          _pasta(),
          _pasta(id: 's2', name: 'Mais'),
        ],
      );
      await app.start(tester);

      expectValues(
        tester,
        'r1',
        kcalText: '≈ 324 kcal',
        fat: '21',
        carbs: '16',
        protein: '19',
      );
    });

    testWidgets('B39: the letters of the value line are F, K and E', (
      tester,
    ) async {
      final app = await _open(
        tester,
        cooked: [
          lastCookOf(
            'r1',
            cookedAt: _d22,
            kcal: 351,
            fat: 22,
            carbs: 17,
            protein: 22,
          ),
        ],
      );
      await app.start(tester);

      // The order of the groups is not asserted (see the header). "K" is the
      // carbs letter of the shared macro line: the user decided only the order.
      final words = valuesOfRow(tester, 'r1').allWords.join(' | ');
      expect(words, contains('F 22'));
      expect(words, contains('K 17'));
      expect(words, contains('E 22'));
    });
  });

  group('B40 a recipe without any values shows no numbers and no 0', () {
    testWidgets('B40: no estimate (failed), never cooked: no number, no 0, '
        'the row stays, "kcal offen"', (tester) async {
      final app = await CookbookAcceptance.open(
        recipes: [
          listRecipe('r1', 'Pandan-Kuchen'),
          listRecipe('r2', 'Shakshuka', kcal: 324),
        ],
      );
      app.estimate.failure = Exception('no estimate');
      app.listOptions();
      await app.start(tester);

      final values = valuesOfRow(tester, 'r1');
      expect(find.byKey(ListKeys.row('r1')), findsOneWidget);
      expect(find.text('Pandan-Kuchen'), findsOneWidget, reason: 'its name');
      expect(values.kcalText, isNull, reason: 'no kcal number');
      expect(
        find.descendant(
          of: find.byKey(ListKeys.row('r1')),
          matching: find.text('kcal offen'),
        ),
        findsOneWidget,
      );
      expect(values.fat, isNull);
      expect(values.carbs, isNull);
      expect(values.protein, isNull);
      expect(values.allWords.join(' '), isNot(contains('0 kcal')));
      expect(find.byKey(ListKeys.row('r2')), findsOneWidget, reason: 'list ok');
    });

    testWidgets('B40: the row keeps the text "kcal offen"', (tester) async {
      final app = await CookbookAcceptance.open(
        recipes: [listRecipe('r1', 'Pandan-Kuchen')],
      );
      app.estimate.failure = Exception('no estimate');
      app.listOptions();
      await app.start(tester);

      final row = find.byKey(ListKeys.row('r1'));
      expect(
        find.descendant(of: row, matching: find.text('kcal offen')),
        findsOneWidget,
      );
    });

    testWidgets('B40: the estimate is still being made: no number, no 0', (
      tester,
    ) async {
      final app = await CookbookAcceptance.open(
        recipes: [listRecipe('r1', 'Pandan-Kuchen')],
      );
      app.estimate.hold();
      app.listOptions();
      await app.start(tester);

      final values = valuesOfRow(tester, 'r1');
      expect(values.kcalText, isNull);
      expect(
        find.descendant(
          of: find.byKey(ListKeys.row('r1')),
          matching: find.text('kcal offen'),
        ),
        findsOneWidget,
      );
      expect(values.fat, isNull);
      expect(values.allWords.join(' '), isNot(contains('0 kcal')));
      app.estimate.release();
      await app.settle(tester);
    });

    testWidgets('B40: a value the last cooking does not know shows no number '
        'and never 0, the others show', (tester) async {
      final app = await _open(
        tester,
        cooked: [
          lastCookOf('r1', cookedAt: _d22, kcal: 351, carbs: 17, protein: 22),
        ],
      );
      await app.start(tester);

      expectValues(
        tester,
        'r1',
        kcalText: '351 kcal',
        carbs: '17',
        protein: '22',
      );
      expect(
        valuesOfRow(tester, 'r1').allWords.join(' '),
        isNot(matches(RegExp(r'F\s0\b'))),
      );
    });
  });

  group('LK4 and LK8 on the row', () {
    testWidgets('LK4: cooked, so no "≈" any more (original cooked once)', (
      tester,
    ) async {
      final app = await _open(
        tester,
        cooked: [lastCookOf('r1', cookedAt: _d22, kcal: 466)],
      );
      await app.start(tester);

      expect(valuesOfRow(tester, 'r1').kcalText, '466 kcal');
      expect(
        valuesOfRow(tester, 'r1').allWords.join(' '),
        isNot(contains('≈')),
      );
    });

    testWidgets('LK8: the cooked meal is gone from the Vorrat: the row keeps '
        '466 kcal, no "≈"', (tester) async {
      // The last cooking names the meal "c1-m"; the Vorrat holds no such
      // meal, as after "Verwerfen".
      final app = await _open(
        tester,
        cooked: [lastCookOf('r1', cookedAt: _d22, kcal: 466)],
      );
      await app.start(tester);

      expect(valuesOfRow(tester, 'r1').kcalText, '466 kcal');
    });
  });
}

InventoryItem _pasta({String id = 's1', String name = 'Nudeln'}) =>
    InventoryItem.create(
      id: id,
      name: name,
      entryDate: DateTime.utc(2026, 11),
      storeName: 'Laden',
      quantity: 1,
      initialAmount: 1000,
      currentAmount: 1000,
      amountUnit: InventoryAmountUnit.gram,
      nutrition: const GlobalFoodNutrition(
        qualityStatus: GlobalFoodNutritionQualityStatus.verified,
        per100Kcal: 211,
        per100Protein: 10,
        per100Carbs: 20,
        per100Fat: 8,
      ),
    );

// A run of "r1" for one portion whose only planned line takes 200 g of the
// pasta (422 kcal) and whose other line is left out.
CookRun _runOf422() => withoutPicture(
  buildCookRun(
    id: 'recipe-r1',
    recipeId: 'r1',
    portions: 1,
    lines: [
      textLine('line-0', '200 g Nudeln', settlement: assigned({'s1': 200})),
      textLine('line-1', '1 Dose Mais', settlement: const LineIgnored()),
    ],
  ),
);
