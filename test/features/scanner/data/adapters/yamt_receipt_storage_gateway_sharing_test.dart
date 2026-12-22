import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/application/'
    'manual_product_catalog_service.dart';
import 'package:yamt/features/inventory/data/'
    'global_barcode_candidate_repository.dart';
import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/global_food_receipt_alias_repository.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/global_barcode_candidate.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/global_food_receipt_alias.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/scanner/data/adapters/yamt_receipt_storage_gateway.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_draft.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';

import '../../../../helpers/inventory_item_whole_list_writes.dart';
import '../../fakes/in_memory_draft_repository.dart';

class _Inventory with InventoryItemWholeListWrites {
  final List<InventoryItem> items = [];
  bool shouldSucceed = true;

  @override
  Future<bool> appendAll(List<InventoryItem> added) async {
    if (!shouldSucceed) return false;
    items.addAll(added);
    return true;
  }

  @override
  Future<List<InventoryItem>> readAll() async => items;

  @override
  Future<bool> replaceItems(List<InventoryItem> next) async {
    items
      ..clear()
      ..addAll(next);
    return true;
  }

  @override
  Stream<List<InventoryItem>> watchAll() => Stream.value(items);
}

class _Aliases implements GlobalFoodReceiptAliasRepository {
  final List<GlobalFoodReceiptAlias> appended = [];

  @override
  Future<bool> appendAll(List<GlobalFoodReceiptAlias> aliases) async {
    appended.addAll(aliases);
    return true;
  }

  @override
  Future<List<GlobalFoodReceiptAlias>> searchCandidates({
    required String normalizedStoreName,
    required String normalizedReceiptName,
    int limit = 5,
  }) async => const [];
}

class _Catalog implements GlobalFoodItemRepository {
  final List<GlobalFoodItem> appended = [];

  @override
  Future<bool> appendAll(List<GlobalFoodItem> items) async {
    appended.addAll(items);
    return true;
  }

  @override
  Future<List<GlobalFoodItem>> searchCandidates({
    String? normalizedName,
    String? normalizedStoreName,
    String? barcode,
    String? foodFingerprint,
    List<String> searchTokens = const <String>[],
    int limit = 20,
  }) async => appended;
}

class _Barcodes implements GlobalBarcodeCandidateRepository {
  final List<({String barcode, String productId})> recorded = [];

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
    recorded.add((barcode: barcode, productId: globalFoodItem.id));
  }
}

