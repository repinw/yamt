import 'package:yamt/features/inventory/application/'
    'manual_product_catalog_service.dart';
import 'package:yamt/features/inventory/data/global_food_receipt_alias_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository_contract.dart';
import 'package:yamt/features/inventory/domain/food_sharing.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/global_food_receipt_alias.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/scanner/data/adapters/receipt_item_builders.dart';
import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';
import 'package:yamt/features/scanner/domain/contracts/receipt_storage_gateway.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';
import 'package:yamt/features/scanner/domain/receipt_item_id.dart';

/// Yamt adapter implementing [ReceiptStorageGateway].
///
/// Converts confirmed scanner items into [InventoryItem]s and saves them
/// via [InventoryItemRepository], while recording OCR aliases via
/// [GlobalFoodReceiptAliasRepository]. What a line's product shares with
/// other users, a catalog product and its barcode, follows [FoodSharing] and
/// is written through [ManualProductCatalogService] before the item.
class YamtReceiptStorageGateway implements ReceiptStorageGateway {
  /// Creates a [YamtReceiptStorageGateway].
  new({
    required this._inventoryItemRepository,
    required this._catalogService,
    required this._globalFoodReceiptAliasRepository,
    required this._draftRepository,
    this._now = DateTime.now,
  });

  final InventoryItemRepository _inventoryItemRepository;
  final ManualProductCatalogService _catalogService;
  final GlobalFoodReceiptAliasRepository _globalFoodReceiptAliasRepository;
  final ReceiptDraftRepository _draftRepository;
  final DateTime Function() _now;

  @override
  Future<void> saveReceipt({
    required ScannedReceipt receipt,
    required List<ReceiptLineItem> items,
  }) async {
    final now = _now();
    final draftId = receipt.draftId;
    if (draftId == null) {
      throw StateError('A receipt is saved from its draft.');
    }
    final draft = await _draftRepository.load(draftId);
    final saved = draft?.savedLineIds ?? const <String>{};
    final aliased = draft?.aliasLineIds ?? const <String>{};
    final shared = {...?draft?.sharedProducts};
    // A product that a save shared once is not shared again, not even for
    // another line: a second vote of the same cook counts again and the
    // rules refuse it with the same time.
    final sharedIds = shared.values.toSet();
    final lines = items
        .where((i) => i.status == ReceiptItemStatus.confirmed)
        .where((i) => !i.isDeposit && !i.isDiscount)
        .toList(growable: false);

    // Each line is written in three steps, its shared product, its Vorrat
    // item and its alias, and each step is marked right after its write. A
    // retry repeats only what is not marked, so it never writes an item again
    // that the cook has since changed or deleted, and records a barcode once.
    // The product comes first: the item points at a catalog product only
    // once the catalog has it. The mark of the product names the product, so
    // a line whose product the cook changed shares the new one.
    Set<String>? inStock;
    for (final line in lines) {
      final sharing = _sharingOf(line);
      final productId = line.matchedProduct?.id;
      if (productId != null &&
          shared[line.id] != productId &&
          (sharedIds.contains(productId) ||
              await _shareProduct(receipt, line, sharing, now))) {
        shared[line.id] = productId;
        sharedIds.add(productId);
        await _draftRepository.markProductsShared(draftId, {
          line.id: productId,
        });
      }
      if (!saved.contains(line.id)) {
        // The item of a line that a kill left written but unmarked is in
        // stock already: it is marked without a second write.
        inStock ??= {
          for (final item in await _inventoryItemRepository.readAllForChange())
            item.id,
        };
        await _saveItem(receipt, line, sharing, now, inStock);
        await _draftRepository.markItemsSaved(draftId, {line.id});
      }
      final alias = _buildAlias(receipt, line, now);
      if (alias != null && !aliased.contains(line.id)) {
        await _persistAlias(alias);
        await _draftRepository.markAliasesSaved(draftId, {line.id});
      }
    }
  }

  @override
  Future<void> removeSavedLines({
    required String draftId,
    required Set<String> lineIds,
  }) async {
    for (final lineId in lineIds) {
      final success = await _inventoryItemRepository.delete(
        receiptItemId(draftId, lineId),
      );
      if (!success) {
        throw Exception('Failed to remove receipt item from inventory.');
      }
    }
  }

