import 'package:yamt/features/inventory/data/global_food_item_repository_contract.dart';
import 'package:yamt/features/inventory/data/global_food_receipt_alias_repository_contract.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository_contract.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/global_food_receipt_alias.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_unit_aliases.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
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
/// [GlobalFoodReceiptAliasRepository].
class YamtReceiptStorageGateway implements ReceiptStorageGateway {
  /// Creates a [YamtReceiptStorageGateway].
  new({
    required this._inventoryItemRepository,
    required this._globalFoodItemRepository,
    required this._globalFoodReceiptAliasRepository,
    required this._draftRepository,
    this._now = DateTime.now,
  });

  final InventoryItemRepository _inventoryItemRepository;
  final GlobalFoodItemRepository _globalFoodItemRepository;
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
    final lines = items
        .where((i) => i.status == ReceiptItemStatus.confirmed)
        .where((i) => !i.isDeposit && !i.isDiscount)
        .toList(growable: false);

    // Each line is written in two steps, the Vorrat item and the alias, and
    // each step is marked right after its write. A retry repeats only what
    // is not marked, so it never writes an item again that the cook has
    // since changed or deleted.
    Set<String>? inStock;
    for (final line in lines) {
      if (!saved.contains(line.id)) {
        // The item of a line that a kill left written but unmarked is in
        // stock already: it is marked without a second write.
        inStock ??= {
          for (final item in await _inventoryItemRepository.readAllForChange())
            item.id,
        };
        await _saveItem(receipt, line, now, inStock);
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

  Future<void> _saveItem(
    ScannedReceipt receipt,
    ReceiptLineItem line,
    DateTime now,
    Set<String> inStock,
  ) async {
    final storeName = receipt.storeName;
    final product = line.matchedProduct;
    if (storeName != null &&
        storeName.isNotEmpty &&
        product != null &&
        product.requiresPersistence) {
      await _persistGlobalItem(_buildGlobalItem(product, storeName, line, now));
    }
    final itemId = receiptItemId(receipt.draftId!, line.id);
    if (!inStock.contains(itemId)) {
      await _persistInventoryItem(
        _buildInventoryItem(receipt, line, now, itemId),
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
    // reinforce itself.
    if (storeName == null ||
        storeName.isEmpty ||
        product == null ||
        line.isPrefilled) {
      return null;
    }
    return GlobalFoodReceiptAlias.tryCreate(
      storeName: storeName,
      receiptName: line.rawName,
      globalFoodItem: _buildGlobalItem(product, storeName, line, now),
      now: now,
    );
  }

  InventoryItem _buildInventoryItem(
    ScannedReceipt receipt,
    ReceiptLineItem item,
    DateTime now,
    String id,
  ) {
    final product = item.matchedProduct;
    final amount = _resolveInventoryAmount(item, product?.packageSize);
    final unitPrice =
        item.unitPrice ??
        (item.quantity > 0
            ? (item.totalPrice / item.quantity)
            : item.totalPrice);

    return InventoryItem.create(
      id: id,
      name: item.displayName,
      storeName: receipt.storeName ?? '',
      // When the item was added; the receipt's own date stays in
      // receiptDate, so the Vorrat sorts a late scan as new.
      entryDate: now,
      quantity: amount.quantity,
      initialQuantity: amount.quantity,
      unitPrice: unitPrice,
      currencyCode: receipt.currency,
      weight: amount.weight,
      barcode: product?.barcode,
      brand: product?.brand,
      category: product?.category,
      imageUrl: product?.imageUrl,
      nutrition: product?.nutrition,
      servingSize: product?.servingSize,
      servingQuantity: product?.servingQuantity,
      servingQuantityUnit: product?.servingQuantityUnit,
      ocrName: item.rawName,
      receiptId: receipt.id,
      receiptDate: receipt.dateTime,
      globalFoodItemId: product?.id,
    ).withDerivedAmount(weight: amount.weight, quantity: amount.quantity);
  }

  GlobalFoodItem _buildGlobalItem(
    ProductCandidate product,
    String storeName,
    ReceiptLineItem item,
    DateTime now,
  ) {
    return GlobalFoodItem.create(
      id: product.id,
      name: product.name,
      now: now,
      brand: product.brand,
      category: product.category,
      storeName: storeName,
      barcode: product.barcode,
      imageUrl: product.imageUrl,
      packageWeight: _firstNonEmpty(item.packageWeight, product.packageSize),
      nutrition: product.nutrition,
      servingSize: product.servingSize,
      servingQuantity: product.servingQuantity,
      servingQuantityUnit: product.servingQuantityUnit,
    );
  }

  Future<void> _persistGlobalItem(GlobalFoodItem item) async {
    final success = await _globalFoodItemRepository.appendAll([item]);
    if (!success) {
      throw Exception('Failed to save receipt product to global catalog.');
    }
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

  ({int quantity, String? weight}) _resolveInventoryAmount(
    ReceiptLineItem item,
    String? productPackageSize,
  ) {
    final unit = item.unit?.trim();
    final conversion = resolveInventoryAmountUnitAlias(unit);
    if (conversion != null && conversion.base != InventoryAmountUnit.piece) {
      return (quantity: 1, weight: '${item.quantity}$unit');
    }

    return (
      quantity: item.quantity.toInt().clamp(1, 9999),
      weight: _firstNonEmpty(item.packageWeight, productPackageSize),
    );
  }

  String? _firstNonEmpty(String? primary, String? fallback) {
    final primaryValue = primary?.trim();
    if (primaryValue != null && primaryValue.isNotEmpty) return primaryValue;
    final fallbackValue = fallback?.trim();
    return fallbackValue == null || fallbackValue.isEmpty
        ? null
        : fallbackValue;
  }
}
