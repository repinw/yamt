import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/inventory/data/global_barcode_candidate_repository.dart';
import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/food_sharing.dart';
import 'package:yamt/features/inventory/domain/global_barcode_candidate.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/inventory/presentation/controllers/manual_product_save_controller.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_manual_product_save_outcome.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../product_search_hub/support/fake_product_search_sources.dart';

const _barcode = '4260123456789';
const _name = 'Booster Mate-Mango';

class _BarcodeRecords implements GlobalBarcodeCandidateRepository {
  final List<({String barcode, String productId})> calls = [];

  @override
  Future<List<GlobalBarcodeCandidate>> readCandidates({
    required String barcode,
    int limit = 5,
  }) async => const [];

  @override
  Future<void> recordSelection({
    required String barcode,
    required GlobalFoodItem globalFoodItem,
    required DateTime selectedAt,
  }) async {
    calls.add((barcode: barcode, productId: globalFoodItem.id));
  }
}

void main() {
  final now = DateTime(2026, 12, 17, 12);

  /// "Erstellen" in the product search: "Booster Mate-Mango", 0.5 l,
  /// 21 kcal / 100 ml, with or without [barcode]; then the last step of the
  /// place (save, eat, plan, fill, cook), which writes through
  /// [ManualProductSaveController.save].
  Future<
    ({
      FakeInventoryItemRepository inventory,
      FakeGlobalFoodItemRepository catalog,
      _BarcodeRecords barcodes,
      InventoryManualProductSaveOutcome outcome,
    })
  >
  create({
    required String? barcode,
    bool addToInventory = true,
    bool Function()? isWanted,
  }) async {
    final inventory = FakeInventoryItemRepository([]);
    final catalog = FakeGlobalFoodItemRepository();
    final barcodes = _BarcodeRecords();
    final container = ProviderContainer(
      overrides: [
        inventoryItemRepositoryProvider.overrideWithValue(inventory),
        globalFoodItemRepositoryProvider.overrideWithValue(catalog),
        globalBarcodeCandidateRepositoryProvider.overrideWithValue(barcodes),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(container.dispose);
    final item = InventoryItem.create(
      id: 'draft',
      name: _name,
      entryDate: now,
      storeName: 'Manual',
      quantity: 1,
      weight: '0.5 l',
      barcode: barcode,
      nutrition: const GlobalFoodNutrition(
        qualityStatus: GlobalFoodNutritionQualityStatus.verified,
        per100Kcal: 21,
      ),
    );
    final outcome = await container
        .read(manualProductSaveControllerProvider.notifier)
        .save(
          result: InventoryReceiptManualProductResult(
            item: item,
            action: InventoryReceiptManualProductAction.addToInventory,
            // The editor hands over the size it shows.
            globalPackageWeight: '0.5 l',
          ),
          item: item,
          barcode: barcode,
          storeName: 'Manual',
          addToInventory: addToInventory,
          isWanted: isWanted,
        );
    await pumpEventQueue();
    return (
      inventory: inventory,
      catalog: catalog,
      barcodes: barcodes,
      outcome: outcome,
    );
  }

  // The Vorrat, the diary eaten at once, the eat page of a meal and the
  // Vorrat selection save through this one entry with the item in the Vorrat;
  // the diary plan saves through it without a Vorrat write.
  for (final place in <(String, bool)>[
    ('in the Vorrat, or eaten at once, or filling a meal row', true),
    ('planned in the diary (no Vorrat write)', false),
  ]) {
    test('K52: $_name with barcode, ${place.$1}: catalog product with my '
        'values, barcode recorded', () async {
      final r = await create(barcode: _barcode, addToInventory: place.$2);

      final shared = r.catalog.appendedItems.where((g) => g.name == _name);
      expect(shared, hasLength(1));
      expect(shared.single.packageWeight, '0.5 l');
      expect(shared.single.nutrition?.per100Kcal, 21);
      expect(r.barcodes.calls, [
        (barcode: _barcode, productId: shared.single.id),
      ]);
    });

    test('K52: $_name without barcode, ${place.$1}: private, no catalog '
        'product, no barcode record', () async {
      final r = await create(barcode: null, addToInventory: place.$2);

      expect(r.catalog.appendedItems, isEmpty);
      expect(r.barcodes.calls, isEmpty);
    });
  }

  test('K52: with barcode the Vorrat item ends up pointing at the catalog '
      'product', () async {
    final r = await create(barcode: _barcode);

    final shared = r.catalog.appendedItems.single;
    expect(r.inventory.items.single.globalFoodItemId, shared.id);
  });

  test('K52: leaving before the last step writes nothing', () async {
    final r = await create(barcode: _barcode, isWanted: () => false);

    expect(r.outcome.status, InventoryManualProductSaveStatus.canceled);
    expect(r.inventory.items, isEmpty);
    expect(r.catalog.appendedItems, isEmpty);
    expect(r.barcodes.calls, isEmpty);
  });

  group('K52: "Produkt wechseln" on a Vorrat item', () {
    FoodSharing swapTyped({required bool hasBarcode}) => FoodSharing.forSwap(
      staysPrivate: false,
      requiresGlobalPersistence: true,
      picksCatalogProduct: false,
      picksExternalProduct: false,
      hasBarcode: hasBarcode,
    );

    test('with barcode: catalog product and barcode record', () {
      final sharing = swapTyped(hasBarcode: true);
      expect(sharing.catalogProduct, isTrue);
      expect(sharing.barcodeCandidate, isTrue);
    });

    test('without barcode: private', () {
      final sharing = swapTyped(hasBarcode: false);
      expect(sharing.catalogProduct, isFalse);
      expect(sharing.barcodeCandidate, isFalse);
    });
  });
}
