// K29 (S47): a generic food that lies in the Vorrat and stands on top as an
// own pack while I type is taken as the generic row is: without the product
// editor, and it stays a generic food (inventory GF6). In Beleg and "Produkt
// wechseln" it goes through at once, in the Vorrat it starts with 1 piece or
// the question for the amount (K33, K36). The same holds for it in "Zuletzt".
import 'package:flutter/widgets.dart' show Key;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/'
    'inventory_stock_add_page.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import 'collect_scenario.dart';
import 'generic_pick_scenario.dart';
import 'generic_scenario.dart';
import 'search_hub_scenario.dart';

/// Apfel in the Vorrat, 6 pieces of 125 g, standing on top as an own pack.
Future<InventoryItem> _apples() => stockedGeneric(
  serverApfel,
  name: 'Apfel',
  amount: const GenericFoodPieces(6, 125),
);

/// Mehl in the Vorrat, 1000 g.
Future<InventoryItem> _flour() => stockedGeneric(
  serverMehl,
  name: 'Mehl',
  amount: const GenericFoodMeasure(1000),
);

void main() {
  group('K29 (S47) Essen', () {
    searchTest('K29 (S47): Essen: the own pack Apfel is eaten from the '
        'Vorrat, as today', (tester) async {
      final app = await openCollecting(
        tester,
        essen,
        vorrat: [await _apples()],
      );
      await typeSearch(tester, 'Apfel');
      await tapName(tester, 'Apfel');
      await tester.tap(
        find.byKey(const Key('inventory_item_amount_dialog_confirm_button')),
      );
      await settle(tester);

      expect(app.diary.entries.map((e) => e.name), ['Apfel']);
      expect(app.vorrat.items, hasLength(1), reason: 'no second pack');
      expect(app.vorrat.items.single.currentAmount, lessThan(6000));
    });
  });

  group('S47 Beleg and "Produkt wechseln"', () {
    searchTest(
      'K29 (S47): Beleg: the own pack Apfel returns at once as a generic '
      'food, with no editor',
      (tester) async {
        final handed = await openToPick(
          tester,
          beleg('APFEL LOSE'),
          vorrat: [await _apples()],
        );
        await typeSearch(tester, 'Apfel');
        await tapName(tester, 'Apfel');

        expect(handed.closed, isTrue);
        expect(handed.pushed, 0, reason: 'no editor or page was pushed');
        expect(handed.food!.item.name, 'Apfel');
        expect(handed.food!.item.genericFood?.id, 'apfel');
      },
    );

    searchTest(
      'K29 (S47): "Produkt wechseln": the own pack Apfel is taken as the '
      'generic row would take it, with no editor',
      (tester) async {
        final replaced = vorratFood('Reis', left: 1000);
        final handed = await openToPick(
          tester,
          ProductSearchHubRouteArgs.selection(item: replaced),
          vorrat: [replaced, await _apples()],
        );
        await typeSearch(tester, 'Apfel');
        await tapName(tester, 'Apfel');

        expect(handed.closed, isTrue);
        expect(handed.pushed, 0, reason: 'no editor or page was pushed');
        final item = handed.food!.item;
        expect(item.genericFood?.id, 'apfel');
        expect(item.amountUnit, InventoryAmountUnit.gram);
        expect(item.initialAmount, 1000, reason: 'one pack of the old food');
      },
    );
  });

  group('S47 Vorrat', () {
    searchTest(
      'K29 (S47): Vorrat: a tap on the own pack Apfel starts with 1 piece '
      'and it stays a generic food',
      (tester) async {
        final app = await openCollecting(
          tester,
          ways['Vorrat']!,
          vorrat: [await _apples()],
        );
        await typeSearch(tester, 'Apfel');
        await tapName(tester, 'Apfel');

        expect(find.byKey(InventoryStockAddPage.confirmKey), findsOneWidget);
        await tester.tap(find.byKey(InventoryStockAddPage.confirmKey));
        await settle(tester);

        final added = app.vorrat.items.where(
          (item) => item.initialAmount / item.amountScale == 1,
        );
        expect(added, hasLength(1), reason: 'a new pack of 1 piece');
        expect(added.single.amountUnit, InventoryAmountUnit.piece);
        expect(added.single.servingQuantity, 125);
        expect(added.single.genericFood?.id, 'apfel');
      },
    );

    searchTest('K29 (S47): Vorrat: a tap on the own pack Mehl asks "Wie viel '
        'Mehl?" first', (tester) async {
      await openCollecting(tester, ways['Vorrat']!, vorrat: [await _flour()]);
      await typeSearch(tester, 'Mehl');
      await tapName(tester, 'Mehl');

      expect(find.text('Wie viel Mehl?'), findsOneWidget);
      expect(find.byKey(InventoryStockAddPage.confirmKey), findsNothing);
    });

    searchTest(
      'K29 (S47): Vorrat: Apfel from "Zuletzt" starts with 1 piece and '
      'stays a generic food',
      (tester) async {
        final app = await openCollecting(
          tester,
          ways['Vorrat']!,
          vorrat: [await eatenBefore(serverApfel, name: 'Apfel', grams: 150)],
        );
        await tapName(tester, 'Apfel');

        expect(find.byKey(InventoryStockAddPage.confirmKey), findsOneWidget);
        await tester.tap(find.byKey(InventoryStockAddPage.confirmKey));
        await settle(tester);

        final added = app.vorrat.items.where((item) => item.currentAmount > 0);
        expect(added, hasLength(1));
        expect(added.single.amountUnit, InventoryAmountUnit.piece);
        expect(added.single.currentAmount / added.single.amountScale, 1);
        expect(added.single.genericFood?.id, 'apfel');
      },
    );
  });
}
