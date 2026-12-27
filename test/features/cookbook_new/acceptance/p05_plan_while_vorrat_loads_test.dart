// Planning while the Vorrat items are still loading (found by the integration
// test "plans a Vorlage by its day picker"): a plan made from a Vorlage card
// waits for the items instead of failing; when
// the items fail for good, the message "Eintrag konnte nicht gespeichert
// werden." shows and nothing is planned. A recipe has no such gap: its page
// shows no "Planen" until the items are there.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/cookbook_entry_ink_well.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/fake_vorrat_lists.dart';
import 'list_harness.dart';
import 'recipe_plan_harness.dart';

const _failure = 'Eintrag konnte nicht gespeichert werden.';

Future<(PlanWorld, StreamController<List<InventoryItem>>)> _world(
  WidgetTester tester,
) async {
  final items = StreamController<List<InventoryItem>>();
  addTearDown(items.close);
  final world = await PlanWorld.open(
    tester,
    recipes: [shakshuka(), listVorlage('por', 'Porridge')],
  );
  await world.start(
    tester,
    extra: [
      inventoryItemsProvider.overrideWith(
        () => FakeInventoryItems(items.stream),
      ),
    ],
  );
  return (world, items);
}

Future<void> _planVorlageByLongPress(
  WidgetTester tester,
  PlanWorld world,
) async {
  await world.app.chooseRow(tester, CardRow.templates);
  await tester.longPress(find.byKey(ListKeys.card('por')));
  await world.app.settle(tester);
  await tester.tap(find.byKey(CookbookEntryInkWell.planKey));
  await world.app.settle(tester);
  await world.app.tapText(tester, 'OK');
}

void main() {
  testWidgets('P4: a Vorlage planned while the Vorrat items load is planned '
      'once they arrive', (tester) async {
    final (world, items) = await _world(tester);

    await _planVorlageByLongPress(tester, world);
    items.add(const []);
    await world.app.settle(tester);

    expect(find.text(_failure), findsNothing);
    expect(await world.plans(), hasLength(1));
  });

  testWidgets('P4: a Vorlage planned after the Vorrat items failed for good '
      'shows the failure message and plans nothing', (tester) async {
    final (world, items) = await _world(tester);

    await _planVorlageByLongPress(tester, world);
    items.addError(StateError('offline'));
    await world.app.settle(tester);

    expect(find.text(_failure), findsOneWidget);
    expect(await world.plans(), isEmpty);
  });
}
