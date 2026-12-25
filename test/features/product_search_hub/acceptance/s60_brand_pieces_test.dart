// K33 (S60): in the way in Vorrat the plus on a branded food counted in
// pieces with a known piece weight takes the whole pack, never 1 Stück. Only
// a generic food takes 1 piece.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import 'collect_scenario.dart';
import 'generic_scenario.dart';
import 'search_hub_scenario.dart';

void main() {
  searchTest('K33 (S60): "Eier", a brand hit, pack of 10 Stück: the plus '
      'takes 1 Packung, 10 Stück', (tester) async {
    await openCollecting(
      tester,
      ways['Vorrat']!,
      hits: [
        hit(
          'Eier',
          brand: 'Gut Ei',
          size: '10 Stück',
          serving: 60,
          nutrition: fullLabel(140),
        ),
      ],
    );
    await typeSearch(tester, 'Eier');
    await collect(tester, 'Gut Ei');

    expect(
      textWithAnySpace('1 Packung, 10 Stück'),
      findsOneWidget,
      reason: 'bar',
    );
    expect(find.textContaining('1 Stück'), findsNothing);
  });

  searchTest('K33 (S60): the same pack kept in the Vorrat: 10 Stück, one '
      'pack', (tester) async {
    final app = await openCollecting(
      tester,
      ways['Vorrat']!,
      hits: [
        hit(
          'Eier',
          brand: 'Gut Ei',
          size: '10 Stück',
          serving: 60,
          nutrition: fullLabel(140),
        ),
      ],
    );
    await typeSearch(tester, 'Eier');
    await collect(tester, 'Gut Ei');
    await tester.tap(find.text('In den Vorrat'));
    await settle(tester);

    final eggs = app.vorrat.items.single;
    expect(eggs.amountUnit, InventoryAmountUnit.piece);
    expect(eggs.currentAmount / eggs.amountScale, 10, reason: '10 Stück');
  });

  searchTest('K33 (S60): a generic food in pieces still takes 1 Stück', (
    tester,
  ) async {
    await openCollecting(
      tester,
      ways['Vorrat']!,
      off: await serverWith(raw: [serverApfel], perWord: true),
    );
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Apfel');
    expect(textWithAnySpace('1 Stück, 125 g'), findsOneWidget);
  });
}