  /// What the product of [line] shares, decided like a new Vorrat item
  /// that the cook picked in the product search.
  FoodSharing _sharingOf(ReceiptLineItem line) {
    final product = line.matchedProduct;
    // A candidate that asks for the catalog is a new product, otherwise it
    // is a catalog product that the cook picked, as in the product swap.
    final isNew = product?.requiresPersistence ?? false;
    final isTyped = product?.source == CandidateSource.created;
    return FoodSharing.forNewItem(
      staysPrivate: product?.staysPrivate ?? false,
      requiresGlobalPersistence: isNew,
      picksCatalogProduct: !isNew && !isTyped,
      picksExternalProduct: isNew && !isTyped,
      hasBarcode: _barcodeOf(product) != null,
    );
  }

  /// Writes the catalog product and the barcode record of [line] that
  /// [sharing] asks for, and returns whether it wrote anything. A line that
  /// the cook did not touch, pre-filled from an own alias, adds no new
  /// evidence, as with its alias.
  Future<bool> _shareProduct(
    ScannedReceipt receipt,
    ReceiptLineItem line,
    FoodSharing sharing,
    DateTime now,
  ) async {
    final product = line.matchedProduct;
    final barcode = _barcodeOf(product);
    final recordsBarcode = sharing.barcodeCandidate && barcode != null;
    if (product == null ||
        line.isPrefilled ||
        !(sharing.catalogProduct || recordsBarcode)) {
      return false;
    }
    await _catalogService.share(
      product: buildReceiptGlobalItem(product, receipt.storeName, line, now),
      append: sharing.catalogProduct,
      barcode: recordsBarcode ? barcode : null,
      selectedAt: now,
    );
    return true;
  }

  String? _barcodeOf(ProductCandidate? product) {
    final barcode = product?.barcode?.trim();
    return barcode == null || barcode.isEmpty ? null : barcode;
  }

  Future<void> _saveItem(
    ScannedReceipt receipt,
    ReceiptLineItem line,
    FoodSharing sharing,
    DateTime now,
    Set<String> inStock,
  ) async {
    final itemId = receiptItemId(receipt.draftId!, line.id);
    if (!inStock.contains(itemId)) {
      await _persistInventoryItem(
        buildReceiptInventoryItem(receipt, line, sharing, now, itemId),
      );
    }
  }

  /// The alias that the cook's choice for [line] teaches, or null when there
  /// is none to learn.
  GlobalFoodReceiptAlias? _buildAlias(
    ScannedReceipt receipt,
    ReceiptLineItem line,
    DateTime now,
  ) {
    final storeName = receipt.storeName;
    final product = line.matchedProduct;
    // A line pre-filled from the cook's own exact alias and not picked
    // again is no new evidence: counting it would let one choice
    // reinforce itself. An alias is read by all users, and nothing of a
    // plain food reaches them (#967).
    if (storeName == null ||
        storeName.isEmpty ||
        product == null ||
        product.source == CandidateSource.plainFood ||
        line.isPrefilled) {
      return null;
    }
    return GlobalFoodReceiptAlias.tryCreate(
      storeName: storeName,
      receiptName: line.rawName,
      globalFoodItem: buildReceiptGlobalItem(product, storeName, line, now),
      now: now,
    );
  }

  Future<void> _persistInventoryItem(InventoryItem item) async {
    final success = await _inventoryItemRepository.appendAll([item]);
    if (!success) {
      throw Exception('Failed to save receipt item to inventory.');
    }
  }

  Future<void> _persistAlias(GlobalFoodReceiptAlias alias) async {
    final success = await _globalFoodReceiptAliasRepository.appendAll([alias]);
    if (!success) {
      throw Exception('Failed to save receipt alias.');
    }
  }

  @override
  Future<void> learnAlias({
    required String rawLineText,
    required String productId,
    String? storeName,
  }) async {
    final effectiveStore = storeName ?? '';
    if (effectiveStore.isEmpty || rawLineText.trim().isEmpty) return;

    final now = DateTime.now();
    final alias = GlobalFoodReceiptAlias.tryCreate(
      storeName: effectiveStore,
      receiptName: rawLineText,
      globalFoodItem: GlobalFoodItem.create(
        id: productId,
        name: rawLineText,
        now: now,
      ),
      now: now,
    );
    if (alias != null) {
      await _globalFoodReceiptAliasRepository.appendAll([alias]);
    }
  }
}
