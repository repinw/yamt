// K14 (S54): a generic food with something left in the Vorrat stands once on
// top, as the own pack. K29 (S55): in Essen a tap on a "Zuletzt" row with
// something left in the Vorrat eats from the Vorrat.
import 'package:flutter/widgets.dart' show Key;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';

import 'collect_scenario.dart';
import 'generic_pick_scenario.dart';
import 'generic_scenario.dart';
import 'search_hub_scenario.dart';

const _amountKey = Key('eat_page_amount_field');
const _confirmKey = Key('inventory_item_amount_dialog_confirm_button');

Finder _namedApfel() =>
    find.descendant(of: searchRows, matching: find.text('Apfel'));

void main() {
  searchTest('K14 (S54): Apfel with 3 Stück da: one row on top, "3 Stück da", '
      'no second generic row', (tester) async {
    await openCollecting(
      tester,
      essen,
      vorrat: [
        await stockedGeneric(
          serverApfel,
          name: 'Apfel',
          amount: const GenericFoodPieces(3, 125),
        ),
      ],
      off: await serverWith(eaten: [serverApfel], perWord: true),
    );
    await typeSearch(tester, 'Apfel');

    expect(_namedApfel(), findsOneWidget, reason: 'one row Apfel');
    expect(rowText(tester, rowOf('Apfel')), contains('3 Stück da'));
  });

  searchTest('K14 (S54): Apfel with nothing left: the generic row, one row', (
    tester,
  ) async {
    await openCollecting(
      tester,
      essen,
      vorrat: [await eatenBefore(serverApfel, name: 'Apfel', grams: 90)],
      off: await serverWith(eaten: [serverApfel], perWord: true),
    );
    await typeSearch(tester, 'Apfel');

    expect(_namedApfel(), findsOneWidget, reason: 'one row Apfel');
    expect(rowText(tester, rowOf('Apfel')), isNot(contains(' da')));
    expect(
      drawnIconIn(rowOf('Apfel'), 'apfel'),
      findsOneWidget,
      reason: 'the generic row',
    );
  });

  searchTest('K29 (S55): Essen: a tap on "Zuletzt" Magerquark with 250 g da '
      'eats 100 g from the Vorrat', (tester) async {
    final app = await openCollecting(
      tester,
      essen,
      vorrat: [vorratFood('Magerquark', left: 250, initial: 500, manual: true)],
    );
    await typeSearch(tester, '');
    expect(rowText(tester, rowOf('Magerquark')), contains('250 g da'));
    await tapName(tester, 'Magerquark');
    await tester.enterText(find.byKey(_amountKey), '100');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(_confirmKey));
    await settle(tester);

    expect(app.diary.entries.map((e) => (e.name, e.consumedAmount)), [
      ('Magerquark', 100.0),
    ]);
    expect(app.vorrat.items, hasLength(1), reason: 'no second Magerquark');
    expect(app.vorrat.items.single.currentAmount, 150, reason: '150 g da');
  });
}