void main() {
  const barcode = '4260123456789';
  late _Inventory inventory;
  late _Catalog catalog;
  late _Barcodes barcodes;
  late _Aliases aliases;
  late InMemoryDraftStore drafts;
  late YamtReceiptStorageGateway gateway;

  setUp(() {
    inventory = _Inventory();
    catalog = _Catalog();
    barcodes = _Barcodes();
    aliases = _Aliases();
    drafts = InMemoryDraftStore()
      ..seed(
        ReceiptDraft(
          id: 'draft-1',
          takenAt: DateTime(2026, 12, 17),
          filePaths: const [],
        ),
      );
    gateway = YamtReceiptStorageGateway(
      inventoryItemRepository: inventory,
      catalogService: ManualProductCatalogService(
        globalFoods: catalog,
        barcodeCandidates: barcodes,
      ),
      globalFoodReceiptAliasRepository: aliases,
      draftRepository: drafts,
      now: () => DateTime(2026, 12, 17, 9),
    );
  });

  ScannedReceipt receiptWith(
    ProductCandidate product, {
    String? storeName = 'REWE',
    bool isPrefilled = false,
  }) => ScannedReceipt(
    id: 'receipt-1',
    draftId: 'draft-1',
    storeName: storeName,
    dateTime: DateTime(2026, 12, 17),
    items: [
      ReceiptLineItem(
        id: 'l1',
        rawName: 'BOOSTER MATE MANGO',
        totalPrice: 1.29,
        status: ReceiptItemStatus.confirmed,
        matchedProduct: product,
        isPrefilled: isPrefilled,
      ),
    ],
  );

  Future<void> save(ScannedReceipt receipt) =>
      gateway.saveReceipt(receipt: receipt, items: receipt.items);

  const typed = ProductCandidate(
    id: 'g_typed',
    name: 'Booster Mate-Mango',
    barcode: barcode,
    source: CandidateSource.created,
    requiresPersistence: true,
  );

  test('a plain food line writes no alias', () async {
    const plain = ProductCandidate(
      id: 'p_reis',
      name: 'Reis, roh',
      source: CandidateSource.plainFood,
      iconName: 'reis',
      genericFood: SavedGenericFood(
        id: 'reis_roh',
        unit: InventoryAmountUnit.gram,
        portions: [],
      ),
    );

    await save(receiptWith(plain));
    expect(inventory.items, hasLength(1), reason: 'the line is saved');
    expect(aliases.appended, isEmpty);
    expect(catalog.appended, isEmpty);
    expect(barcodes.recorded, isEmpty);
  });

  test('control: a typed product line writes its alias', () async {
    await save(receiptWith(typed));

    expect(aliases.appended, isNotEmpty);
  });

  test(
    'a pre-filled line that the cook did not touch shares nothing',
    () async {
      final prefilled = typed.copyWith(source: CandidateSource.aliasExact);

      await save(receiptWith(prefilled, isPrefilled: true));

      expect(catalog.appended, isEmpty);
      expect(barcodes.recorded, isEmpty);
      expect(inventory.items, hasLength(1));
      expect((await drafts.load('draft-1'))!.sharedProducts, isEmpty);
    },
  );

  test(
    'a catalog pick records its barcode without a new catalog write',
    () async {
      const picked = ProductCandidate(
        id: 'g_existing',
        name: 'Booster Mate-Mango',
        barcode: barcode,
        source: CandidateSource.manualSearch,
      );

      await save(receiptWith(picked));

      expect(catalog.appended, isEmpty);
      expect(barcodes.recorded, [(barcode: barcode, productId: 'g_existing')]);
      expect(inventory.items.single.globalFoodItemId, 'g_existing');
    },
  );

  test('a retry after a failure records the barcode once and marks the shared '
      'line', () async {
    final receipt = receiptWith(typed);
    inventory.shouldSucceed = false;
    await expectLater(save(receipt), throwsA(isA<Exception>()));

    expect(catalog.appended.map((g) => g.id), ['g_typed']);
    expect(barcodes.recorded, hasLength(1));
    expect((await drafts.load('draft-1'))!.sharedProducts, {'l1': 'g_typed'});

    inventory.shouldSucceed = true;
    await save(receipt);

    expect(catalog.appended, hasLength(1));
    expect(barcodes.recorded, hasLength(1));
    expect(inventory.items, hasLength(1));
  });

  test('a receipt without a store name still shares a typed product with a '
      'barcode', () async {
    await save(receiptWith(typed, storeName: null));

    expect(catalog.appended.map((g) => g.id), ['g_typed']);
    expect(barcodes.recorded, [(barcode: barcode, productId: 'g_typed')]);
    expect(inventory.items.single.globalFoodItemId, 'g_typed');
  });

  ScannedReceipt twoLines(ProductCandidate first, ProductCandidate second) =>
      ScannedReceipt(
        id: 'receipt-1',
        draftId: 'draft-1',
        storeName: 'REWE',
        dateTime: DateTime(2026, 12, 17),
        items: [
          for (final (id, product) in [('l1', first), ('l2', second)])
            ReceiptLineItem(
              id: id,
              rawName: 'BOOSTER MATE MANGO',
              totalPrice: 1.29,
              status: ReceiptItemStatus.confirmed,
              matchedProduct: product,
            ),
        ],
      );

  test('two lines with the same barcoded product: one catalog write, one '
      'barcode record, both lines marked', () async {
    await save(twoLines(typed, typed));

    expect(catalog.appended.map((g) => g.id), ['g_typed']);
    expect(barcodes.recorded, [(barcode: barcode, productId: 'g_typed')]);
    expect((await drafts.load('draft-1'))!.sharedProducts, {
      'l1': 'g_typed',
      'l2': 'g_typed',
    });
    expect(inventory.items.map((i) => i.globalFoodItemId), [
      'g_typed',
      'g_typed',
    ]);
  });

  test('a retry where line A is marked and line B has the same product '
      'records the barcode zero more times', () async {
    await drafts.markProductsShared('draft-1', {'l1': 'g_typed'});

    await save(twoLines(typed, typed));

    expect(catalog.appended, isEmpty);
    expect(barcodes.recorded, isEmpty);
    expect((await drafts.load('draft-1'))!.sharedProducts, {
      'l1': 'g_typed',
      'l2': 'g_typed',
    });
  });

  test('a line marked with P1 whose Vorrat write failed, then P2 picked and '
      'saved again: P2 is shared, marked, and the item points at it', () async {
    inventory.shouldSucceed = false;
    await expectLater(save(receiptWith(typed)), throwsA(isA<Exception>()));
    expect((await drafts.load('draft-1'))!.sharedProducts, {'l1': 'g_typed'});

    inventory.shouldSucceed = true;
    final other = typed.copyWith(
      id: 'g_other',
      name: 'Club Mate',
      barcode: '4029764001807',
    );
    await save(receiptWith(other));

    expect(catalog.appended.map((g) => g.id), ['g_typed', 'g_other']);
    expect(barcodes.recorded.last, (
      barcode: '4029764001807',
      productId: 'g_other',
    ));
    expect((await drafts.load('draft-1'))!.sharedProducts, {'l1': 'g_other'});
    expect(inventory.items.single.globalFoodItemId, 'g_other');
  });
}
