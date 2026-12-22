// Harness of B11 to B14: the real receipt save over in-memory stores for the
// Vorrat, the catalog, the aliases and the barcode records. The "scan" of a
// barcode is the lookup of the product search, over the same barcode records.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart' show addTearDown;
import 'package:yamt/features/inventory/data/global_barcode_candidate_repository.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/global_barcode_candidate.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/product_search_hub/application/product_search_service.dart';
import 'package:yamt/features/product_search_hub/domain/product_search_barcode_lookup_candidate.dart';
import 'package:yamt/features/scanner/data/adapters/yamt_receipt_manual_product_picker.dart';
import 'package:yamt/features/scanner/data/receipt_gateway_providers.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';

import 'gateway_harness.dart';

/// The barcode of the example product of the criteria.
const exampleBarcode = '4260123456789';

/// The printed line of the example.
const printedLine = 'BOOSTER MATE MANGO';

/// The name the cook types in "Erstellen".
const exampleName = 'Booster Mate-Mango';

const _nutrition21 = GlobalFoodNutrition(
  qualityStatus: GlobalFoodNutritionQualityStatus.verified,
  per100Kcal: 21,
);

/// Barcode records shared by all users, like the Firestore collection.
class InMemoryBarcodeStore implements GlobalBarcodeCandidateRepository {
  /// Every `recordSelection` call, in order: barcode and product id.
  final List<({String barcode, String productId})> calls = [];

  final Map<String, GlobalBarcodeCandidate> _byKey = {};

  /// Product ids recorded for [barcode], one entry per call.
  List<String> recordedFor(String barcode) => [
    for (final c in calls)
      if (c.barcode == barcode) c.productId,
  ];

  @override
  Future<List<GlobalBarcodeCandidate>> readCandidates({
    required String barcode,
    int limit = 5,
  }) async => _byKey.values.where((c) => c.barcode == barcode).toList();

  @override
  Future<void> recordSelection({
    required String barcode,
    required GlobalFoodItem globalFoodItem,
    required DateTime selectedAt,
  }) async {
    calls.add((barcode: barcode, productId: globalFoodItem.id));
    final id = buildGlobalBarcodeCandidateId(
      barcode: barcode,
      globalFoodItemId: globalFoodItem.id,
    );
    _byKey[id] = GlobalBarcodeCandidate(
      id: id,
      barcode: barcode,
      globalFoodItemId: globalFoodItem.id,
      selectionCount: 1,
      uniqueUserCount: 1,
      completenessScore: 0,
      globalFoodItem: globalFoodItem,
      createdAt: selectedAt,
      updatedAt: selectedAt,
    );
  }
}

class _NoServerSearch implements OffProductSearchRepository {
  @override
  Future<List<OffProductSearchResult>> search({
    required String query,
    String? store,
    String? brand,
    String? weight,
    int limit = 15,
    bool isReceiptLine = false,
    String? readableName,
  }) async => const [];

  @override
  Future<
    ({List<OffProductSearchResult> products, List<GenericFood> genericFoods})
  >
  searchWithGenericFoods({
    required String query,
    required GenericFoodOrder order,
    String? store,
    String? brand,
    String? weight,
    int limit = 15,
  }) async => (
    products: await search(
      query: query,
      store: store,
      brand: brand,
      weight: weight,
      limit: limit,
    ),
    genericFoods: const <GenericFood>[],
  );

  @override
  Future<List<OffProductSearchResult>> lookupCandidatesByBarcode({
    required String barcode,
  }) async => const [];
}

/// The product search of one signed-in user over the shared barcode records.
/// The search server knows no barcode.
ProductSearchService searchOf(InMemoryBarcodeStore barcodes, String uid) =>
    ProductSearchService(
      offRepository: _NoServerSearch(),
      barcodeCandidateRepository: barcodes,
      currentUserId: uid,
    );

/// What a scan of [barcode] answers for [uid].
Future<List<InventoryBarcodeLookupCandidate>> scan(
  InMemoryBarcodeStore barcodes,
  String barcode, {
  String uid = 'u1',
}) => searchOf(barcodes, uid).resolveBarcodeCandidates(barcode: barcode);

/// A product the cook typed in "Erstellen" (0.5 l, 21 kcal / 100 ml), as the
/// product search hands it to the review, through the public mapping of its
/// result. [persist] is what the hub result says about sharing.
ProductCandidate typedProduct({
  String? barcode,
  bool persist = true,
  bool aiEstimated = false,
  String? catalogId,
}) {
  final item = InventoryItem.create(
    id: 'picker_1',
    name: exampleName,
    entryDate: DateTime(2026, 12, 17),
    storeName: 'REWE',
    quantity: 1,
    weight: '0.5 l',
    barcode: barcode,
    nutrition: _nutrition21,
    aiEstimated: aiEstimated,
  );
  return YamtReceiptManualProductPicker.mapResultToCandidate(
    InventoryReceiptManualProductResult(
      item: item,
      action: InventoryReceiptManualProductAction.addToInventory,
      selectedGlobalFoodItemId: catalogId,
      requiresGlobalPersistence: persist,
    ),
  );
}

/// A hit of the search server, as the review lists it.
ProductCandidate serverHit() => const ProductCandidate(
  id: 'off-$exampleBarcode',
  name: exampleName,
  barcode: exampleBarcode,
  packageSize: '0.5 l',
  requiresPersistence: true,
  nutrition: _nutrition21,
);

/// The receipt of the example: one line, "BOOSTER MATE MANGO" at REWE.
ScannedReceipt exampleReceipt(
  String draftId,
  ProductCandidate? product, {
  ReceiptItemStatus status = ReceiptItemStatus.confirmed,
}) => ScannedReceipt(
  id: 'receipt-share',
  draftId: draftId,
  storeName: 'REWE',
  dateTime: DateTime(2026, 12, 17),
  items: [
    ReceiptLineItem(
      id: 'l1',
      rawName: printedLine,
      totalPrice: 1.29,
      status: status,
      matchedProduct: product,
    ),
  ],
);

/// [SaveRig] plus the barcode records.
class ShareRig {
  final SaveRig save = SaveRig();
  final InMemoryBarcodeStore barcodes = InMemoryBarcodeStore();
  bool _started = false;

  Map<String, GlobalFoodItem> get catalog => save.catalog.stored;

  /// Catalog products named [name].
  List<GlobalFoodItem> catalogNamed(String name) =>
      catalog.values.where((g) => g.name == name).toList();

  /// Saves the example receipt with [product] on its line. Returns whether
  /// the save threw.
  Future<bool> saveWith(
    ProductCandidate? product, {
    ReceiptItemStatus status = ReceiptItemStatus.confirmed,
  }) async {
    if (!_started) {
      _started = true;
      await save.start(
        receiptOf: (id) => exampleReceipt(id, product, status: status),
      );
    }
    return await again();
  }

  /// Saves the same receipt once more, like the retry after a failed save.
  Future<bool> again() async {
    final container = ProviderContainer(
      overrides: [
        ...save.overrides,
        globalBarcodeCandidateRepositoryProvider.overrideWithValue(barcodes),
      ],
    );
    addTearDown(container.dispose);
    try {
      await container
          .read(receiptStorageGatewayProvider)
          .saveReceipt(receipt: save.receipt, items: save.receipt.savableItems);
      return false;
    } on Object {
      return true;
    }
  }
}
