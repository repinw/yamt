import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/kochmodus/application/cook_estimate_take.dart';
import 'package:yamt/features/kochmodus/application/cook_refill.dart';
import 'package:yamt/features/kochmodus/application/cook_takes.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';

// P43, K18, P28: what a "nicht gewogen" line takes of its own estimated food,
// and what a line takes of a food in pieces without a piece weight.

TemplateIngredientRequirement _grams(int amount) =>
    TemplateIngredientRequirement(
      amount: amount,
      unit: TemplateIngredientUnit.gram,
      name: 'Mehl',
    );

/// The estimated food of this cooking: AI estimate, [stock] g of it.
InventoryItem _estimate(int stock) =>
    stockItem('est', stock).copyWith(aiEstimated: true);

/// "100 g Mehl", "nicht gewogen" with the estimated food `est` taking [take].
CookRun _estimated(int take, {int portions = 4}) => buildCookRun(
  portions: portions,
  lines: [
    textLine(
      'a',
      '100 g Mehl',
      settlement: assigned({'est': take}),
      addedItemIds: const ['est'],
    ),
  ],
).withEstimateNotWeighed('a');

Map<String, int> _takes(CookRun run, String lineId) => {
  for (final take in (run.lineOf(lineId)!.settlement as LineAssigned).takes)
    take.itemId: take.amount,
};

/// The refill of the controller, reduced to what these tests need: the line
/// takes again what `cookTakesFor` says for [need] from [items].
CookRefill _refill(
  TemplateIngredientRequirement need,
  List<InventoryItem> items,
) =>
    (run, lineId, itemIds) => run.withTakes(
      lineId,
      cookTakesFor(
        run: run,
        line: run.lineOf(lineId)!,
        need: need,
        items: [
          for (final item in items)
            if (itemIds.contains(item.id)) item,
        ],
        otherReservations: const {},
      ),
    );

void main() {
  group('P43: an estimate larger than the stock of its food', () {
    test('the meal counts what the line needs: the food holds as much', () {
      final run = _estimated(10);

      final filled = cookItemsWithEstimates(run, [_estimate(5)]);

      expect(filled.single.availableAmount, 10);
    });

    test('an estimate that its stock covers stays as the Vorrat has it', () {
      final run = _estimated(10);

      final filled = cookItemsWithEstimates(run, [_estimate(50)]);

      expect(filled.single.availableAmount, 50);
    });

    test('a food the cook picked is never lifted above its stock', () {
      final run = buildCookRun(
        lines: [
          textLine('a', '100 g Mehl', settlement: assigned({'own': 10})),
        ],
      );

      final filled = cookItemsWithEstimates(run, [stockItem('own', 5)]);

      expect(filled.single.availableAmount, 5);
    });

    test('a food of an ordinary line, added by this cooking and weighed, is '
        'an estimate too: the weight is a fact', () {
      final run = buildCookRun(
        lines: [
          textLine(
            'a',
            '100 g Mehl',
            settlement: assigned({'est': 10}),
            addedItemIds: const ['est'],
            weighed: 10,
          ),
        ],
      );

      final filled = cookItemsWithEstimates(run, [_estimate(5)]);

      expect(filled.single.availableAmount, 10);
    });
  });

  group('P43: an own estimate is not refilled when the cooking opens', () {
    test('it does not grow, whatever the Vorrat gives now', () {
      final run = _estimated(5);

      final opened = cookRunOpened(
        run,
        (run, lineId, itemIds) => run.settle(lineId, assigned({'est': 100})),
      );

      expect(_takes(opened, 'a'), {'est': 5});
      expect(opened.isNotWeighed('a'), isTrue);
    });

    test('it stays with the refill of the cooking, which asks for the '
        "line's own need", () {
      final run = _estimated(100);

      final opened = cookRunOpened(run, _refill(_grams(100), [_estimate(300)]));

      expect(_takes(opened, 'a'), {'est': 100});
    });
  });

  group('P43: an own estimate follows a change of portions', () {
    test('twice the portions: it takes twice, also beyond its stock', () {
      final run = _estimated(100, portions: 8);

      final refilled = cookRefillLine(
        run,
        'a',
        _refill(_grams(200), [_estimate(100)]),
      );

      expect(_takes(refilled, 'a'), {'est': 200});
      expect(refilled.isNotWeighed('a'), isTrue);
    });

    test('half the portions: it takes half', () {
      final run = _estimated(100, portions: 2);

      final refilled = cookRefillLine(
        run,
        'a',
        _refill(_grams(50), [_estimate(100)]),
      );

      expect(_takes(refilled, 'a'), {'est': 50});
    });

    test('the same through the takes of the line', () {
      final run = _estimated(100, portions: 8);

      final takes = cookTakesFor(
        run: run,
        line: run.lineOf('a')!,
        need: _grams(200),
        items: [_estimate(100)],
        otherReservations: const {},
      );

      expect(takes.single.itemId, 'est');
      expect(takes.single.amount, 200);
    });
  });

  group('K18: "Alles" of a food in pieces without a piece weight', () {
    // 3 eggs, no weight of a piece: "200 g Zwiebel" cannot say how many.
    final eggs = packItem('egg', 3);

    List<ItemTake> takesFor(int grams, List<ItemTake> held) {
      final line = textLine(
        'a',
        '200 g Zwiebel',
        settlement: LineAssigned(held),
      );
      return cookTakesFor(
        run: buildCookRun(lines: [line]),
        line: line,
        need: _grams(grams),
        items: [eggs],
        otherReservations: const {},
      );
    }

    test('stays after a change of portions, as it was', () {
      final takes = takesFor(400, const [ItemTake(itemId: 'egg', amount: 3)]);

      expect(takes.single.itemId, 'egg');
      expect(takes.single.amount, 3, reason: 'was 0 before');
    });

    test('stays when the portions shrink', () {
      final takes = takesFor(100, const [ItemTake(itemId: 'egg', amount: 2)]);

      expect(takes.single.amount, 2);
    });

    test('never takes more than the food has', () {
      final takes = takesFor(400, const [ItemTake(itemId: 'egg', amount: 5)]);

      expect(takes.single.amount, 3);
    });
  });
}
