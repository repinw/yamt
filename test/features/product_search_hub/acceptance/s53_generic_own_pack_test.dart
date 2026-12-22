// K29, K33 (S53): a generic food that lies in the Vorrat and stands on top as
// an own pack is taken as the generic row is: in Kombinieren without the
// product editor, and its plus in the way in Vorrat takes 1 Stück (Apfel) or
// asks first (Mehl, K36), never a new full pack.
import 'package:flutter/widgets.dart' show Key;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';

import 'collect_scenario.dart';
import 'generic_pick_scenario.dart';
import 'generic_scenario.dart';
import 'search_hub_scenario.dart';

Future<InventoryItem> _apples() => stockedGeneric(
  serverApfel,
  name: 'Apfel',
  amount: const GenericFoodPieces(3, 125),
);

Future<InventoryItem> _flour() => stockedGeneric(
  serverMehl,
  name: 'Mehl',
  amount: const GenericFoodMeasure(1000),
);

void main() {
  searchTest('K29 (S53): Kombinieren: the own pack Apfel joins as a generic '
      'food, with no editor', (tester) async {
    final handed = await openToPick(
      tester,
      ways['Kombinieren']!,
      vorrat: [await _apples()],
    );
    await typeSearch(tester, 'Apfel');
    await tapName(tester, 'Apfel');

    // As for the generic row, the page of one food opens: its eat button
    // stands there, the product editor does not.
    const confirm = Key('inventory_item_amount_dialog_confirm_button');
    expect(find.byKey(confirm), findsOneWidget, reason: 'the page of Apfel');
    await tester.tap(find.byKey(confirm));
    await settle(tester);

    expect(handed.closed, isTrue, reason: 'the food went through');
    final food =
        (handed.value!
                as ({
                  InventoryItemEatRequest request,
                  InventoryReceiptManualProductResult result,
                }))
            .result
            .item;
    expect(food.name, 'Apfel');
    expect(food.genericFood?.id, 'apfel');
  });

  searchTest('K33 (S53): Vorrat: the plus on the own pack Apfel takes 1 '
      'Stück, 125 g, and no new full pack', (tester) async {
    await openCollecting(tester, ways['Vorrat']!, vorrat: [await _apples()]);
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Apfel');

    await openList(tester, 1);
    expect(find.text('1 Stück'), findsOneWidget);
    expect(find.text('je 125 g'), findsOneWidget);
    expect(find.textContaining('Packung'), findsNothing);
  });

  searchTest('K33 (S53): Vorrat: the plus on the own pack Mehl asks '
      '"Wie viel Mehl?" first', (tester) async {
    await openCollecting(tester, ways['Vorrat']!, vorrat: [await _flour()]);
    await typeSearch(tester, 'Mehl');
    await collect(tester, 'Mehl');

    expect(find.text('Wie viel Mehl?'), findsOneWidget);
  });
}
