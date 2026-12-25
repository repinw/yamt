import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../inventory/acceptance/eat_dock_handles.dart';
import 'collect_scenario.dart';
import 'generic_scenario.dart';
import 'search_hub_scenario.dart';

// Review 3 of #1062, R1 and the rest of finding 4: pieces of an unknown
// weight, collected and then changed in the list. The stock takes the count
// of pieces, not a share of what the first amount took.

InventoryItem _oldBroetchen() => vorratFood(
  'Brötchen',
  left: 6,
  unit: InventoryAmountUnit.piece,
).copyWith(amountScale: 1, currentAmount: 6, initialAmount: 6);

Future<CollectApp> _collectCounted(
  WidgetTester tester,
  InventoryItem food,
  String typed,
  String newCount,
) async {
  final app = await openCollecting(
    tester,
    essen,
    off: await serverWith(),
    vorrat: [food],
  );
  await typeSearch(tester, food.name);
  await collect(tester, food.name);
  await dockEnterNumber(tester, typed);
  await tapMain(tester);
  await openList(tester, 1);
  await tester.tap(find.bySemanticsLabel('Menge ${food.name} ändern'));
  await settle(tester);
  await typeInSheet(tester, newCount);
  await tester.tap(find.text('Übernehmen'));
  await settle(tester);
  await tester.tap(find.textContaining('Ins Tagebuch'));
  await settle(tester);
  return app;
}

void main() {
  searchTest('R1: old Brötchen (scale 1, 6 left): 0,5 typed, count changed to '
      '2 in the list: 2 pieces are taken', (tester) async {
    final app = await _collectCounted(tester, _oldBroetchen(), '0,5', '2');

    expect(app.vorrat.items.single.currentAmount, 4);
  });

  searchTest('R1: old Brötchen: 1,5 typed, count changed to 3 in the list: '
      '3 pieces are taken', (tester) async {
    final app = await _collectCounted(tester, _oldBroetchen(), '1,5', '3');

    expect(app.vorrat.items.single.currentAmount, 3);
  });

  searchTest('finding 4: Eier in pieces: count changed to 3 in the list '
      'is saved as 3 pieces without kcal', (tester) async {
    final app = await _collectCounted(
      tester,
      vorratFood('Eier', left: 10, unit: InventoryAmountUnit.piece),
      '1',
      '3',
    );

    expect(app.diary.entries.single.consumedAmount, 3);
    expect(app.diary.entries.single.totalKcal, 0);
    expect(app.vorrat.items.single.currentAmount, 7000);
  });

  searchTest('finding 4: Eier in pieces, 10 left: the dock names the pieces '
      'left above the number', (tester) async {
    await openCollecting(
      tester,
      essen,
      off: await serverWith(),
      vorrat: [vorratFood('Eier', left: 10, unit: InventoryAmountUnit.piece)],
    );
    await typeSearch(tester, 'Eier');
    await collect(tester, 'Eier');
    await dockEnterNumber(tester, '12');

    final line = find.text('Nur noch 10 Stück da');
    expect(line, findsOneWidget);
    expect(
      tester.getRect(line).bottom,
      lessThanOrEqualTo(tester.getRect(find.byKey(eatDockNumberKey)).top),
    );
  });
}
