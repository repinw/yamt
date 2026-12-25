import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../inventory/acceptance/eat_dock_handles.dart';
import 'collect_scenario.dart';
import 'generic_scenario.dart';
import 'search_hub_scenario.dart';

// Review 1 of #1062, finding 4: Eier in the Vorrat, counted in pieces, with
// no weight known. One Stück collected stays one piece: the list does not
// turn it into 1.000 g with the kcal of 1 kg (the stock amount of a piece is
// 1000 in the Vorrat, not a weight).

void main() {
  searchTest('4: 1 Stück Eier without a known weight is collected: the list '
      'shows no 1.000 g and no kcal of a kilo, and the diary gets one piece', (
    tester,
  ) async {
    final app = await openCollecting(
      tester,
      essen,
      off: await serverWith(),
      vorrat: [vorratFood('Eier', left: 10, unit: InventoryAmountUnit.piece)],
    );
    await typeSearch(tester, 'Eier');
    await collect(tester, 'Eier');
    expect(numberText(tester), '1');
    await tapMain(tester);
    await openList(tester, 1);

    expect(find.textContaining('1.000 g'), findsNothing);
    expect(find.textContaining('600 kcal'), findsNothing);

    await tester.tap(find.textContaining('Ins Tagebuch'));
    await settle(tester);
    expect(app.diary.entries, hasLength(1));
    final entry = app.diary.entries.single;
    expect(entry.consumedAmount, 1, reason: 'one piece, not 1000');
    expect(entry.totalKcal, 0, reason: 'nobody knows what a piece weighs');
  });
}
