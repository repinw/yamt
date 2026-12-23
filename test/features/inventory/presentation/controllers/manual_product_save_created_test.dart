// K61 (#940): "Erstellen" writes a product with a barcode to the shared
// catalog at once (`shareCreated`); the later save writes no second entry,
// every barcode assignment names the one id, and a failed first write is made
// good by the save.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/inventory/data/'
    'global_barcode_candidate_repository.dart';
import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/global_barcode_candidate.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'manual_product_save_controller.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'inventory_manual_product_save_outcome.dart';

import '../../../../helpers/inventory_item_whole_list_writes.dart';
import '../../../product_search_hub/acceptance/search_hub_scenario.dart';
import '../../../product_search_hub/support/fake_product_search_sources.dart';

const _code = '4012345678901';
final DateTime _now = DateTime(2026, 12, 23, 12);

InventoryItem _food({String name = 'Testdrink', String? barcode = _code}) =>
    InventoryItem.create(
      id: 'draft',
      name: name,
      entryDate: _now,
      storeName: 'Manual',
      quantity: 1,
      barcode: barcode,
    );

InventoryReceiptManualProductResult _typed(InventoryItem item) =>
    InventoryReceiptManualProductResult(
      item: item,
      action: InventoryReceiptManualProductAction.eatNow,
    );

InventoryReceiptManualProductResult _completedHit() =>
    InventoryReceiptManualProductResult(
      item: _food(name: 'Energydrink'),
      action: InventoryReceiptManualProductAction.eatNow,
      selectedProduct: hit('Energydrink', brand: 'Bullo', code: _code),
    );

class _Catalog extends FakeGlobalFoodItemRepository {
  new({this.failFirst = false});

  /// Whether the first write is refused.
  bool failFirst;

  /// How often a write was tried.
  int tries = 0;

  @override
  Future<bool> appendAll(List<GlobalFoodItem> items) async {
    tries++;
    if (failFirst && tries == 1) return false;
    return await super.appendAll(items);
  }
}

class _Barcodes implements GlobalBarcodeCandidateRepository {
  final recorded = <({String barcode, String productId})>[];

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
    recorded.add((barcode: barcode, productId: globalFoodItem.id));
  }
}

class _Vorrat with InventoryItemWholeListWrites {
  List<InventoryItem> items = [];

  @override
  Stream<List<InventoryItem>> watchAll() async* {
    yield items;
  }

  @override
  Future<List<InventoryItem>> readAll() async => items;

  @override
  Future<bool> replaceItems(List<InventoryItem> next) async {
    items = next;
    return true;
  }

  @override
  Future<bool> appendAll(List<InventoryItem> next) async {
    items = [...items, ...next];
    return true;
  }
}

typedef _World = ({
  ProviderContainer container,
  _Catalog catalog,
  _Barcodes barcodes,
  _Vorrat vorrat,
});

_World _world({bool failFirst = false}) {
  final catalog = _Catalog(failFirst: failFirst);
  final barcodes = _Barcodes();
  final vorrat = _Vorrat();
  final container = ProviderContainer(
    overrides: [
      inventoryItemRepositoryProvider.overrideWithValue(vorrat),
      clockProvider.overrideWithValue(() => _now),
      globalFoodItemRepositoryProvider.overrideWithValue(catalog),
      globalBarcodeCandidateRepositoryProvider.overrideWithValue(barcodes),
    ],
  );
  addTearDown(container.dispose);
  return (
    container: container,
    catalog: catalog,
    barcodes: barcodes,
    vorrat: vorrat,
  );
}

ManualProductSaveController _controller(_World world) =>
    world.container.read(manualProductSaveControllerProvider.notifier);

Future<void> _enter(
  _World world,
  InventoryReceiptManualProductResult result, {
  bool addToInventory = true,
}) async {
  final outcome = await _controller(world).save(
    result: result,
    item: result.item,
    barcode: result.item.normalizedBarcode,
    storeName: 'Manual',
    addToInventory: addToInventory,
  );
  expect(outcome.status, InventoryManualProductSaveStatus.saved);
  await pumpEventQueue();
}

void main() {
  group('K61 one entry and one id', () {
    test('created, then created again, then entered: one catalog entry, '
        'every assignment has its id, the Vorrat item points at it', () async {
      final world = _world();
      final result = _typed(_food());

      _controller(world).shareCreated(result);
      await pumpEventQueue();
      expect(world.catalog.appendedItems, hasLength(1), reason: 'at once');
      _controller(world).shareCreated(result);
      await pumpEventQueue();
      await _enter(world, result);

      expect(world.catalog.appendedItems, hasLength(1), reason: 'still one');
      final id = world.catalog.appendedItems.single.id;
      expect(world.catalog.appendedItems.single.barcode, _code);
      expect(
        world.barcodes.recorded,
        hasLength(1),
        reason: 'one vote for the barcode',
      );
      for (final assignment in world.barcodes.recorded) {
        expect(assignment, (barcode: _code, productId: id));
      }
      expect(world.vorrat.items.single.globalFoodItemId, id);
    });

    test(
      'a plan (no Vorrat write) after "Erstellen" leaves one entry too',
      () async {
        final world = _world();
        final result = _typed(_food());

        _controller(world).shareCreated(result);
        await _enter(world, result, addToInventory: false);

        expect(world.catalog.appendedItems, hasLength(1));
        expect(world.vorrat.items, isEmpty);
        final id = world.catalog.appendedItems.single.id;
        expect(world.barcodes.recorded, [(barcode: _code, productId: id)]);
      },
    );

    test('a completed hit: created twice and entered keeps its id and one '
        'entry', () async {
      final world = _world();
      final result = _completedHit();

      _controller(world).shareCreated(result);
      await pumpEventQueue();
      final idAtOnce = world.catalog.appendedItems.single.id;
      _controller(world).shareCreated(result);
      await _enter(world, result);

      expect(world.catalog.appendedItems, hasLength(1));
      expect(world.catalog.appendedItems.single.id, idAtOnce);
      expect(world.barcodes.recorded, [(barcode: _code, productId: idAtOnce)]);
    });
  });

  group('K61 the first write fails', () {
    test('"Erstellen" writes nothing, entering writes it once, and the '
        'Vorrat item points at it', () async {
      final world = _world(failFirst: true);
      final result = _typed(_food());

      _controller(world).shareCreated(result);
      await pumpEventQueue();
      expect(world.catalog.appendedItems, isEmpty, reason: 'write refused');
      expect(world.barcodes.recorded, isEmpty);

      await _enter(world, result);

      expect(world.catalog.appendedItems, hasLength(1), reason: 'written once');
      final id = world.catalog.appendedItems.single.id;
      expect(world.vorrat.items.single.globalFoodItemId, id);
      expect(world.barcodes.recorded, [(barcode: _code, productId: id)]);
    });
  });

  group('K61 without a barcode nothing is shared', () {
    test('"Erstellen" of a food without a barcode writes nothing', () async {
      final world = _world();

      _controller(world).shareCreated(_typed(_food(barcode: null)));
      await pumpEventQueue();

      expect(world.catalog.appendedItems, isEmpty);
      expect(world.barcodes.recorded, isEmpty);
    });
  });
}
