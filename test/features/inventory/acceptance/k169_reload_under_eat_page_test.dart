import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_calorie_entry_commit_store.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'inventory_list_view_controller.dart';
import 'package:yamt/features/inventory/presentation/inventory_page.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_item_actions_card.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_home_shell_top_chrome.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../calories/support/fake_calories_repositories.dart';
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'unified_look_harness.dart' as look;

// Source: K169 in the criteria of the inventory feature (#473): the Vorrat
// loads anew while the eat page of "Skyr" is open, so the list below is built
// anew. What the page closes with still counts.

/// The diary: keeps what is saved in it, and what that takes from the Vorrat.
class _Diary extends Fake implements InventoryCalorieEntryCommitStore {
  final saved = <({String name, double amount})>[];
  final taken = <({String itemId, num amount})>[];

  @override
  Future<List<InventoryCalorieEntryCommitResult>?>
  commitEntryAndInventoryItems({
    required CalorieEntry entry,
    required List<PendingInventoryConsumption> pendingConsumptions,
  }) async {
    saved.add((name: entry.name, amount: entry.consumedAmount));
    return [
      for (final pending in pendingConsumptions)
        () {
          taken.add((itemId: pending.itemId, amount: pending.amount));
          return InventoryCalorieEntryCommitResult(
            itemId: pending.itemId,
            quantity: 1,
            currentAmount: 500 - pending.amount,
          );
        }(),
    ];
  }
}

/// The Vorrat: each load after the first takes a moment, as from the network.
class _SlowReloads extends FakeInventoryItemRepository {
  new(super.items);

  var _loadedOnce = false;

  @override
  Stream<List<InventoryItem>> watchAll() async* {
    if (_loadedOnce) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    _loadedOnce = true;
    yield* super.watchAll();
  }
}

enum _View {
  rows,
  tiles,
  receipts;

  Finder get skyr => find.byKey(switch (this) {
    rows => const ValueKey('inventory_entry_row_skyr'),
    tiles => const ValueKey('inventory_entry_tile_skyr'),
    receipts => const ValueKey('receipt_item_row_skyr'),
  });
}

/// Opens the eat page of "Skyr" from the list in [view], enters 200 g, and
/// lets the Vorrat load anew below the open page.
Future<_Diary> _enterThenReload(WidgetTester tester, _View view) async {
  final diary = _Diary();
  final log = FakeCalorieLogRepository();
  addTearDown(log.dispose);
  final items = [
    stockFood('Skyr', id: 'skyr', initial: 500),
    stockFood('Haferflocken', id: 'hafer'),
  ];
  await look.pumpVorratPage(
    tester,
    items: items,
    repository: _SlowReloads(items),
    extraOverrides: [
      inventoryCalorieEntryCommitStoreProvider.overrideWithValue(diary),
      calorieLogRepositoryProvider.overrideWithValue(log),
    ],
  );
  final container = ProviderScope.containerOf(
    tester.element(find.byType(InventoryPage)),
  );
  final list = container.read(inventoryListViewControllerProvider.notifier);
  switch (view) {
    case _View.rows:
      break;
    case _View.tiles:
      list.toggleViewMode();
    case _View.receipts:
      list.setGroupByReceipt(groupByReceipt: true);
  }
  await look.settle(tester);
  if (view == _View.receipts && view.skyr.evaluate().isEmpty) {
    // A receipt starts closed.
    await tester.tap(find.byIcon(Icons.expand_more).first);
    await look.settle(tester);
  }
  await tester.ensureVisible(view.skyr);
  final row = tester.element(view.skyr);
  await tester.tap(view.skyr);
  // The page is still sliding in: the list below it is not paused yet.
  for (var i = 0; i < 50 && find.byKey(eatDockKey).evaluate().isEmpty; i++) {
    await tester.pump(const Duration(milliseconds: 10));
  }
  expect(find.byKey(eatDockKey), findsOneWidget, reason: 'the page opens');
  container.invalidate(inventoryItemsProvider);
  await tester.pump(const Duration(milliseconds: 10));
  await look.settle(tester);
  expect(row.mounted, isFalse, reason: 'the list below was built anew');
  expect(find.byKey(eatDockKey), findsOneWidget, reason: 'the page stays open');
  await dockEnterAmount(tester, '200');
  return diary;
}

void main() {
  for (final view in _View.values) {
    testWidgets('K169: ${view.name}: the Vorrat loads anew under the eat page, '
        'then Kombinieren: "Skyr" comes with 200 g', (tester) async {
      await _enterThenReload(tester, view);

      final link = find.byKey(EatItemActionsCard.combineKey);
      await tester.ensureVisible(link);
      await tester.tap(link);
      await look.settle(tester);
      final confirm = find.byKey(
        InventoryHomeShellTopChrome.confirmSelectionKey,
      );
      expect(confirm, findsOneWidget, reason: 'the selection starts');
      final hafer = find.text('Haferflocken').first;
      await tester.ensureVisible(hafer);
      await tester.tap(hafer);
      await look.settle(tester);
      await tester.tap(confirm);
      await look.settle(tester);

      expect(
        find.descendant(
          of: find.byKey(const Key('eat_ingredient_row_skyr')),
          matching: find.text('200 g'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('K169: ${view.name}: the Vorrat loads anew under the eat page, '
        'then "Ins Tagebuch": 200 g are saved once', (tester) async {
      final diary = await _enterThenReload(tester, view);

      await tester.tap(find.byKey(eatDockMainButtonKey));
      await look.settle(tester);

      expect(diary.saved, [(name: 'Skyr', amount: 200.0)]);
      expect(diary.taken, [(itemId: 'skyr', amount: 200)]);
    });
  }
}
