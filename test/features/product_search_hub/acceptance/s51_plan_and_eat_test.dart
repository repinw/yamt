// K29 (S51), way in Vorrat: on the page of a generic food counted in pieces,
// "Planen" and eating instead of storing keep the pieces: 3 pieces never
// turn into 3 packages or into 1, and nothing is left in the Vorrat that
// nobody bought.
import 'package:flutter/widgets.dart' show Key;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/'
    'inventory_stock_add_page.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_page_scaffold.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import '../../inventory/acceptance/eat_dock_handles.dart';
import 'collect_scenario.dart';
import 'generic_scenario.dart';
import 'search_hub_scenario.dart';

const Key _confirmKey = eatDockMainButtonKey;

Future<CollectApp> _threeApples(WidgetTester tester) async {
  final app = await openCollecting(
    tester,
    const ProductSearchHubRouteArgs.inventory(offersEatInstead: true),
    off: await serverWith(raw: [serverApfel], perWord: true),
  );
  await typeSearch(tester, 'Apfel');
  await tester.tap(
    find.descendant(of: rowOf('Apfel'), matching: find.text('Apfel')).first,
  );
  await settle(tester);
  for (var i = 0; i < 2; i++) {
    await tester.tap(find.byKey(InventoryStockAddPage.increaseKey));
    await settle(tester);
  }
  expect(find.text('In Vorrat (3 Stück)'), findsOneWidget);
  return app;
}

void main() {
  searchTest('K29 (S51): eating instead of storing: Apfel in the diary in g, '
      'nothing left in the Vorrat, no packages', (tester) async {
    final app = await _threeApples(tester);
    await tester.tap(find.byKey(EatPageScaffold.diaryButtonKey));
    await settle(tester);
    expect(find.textContaining('Packung'), findsNothing);
    await tester.tap(find.byKey(_confirmKey));
    await settle(tester);

    final entry = app.diary.entries.single;
    expect(entry.name, 'Apfel');
    expect(
      entry.consumedUnit,
      ConsumedUnit.grams,
      reason: 'the diary counts grams',
    );
    expect(entry.consumedAmount, 125, reason: 'one piece of 125 g');
    expect(
      app.vorrat.items.where((item) => item.currentAmount > 0),
      isEmpty,
      reason: 'nobody bought an Apfel, so none is left',
    );
    expect(app.vorrat.items.where((item) => item.quantity > 0), isEmpty);
  });

  searchTest('K29 (S51): planning 3 Stück for a later day: the Vorrat holds '
      '3 Stück of one Apfel, the plan eats a piece in g from it', (
    tester,
  ) async {
    final app = await _threeApples(tester);
    await tester.tap(find.byKey(EatPageScaffold.planButtonKey));
    await settle(tester);
    await tester.tap(find.text('OK'));
    await settle(tester);
    await tester.tap(find.byKey(_confirmKey));
    await settle(tester);

    final stored = app.vorrat.items.single;
    expect(stored.name, 'Apfel');
    expect(stored.amountUnit, InventoryAmountUnit.piece);
    expect(stored.currentAmount / stored.amountScale, 3, reason: '3 Stück');
    expect(stored.quantity, 1, reason: 'not 3 packages');
    final plan = app.planned.plans.single;
    expect(plan.name, 'Apfel');
    expect(plan.consumedUnit, ConsumedUnit.grams);
    expect(plan.consumedAmount, 125, reason: 'one piece of 125 g');
    expect(plan.sourceInventoryItemId, stored.id);
    expect(plan.sourceInventoryAmountToRestore, stored.amountScale);
  });
}
