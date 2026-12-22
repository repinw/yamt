import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/data/'
    'global_barcode_candidate_repository.dart';
import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/global_barcode_candidate.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'inventory_items_controller.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'manual_product_save_controller.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'inventory_manual_product_save_outcome.dart';

import '../../../../helpers/inventory_item_whole_list_writes.dart';
import '../../../product_search_hub/support/fake_product_search_sources.dart';

final DateTime _now = DateTime(2026, 12, 5, 12);

void main() {
  final now = DateTime(2026, 10, 20);
  final item = InventoryItem.create(
    id: 'draft',
    name: 'Muesli',
    entryDate: now,
    storeName: 'Manual',
    quantity: 1,
    barcode: '4006381333931',
  );
  final result = InventoryReceiptManualProductResult(
    item: item,
    action: InventoryReceiptManualProductAction.addToInventory,
  );

  Future<(_MemoryInventory, _RecordingBarcodeCandidates)> save({
    required bool catalogWriteSucceeds,
    bool addToInventory = true,
  }) async {
    final inventory = _MemoryInventory([]);
    final barcodes = _RecordingBarcodeCandidates();
    final container = ProviderContainer(
      overrides: [
        inventoryItemRepositoryProvider.overrideWithValue(inventory),
        clockProvider.overrideWithValue(() => _now),
        globalFoodItemRepositoryProvider.overrideWithValue(
          catalogWriteSucceeds
              ? FakeGlobalFoodItemRepository()
              : _FailingCatalog(),
        ),
        globalBarcodeCandidateRepositoryProvider.overrideWithValue(barcodes),
      ],
    );
    addTearDown(container.dispose);

    // Nothing listens: the controller keeps itself and the Vorrat alive.
    final outcome = await container
        .read(manualProductSaveControllerProvider.notifier)
        .save(
          result: result,
          item: item,
          barcode: '4006381333931',
          storeName: 'Manual',
          addToInventory: addToInventory,
        );
    expect(outcome.status, InventoryManualProductSaveStatus.saved);
    await pumpEventQueue();
    return (inventory, barcodes);
  }

  test('points the item at the product once the catalog has it', () async {
    final (inventory, barcodes) = await save(catalogWriteSucceeds: true);

    expect(
      isPendingGlobalFoodItemId(inventory.items.single.globalFoodItemId),
      isFalse,
    );
    expect(barcodes.recorded, ['4006381333931']);
  });

  test('shares the product of a plan without a Vorrat write', () async {
    final (inventory, barcodes) = await save(
      catalogWriteSucceeds: true,
      addToInventory: false,
    );

    expect(inventory.items, isEmpty);
    expect(inventory.writes, 0);
    expect(barcodes.recorded, ['4006381333931']);
  });

  test('keeps the item private when the catalog write fails (#806)', () async {
    final (inventory, barcodes) = await save(catalogWriteSucceeds: false);

    expect(
      isPendingGlobalFoodItemId(inventory.items.single.globalFoodItemId),
      isTrue,
    );
    expect(barcodes.recorded, isEmpty);
  });

  ProviderContainer containerOf(
    _MemoryInventory inventory, {
    GlobalFoodItemRepository? catalog,
    _RecordingBarcodeCandidates? barcodes,
  }) {
    final container = ProviderContainer(
      overrides: [
        inventoryItemRepositoryProvider.overrideWithValue(inventory),
        clockProvider.overrideWithValue(() => _now),
        globalFoodItemRepositoryProvider.overrideWithValue(
          catalog ?? FakeGlobalFoodItemRepository(),
        ),
        globalBarcodeCandidateRepositoryProvider.overrideWithValue(
          barcodes ?? _RecordingBarcodeCandidates(),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<InventoryManualProductSaveOutcome> saveWith(
    ProviderContainer container, {
    InventoryItem Function(InventoryItem item)? adjustItem,
    bool addToInventory = true,
    bool Function()? isWanted,
  }) => container
      .read(manualProductSaveControllerProvider.notifier)
      .save(
        result: result,
        item: item,
        barcode: '4006381333931',
        storeName: 'Manual',
        adjustItem: adjustItem,
        addToInventory: addToInventory,
        isWanted: isWanted,
      );

  test('writes the Vorrat item and returns it', () async {
    final inventory = _MemoryInventory([]);
    final outcome = await saveWith(containerOf(inventory));
    await pumpEventQueue();

    expect(outcome.status, InventoryManualProductSaveStatus.saved);
    expect(outcome.item, isNotNull);
    expect(inventory.items.map((stored) => stored.id), [outcome.item!.id]);
    expect(inventory.items.single.name, 'Muesli');
  });

  test('a plain food keeps its icon and its saved food in the Vorrat '
      '(#967)', () async {
    const food = SavedGenericFood(
      id: 'milch',
      unit: InventoryAmountUnit.milliliter,
      portions: [
        GenericFoodPortion(
          id: 'glass',
          name: '1 Glas',
          amount: 200,
          counted: false,
        ),
      ],
    );
    final plain =
        InventoryItem.create(
          id: 'plain',
          name: 'Milch',
          entryDate: now,
          storeName: 'Manual',
          quantity: 1,
        ).copyWith(
          productSnapshot: item.productSnapshot.copyWith(
            icon: const ItemIcon.given('milch'),
            genericFood: food,
          ),
        );
    final inventory = _MemoryInventory([]);

    final outcome = await containerOf(inventory)
        .read(manualProductSaveControllerProvider.notifier)
        .save(
          result: InventoryReceiptManualProductResult(
            item: plain,
            action: InventoryReceiptManualProductAction.addToInventory,
          ),
          item: plain,
          barcode: null,
          storeName: 'Manual',
        );
    await pumpEventQueue();

    expect(outcome.status, InventoryManualProductSaveStatus.saved);
    final stored = inventory.items.single;
    expect(stored.icon, const ItemIcon.given('milch'));
    expect(stored.genericFood, food);
  });

  test('keeps the Vorrat list and its writer alive until the item '
      'is written', () async {
    final inventory = _MemoryInventory([])..holdAppend = Completer<void>();
    final container = containerOf(inventory);

    // Nothing listens, as on the page that leaves right after the save.
    final saving = saveWith(container);
    await pumpEventQueue();

    expect(inventory.appendCalls, 1);
    expect(container.read(inventoryItemsProvider.exists), isTrue);
    expect(container.read(inventoryItemsControllerProvider.exists), isTrue);

    inventory.holdAppend!.complete();
    final outcome = await saving;
    await pumpEventQueue();

    expect(outcome.status, InventoryManualProductSaveStatus.saved);
    expect(inventory.items.map((stored) => stored.id), [outcome.item!.id]);
  });

  test('applies adjustItem before the only write', () async {
    final inventory = _MemoryInventory([]);
    final outcome = await saveWith(
      containerOf(inventory),
      adjustItem: (built) => built.copyWith(name: 'Adjusted'),
    );
    await pumpEventQueue();

    expect(outcome.item!.name, 'Adjusted');
    expect(inventory.items.single.name, 'Adjusted');
    expect(inventory.appendCalls, 1);
  });

  test('without addToInventory writes no item but shares', () async {
    final inventory = _MemoryInventory([]);
    final barcodes = _RecordingBarcodeCandidates();
    final outcome = await saveWith(
      containerOf(inventory, barcodes: barcodes),
      addToInventory: false,
    );
    await pumpEventQueue();

    expect(outcome.status, InventoryManualProductSaveStatus.saved);
    expect(inventory.items, isEmpty);
    expect(inventory.appendCalls, 0);
    expect(barcodes.recorded, ['4006381333931']);
  });

  test('a rejected Vorrat write fails and shares nothing', () async {
    final inventory = _MemoryInventory([])..appendSucceeds = false;
    final catalog = FakeGlobalFoodItemRepository();
    final barcodes = _RecordingBarcodeCandidates();
    final outcome = await saveWith(
      containerOf(inventory, catalog: catalog, barcodes: barcodes),
    );
    await pumpEventQueue();

    expect(outcome.status, InventoryManualProductSaveStatus.failed);
    expect(inventory.items, isEmpty);
    expect(catalog.appendedItems, isEmpty);
    expect(barcodes.recorded, isEmpty);
  });

  test('a Vorrat in an error state does not hang the save', () async {
    final inventory = _MemoryInventory([])..watchFails = true;
    final outcome = await saveWith(containerOf(inventory))
        .timeout(const Duration(seconds: 5));

    expect(outcome.status, isNot(InventoryManualProductSaveStatus.canceled));
  });

  test('cancels without a write or share when isWanted says no', () async {
    final inventory = _MemoryInventory([]);
    final catalog = FakeGlobalFoodItemRepository();
    final barcodes = _RecordingBarcodeCandidates();
    var asked = 0;
    final outcome = await saveWith(
      containerOf(inventory, catalog: catalog, barcodes: barcodes),
      isWanted: () {
        asked++;
        return false;
      },
    );
    await pumpEventQueue();

    expect(asked, 1);
    expect(outcome.status, InventoryManualProductSaveStatus.canceled);
    expect(inventory.items, isEmpty);
    expect(inventory.appendCalls, 0);
    expect(catalog.appendedItems, isEmpty);
    expect(barcodes.recorded, isEmpty);
  });

  test(
    'keeps the Vorrat alive until a slow catalog write links the item',
    () async {
      final inventory = _MemoryInventory([]);
      final catalog = _GatedCatalog();
      final container = containerOf(inventory, catalog: catalog);

      final outcome = await saveWith(container);
      await pumpEventQueue();
      expect(outcome.status, InventoryManualProductSaveStatus.saved);
      expect(
        isPendingGlobalFoodItemId(inventory.items.single.globalFoodItemId),
        isTrue,
      );

      catalog.gate.complete();
      await pumpEventQueue();

      expect(
        isPendingGlobalFoodItemId(inventory.items.single.globalFoodItemId),
        isFalse,
      );
      // One Vorrat controller lived through the whole link.
      expect(inventory.watches, 1);
    },
  );

  test('remove deletes the item and reports it', () async {
    final inventory = _MemoryInventory([]);
    final container = containerOf(inventory);
    final outcome = await saveWith(container);
    await pumpEventQueue();

    final removed = await container
        .read(manualProductSaveControllerProvider.notifier)
        .remove(outcome.item!.id);

    expect(removed, isTrue);
    expect(inventory.items, isEmpty);
  });

  test('remove returns false for an unknown id', () async {
    final inventory = _MemoryInventory([]);
    final removed = await containerOf(inventory)
        .read(manualProductSaveControllerProvider.notifier)
        .remove('missing');

    expect(removed, isFalse);
  });
}

class _GatedCatalog extends FakeGlobalFoodItemRepository {
  final gate = Completer<void>();

  @override
  Future<bool> appendAll(List<GlobalFoodItem> items) async {
    await gate.future;
    return await super.appendAll(items);
  }
}

class _FailingCatalog extends FakeGlobalFoodItemRepository {
  @override
  Future<bool> appendAll(List<GlobalFoodItem> items) async => false;
}

class _RecordingBarcodeCandidates implements GlobalBarcodeCandidateRepository {
  final recorded = <String>[];

  @override
  Future<List<GlobalBarcodeCandidate>> readCandidates({
    required String barcode,
    int limit = 5,
  }) async => const <GlobalBarcodeCandidate>[];

  @override
  Future<void> recordSelection({
    required String barcode,
    required GlobalFoodItem globalFoodItem,
    required DateTime selectedAt,
  }) async {
    recorded.add(barcode);
  }
}

class _MemoryInventory with InventoryItemWholeListWrites {
  new(this.items);

  List<InventoryItem> items;
  int writes = 0;
  int appendCalls = 0;
  bool appendSucceeds = true;
  bool watchFails = false;

  /// Holds each append open until completed, when set.
  Completer<void>? holdAppend;

  /// How often a Vorrat controller started watching.
  int watches = 0;

  @override
  Stream<List<InventoryItem>> watchAll() async* {
    watches += 1;
    if (watchFails) throw StateError('watch failed');
    yield items;
  }

  @override
  Future<List<InventoryItem>> readAll() async => items;

  @override
  Future<bool> replaceItems(List<InventoryItem> next) async {
    writes++;
    items = next;
    return true;
  }

  @override
  Future<bool> appendAll(List<InventoryItem> next) async {
    appendCalls++;
    await holdAppend?.future;
    if (!appendSucceeds) return false;
    items = [...items, ...next];
    return true;
  }
}
