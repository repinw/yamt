import 'package:collection/collection.dart';
import 'package:meta/meta.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/utils/currency_format.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/inventory/domain/inventory_item_product_snapshot.dart';

export 'package:yamt/features/inventory/domain/inventory_amount_parser.dart'
    show
        InventoryAmountUnit,
        InventoryAmountUnitCode,
        formatInventoryAmountValue,
        inventoryAmountAllowsFractionalInput,
        inventoryAmountToDisplayValue,
        inventoryPieceAmountScale,
        parseInventoryAmountInput;

/// Defines inventory item origin.
enum InventoryItemOrigin {
  /// Standard.
  standard,

  /// Manual add.
  manualAdd,
}

/// The pending global food item id prefix.
const pendingGlobalFoodItemIdPrefix = 'pending-';

/// Build pending global food item id.
String buildPendingGlobalFoodItemId(String resolvedFoodFingerprint) {
  return '$pendingGlobalFoodItemIdPrefix$resolvedFoodFingerprint';
}

/// Is pending global food item id.
bool isPendingGlobalFoodItemId(String? value) {
  final normalized = _normalizeGlobalFoodItemId(value);
  if (normalized == null) {
    return false;
  }
  return normalized.startsWith(pendingGlobalFoodItemIdPrefix);
}

/// Defines inventory item.
@immutable
class InventoryItem {
  /// The inventory item.
  const new({
    required this.id,
    required this.globalFoodItemId,
    required this.productSnapshot,
    required this.entryDate,
    required this.storeName,
    required this.quantity,
    this.initialQuantity = 1,
    this.unitPrice = 0.0,
    this.currencyCode,
    this.weight,
    this.initialAmount = 0,
    this.currentAmount = 0,
    this.amountScale = 1,
    this.amountUnit,
    this.discounts = const <String, double>{},
    this.receiptId,
    this.receiptDate,
    this.language,
    this.ocrName,
    this.lastConsumedAt,
    this.isDeposit = false,
    this.isDiscount = false,
    this.origin = InventoryItemOrigin.standard,
    this.aiEstimated = false,
    this.neverStocked = false,
  });

  /// Creates a [InventoryItem] for create.
  factory create({
    required String id,
    required String name,
    required DateTime entryDate,
    required String storeName,
    required int quantity,
    int initialQuantity = 1,
    double unitPrice = 0.0,
    String? currencyCode,
    String? weight,
    int initialAmount = 0,
    int currentAmount = 0,
    int amountScale = 1,
    InventoryAmountUnit? amountUnit,
    String? barcode,
    String? foodFingerprint,
    String? brand,
    String? category,
    String? imageUrl,
    String? servingSize,
    double? servingQuantity,
    String? servingQuantityUnit,
    GlobalFoodNutrition? nutrition,
    Map<String, double> discounts = const <String, double>{},
    String? receiptId,
    DateTime? receiptDate,
    String? language,
    String? ocrName,
    DateTime? lastConsumedAt,
    bool isDeposit = false,
    bool isDiscount = false,
    InventoryItemOrigin origin = InventoryItemOrigin.standard,
    bool aiEstimated = false,
    String? globalFoodItemId,
  }) {
    final productSnapshot = InventoryItemProductSnapshot(
      name: name,
      brand: brand,
      category: category,
      barcode: barcode,
      imageUrl: imageUrl,
      foodFingerprint: foodFingerprint,
      servingSize: servingSize,
      servingQuantity: servingQuantity,
      servingQuantityUnit: servingQuantityUnit,
      nutrition: nutrition,
    );

    return InventoryItem(
      id: id,
      globalFoodItemId: _resolveGlobalFoodItemId(
        globalFoodItemId: globalFoodItemId,
        productSnapshot: productSnapshot,
      ),
      productSnapshot: productSnapshot,
      entryDate: entryDate,
      storeName: storeName,
      quantity: quantity,
      initialQuantity: initialQuantity,
      unitPrice: unitPrice,
      currencyCode: _normalizeCurrencyCodeValue(currencyCode),
      weight: _normalizeWeightText(weight),
      initialAmount: initialAmount,
      currentAmount: currentAmount,
      amountScale: amountScale,
      amountUnit: amountUnit,
      discounts: discounts,
      receiptId: receiptId,
      receiptDate: receiptDate,
      language: language,
      ocrName: _normalizeOcrName(ocrName),
      lastConsumedAt: lastConsumedAt,
      isDeposit: isDeposit,
      isDiscount: isDiscount,
      origin: origin,
      aiEstimated: aiEstimated,
    );
  }

  /// Creates a [InventoryItem] for from json.
  factory fromJson(Map<String, dynamic> json) {
    final productSnapshot = InventoryItemProductSnapshot.fromJson(
      _readMap(json['product_snapshot']),
    );
    final amountUnit = _readAmountUnit(json['amount_unit']);
    final amountData = _resolvePersistedAmountData(
      amountUnit: amountUnit,
      storedInitialAmount: _readInt(json['initial_amount']) ?? 0,
      storedCurrentAmount: _readInt(json['current_amount']) ?? 0,
      storedAmountScale: _readInt(json['amount_scale']),
    );

    return InventoryItem(
      id: _readTrimmedString(json['id']) ?? '',
      globalFoodItemId: _resolveGlobalFoodItemId(
        globalFoodItemId: _readTrimmedString(json['global_food_item_id']),
        productSnapshot: productSnapshot,
      ),
      productSnapshot: productSnapshot,
      entryDate: _readDateTime(json['entry_date']) ?? DateTime.now(),
      storeName: _readTrimmedString(json['store_name']) ?? '',
      quantity: _readInt(json['quantity']) ?? 0,
      initialQuantity: _readInt(json['initial_quantity']) ?? 1,
      unitPrice: _readDouble(json['unit_price']) ?? 0.0,
      currencyCode: _normalizeCurrencyCodeValue(json['currency_code']),
      weight: _normalizeWeightText(json['weight']),
      initialAmount: amountData.initialAmount,
      currentAmount: amountData.currentAmount,
      amountScale: amountData.amountScale,
      amountUnit: amountUnit,
      discounts: _readDiscounts(json['discounts']),
      receiptId: _readTrimmedString(json['receipt_id']),
      receiptDate: _readDateTime(json['receipt_date']),
      language: _readTrimmedString(json['language']),
      ocrName: _readTrimmedString(json['ocr_name']),
      lastConsumedAt: _readDateTime(json['last_consumed_at']),
      isDeposit: _readBool(json['is_deposit']) ?? false,
      isDiscount: _readBool(json['is_discount']) ?? false,
      origin: _readInventoryItemOrigin(json['origin']),
      // Items from before #701 are no AI estimates.
      aiEstimated: _readBool(json['ai_estimated']) ?? false,
      neverStocked: _requiredBool(json['never_stocked'], 'never_stocked'),
    );
  }

  static ({int initialAmount, int currentAmount, int amountScale})
  _resolvePersistedAmountData({
    required InventoryAmountUnit? amountUnit,
    required int storedInitialAmount,
    required int storedCurrentAmount,
    required int? storedAmountScale,
  }) {
    if (amountUnit == InventoryAmountUnit.piece) {
      final scale = storedAmountScale ?? inventoryPieceAmountScale;
      if (storedAmountScale == null) {
        return (
          initialAmount: storedInitialAmount * inventoryPieceAmountScale,
          currentAmount: storedCurrentAmount * inventoryPieceAmountScale,
          amountScale: scale,
        );
      }
      return (
        initialAmount: storedInitialAmount,
        currentAmount: storedCurrentAmount,
        amountScale: scale < 1 ? inventoryPieceAmountScale : scale,
      );
    }

    final scale = storedAmountScale ?? 1;
    return (
      initialAmount: storedInitialAmount,
      currentAmount: storedCurrentAmount,
      amountScale: scale < 1 ? 1 : scale,
    );
  }

  /// The id.
  final String id;

  /// The global food item id.
  final String globalFoodItemId;

  /// The product snapshot.
  final InventoryItemProductSnapshot productSnapshot;

  /// The drawn icon of the food; null when it was never asked.
  ItemIcon? get icon => productSnapshot.icon;

  /// What the item keeps of its plain food; null for every other food
  /// (#967).
  SavedGenericFood? get genericFood => productSnapshot.genericFood;

  /// The plain food again, from what the item stores, so it can be taken
  /// without asking the server; null for every other food.
  GenericFood? get asGenericFood =>
      switch ((genericFood, icon?.name, nutrition)) {
        (final saved?, final iconName?, final values?) => GenericFood(
          id: saved.id,
          name: name,
          note: null,
          icon: iconName,
          unit: saved.unit,
          nutrition: values,
          portions: saved.portions,
        ),
        _ => null,
      };

  /// The entry date.
  final DateTime entryDate;

  /// The store name.
  final String storeName;

  /// The quantity.
  final int quantity;

  /// The initial quantity.
  final int initialQuantity;

  /// The unit price.
  final double unitPrice;

  /// The currency code.
  final String? currencyCode;

  /// The weight.
  final String? weight;

  /// The initial amount.
  final int initialAmount;

  /// The current amount.
  final int currentAmount;

  /// Internal amount storage scale.
  final int amountScale;

  /// The amount unit.
  final InventoryAmountUnit? amountUnit;

  /// The discounts.
  final Map<String, double> discounts;

  /// The receipt id.
  final String? receiptId;

  /// The receipt date.
  final DateTime? receiptDate;

  /// The language.
  final String? language;

  /// The ocr name.
  final String? ocrName;

  /// The last consumed at.
  final DateTime? lastConsumedAt;

  /// Whether deposit.
  final bool isDeposit;

  /// Whether discount.
  final bool isDiscount;

  /// The origin.
  final InventoryItemOrigin origin;

  /// Whether the AI estimated this food, such as a meal from a photo.
  final bool aiEstimated;

  /// Whether the item never was stock: it was made only to eat it at once
  /// into the diary, and its zero row stays. A plaster so that such a row is
  /// neither a used-up food to suggest nor a reason to ask about the Vorrat
  /// running low (K77, inventory K6); `inventoryReplenishment` skips it.
  final bool neverStocked;

  /// Whether the food is the user's own and never reaches anything that
  /// other users read: the shared catalog, the barcode candidates, and the
  /// shared serving suggestions (#655, #701): an AI estimate or a plain food
  /// (#967). `FoodSharing` builds on it for the catalog and the barcodes; the
  /// serving suggestions ask it directly.
  bool get staysPrivate => aiEstimated || genericFood != null;

  /// To json.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'global_food_item_id': globalFoodItemId,
      'product_snapshot': productSnapshot.toJson(),
      'entry_date': entryDate.toIso8601String(),
      'store_name': storeName,
      'quantity': quantity,
      'initial_quantity': initialQuantity,
      'unit_price': unitPrice,
      'currency_code': currencyCode,
      'weight': weight,
      'initial_amount': initialAmount,
      'current_amount': currentAmount,
      'amount_scale': amountScale,
      'amount_unit': amountUnit?.code,
      'discounts': discounts,
      'receipt_id': receiptId,
      'receipt_date': receiptDate?.toIso8601String(),
      'language': language,
      'ocr_name': ocrName,
      'last_consumed_at': lastConsumedAt?.toIso8601String(),
      'is_deposit': isDeposit,
      'is_discount': isDiscount,
      'origin': origin.name,
      'ai_estimated': aiEstimated,
      'never_stocked': neverStocked,
    };
  }

  /// Copy with.
  InventoryItem copyWith({
    String? id,
    String? globalFoodItemId,
    InventoryItemProductSnapshot? productSnapshot,
    String? name,
    Object? brand = _keepValue,
    Object? category = _keepValue,
    Object? barcode = _keepValue,
    Object? imageUrl = _keepValue,
    Object? foodFingerprint = _keepValue,
    Object? servingSize = _keepValue,
    Object? servingQuantity = _keepValue,
    Object? servingQuantityUnit = _keepValue,
    Object? nutrition = _keepValue,
    DateTime? entryDate,
    String? storeName,
    int? quantity,
    int? initialQuantity,
    double? unitPrice,
    Object? currencyCode = _keepValue,
    Object? weight = _keepValue,
    int? initialAmount,
    int? currentAmount,
    int? amountScale,
    Object? amountUnit = _keepValue,
    Map<String, double>? discounts,
    Object? receiptId = _keepValue,
    Object? receiptDate = _keepValue,
    Object? language = _keepValue,
    Object? ocrName = _keepValue,
    Object? lastConsumedAt = _keepValue,
    bool? isDeposit,
    bool? isDiscount,
    InventoryItemOrigin? origin,
    bool? aiEstimated,
    bool? neverStocked,
  }) {
    final nextProductSnapshot = (productSnapshot ?? this.productSnapshot)
        .copyWith(
          name: name,
          brand: brand,
          category: category,
          barcode: barcode,
          imageUrl: imageUrl,
          foodFingerprint: foodFingerprint,
          servingSize: servingSize,
          servingQuantity: servingQuantity,
          servingQuantityUnit: servingQuantityUnit,
          nutrition: nutrition,
        );

    return InventoryItem(
      id: id ?? this.id,
      globalFoodItemId: globalFoodItemId ?? this.globalFoodItemId,
      productSnapshot: nextProductSnapshot,
      entryDate: entryDate ?? this.entryDate,
      storeName: storeName ?? this.storeName,
      quantity: quantity ?? this.quantity,
      initialQuantity: initialQuantity ?? this.initialQuantity,
      unitPrice: unitPrice ?? this.unitPrice,
      currencyCode: currencyCode == _keepValue
          ? this.currencyCode
          : _normalizeCurrencyCodeValue(currencyCode),
      weight: weight == _keepValue ? this.weight : _normalizeWeightText(weight),
      initialAmount: initialAmount ?? this.initialAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      amountScale: amountScale ?? this.amountScale,
      amountUnit: amountUnit == _keepValue
          ? this.amountUnit
          : amountUnit as InventoryAmountUnit?,
      discounts: discounts ?? this.discounts,
      receiptId: receiptId == _keepValue
          ? this.receiptId
          : receiptId as String?,
      receiptDate: receiptDate == _keepValue
          ? this.receiptDate
          : receiptDate as DateTime?,
      language: language == _keepValue ? this.language : language as String?,
      ocrName: ocrName == _keepValue
          ? this.ocrName
          : _normalizeOcrName(ocrName),
      lastConsumedAt: lastConsumedAt == _keepValue
          ? this.lastConsumedAt
          : lastConsumedAt as DateTime?,
      isDeposit: isDeposit ?? this.isDeposit,
      isDiscount: isDiscount ?? this.isDiscount,
      origin: origin ?? this.origin,
      aiEstimated: aiEstimated ?? this.aiEstimated,
      neverStocked: neverStocked ?? this.neverStocked,
    );
  }

  /// The name.
  String get name => productSnapshot.name;

  /// The brand.
  String? get brand => productSnapshot.brand;

  /// The category.
  String? get category => productSnapshot.category;

  /// The barcode.
  String? get barcode => productSnapshot.barcode;

  /// The image url.
  String? get imageUrl => productSnapshot.imageUrl;

  /// The food fingerprint.
  String? get foodFingerprint => productSnapshot.foodFingerprint;

  /// The serving size.
  String? get servingSize => productSnapshot.servingSize;

  /// The serving quantity.
  double? get servingQuantity => productSnapshot.servingQuantity;

  /// The serving quantity unit.
  String? get servingQuantityUnit => productSnapshot.servingQuantityUnit;

  /// The nutrition.
  GlobalFoodNutrition? get nutrition => productSnapshot.nutrition;

  /// Applies already-resolved amount data without reparsing weight text.
  InventoryItem withResolvedAmount({
    String? weight,
    InventoryAmountParseResult? parsedAmount,
    int? quantity,
  }) {
    final normalizedWeight = _normalizeWeightText(weight ?? this.weight);
    final nextQuantity = quantity ?? this.quantity;

    return copyWith(
      quantity: nextQuantity,
      weight: normalizedWeight,
      initialAmount: parsedAmount?.amount ?? 0,
      currentAmount: parsedAmount?.amount ?? 0,
      amountScale: parsedAmount?.scale ?? 1,
      amountUnit: parsedAmount?.unit,
    );
  }

  /// With derived amount.
  InventoryItem withDerivedAmount({
    String? weight,
    int? quantity,
    InventoryAmountUnit? fallbackUnit,
  }) {
    final normalizedWeight = _normalizeWeightText(weight ?? this.weight);
    final nextQuantity = quantity ?? this.quantity;
    final parsedAmount = _amountParser.tryParse(
      rawWeight: normalizedWeight,
      quantity: nextQuantity,
      fallbackUnit: fallbackUnit,
    );
    return withResolvedAmount(
      weight: normalizedWeight,
      parsedAmount: parsedAmount,
      quantity: nextQuantity,
    );
  }

  /// Whether review only.
  bool get isReviewOnly => isDeposit || isDiscount;

  /// Whether be saved to inventory.
  bool get canBeSavedToInventory => !isReviewOnly;

  /// Whether manually added.
  bool get isManuallyAdded => origin == InventoryItemOrigin.manualAdd;

  /// Whether amount progress.
  bool get usesAmountProgress => amountUnit != null && initialAmount > 0;

  /// Best available starting quantity for price and progress fallbacks.
  int get effectiveInitialQuantity {
    if (initialQuantity > 0) {
      return initialQuantity;
    }
    if (quantity > 0) {
      return quantity;
    }
    return 1;
  }

  /// The resolved food fingerprint.
  String get resolvedFoodFingerprint {
    return productSnapshot.resolvedFoodFingerprint;
  }

  /// The normalized barcode.
  String? get normalizedBarcode {
    return productSnapshot.normalizedBarcode;
  }

  /// Whether consumed.
  bool get isConsumed {
    final progress = _consumptionProgress;
    return progress.remaining < progress.initial;
  }

  /// Whether fully available.
  bool get isFullyAvailable {
    final progress = _consumptionProgress;
    return progress.remaining >= progress.initial;
  }

  /// Whether fully consumed.
  bool get isFullyConsumed {
    final progress = _consumptionProgress;
    return progress.remaining <= 0;
  }

  _ConsumptionProgress get _consumptionProgress {
    if (usesAmountProgress) {
      return _ConsumptionProgress(
        initial: initialAmount,
        remaining: currentAmount,
      );
    }
    return _ConsumptionProgress(initial: initialQuantity, remaining: quantity);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is InventoryItem &&
            other.id == id &&
            other.globalFoodItemId == globalFoodItemId &&
            other.productSnapshot == productSnapshot &&
            other.entryDate == entryDate &&
            other.storeName == storeName &&
            other.quantity == quantity &&
            other.initialQuantity == initialQuantity &&
            other.unitPrice == unitPrice &&
            other.currencyCode == currencyCode &&
            other.weight == weight &&
            other.initialAmount == initialAmount &&
            other.currentAmount == currentAmount &&
            other.amountScale == amountScale &&
            other.amountUnit == amountUnit &&
            const MapEquality<String, double>().equals(
              other.discounts,
              discounts,
            ) &&
            other.receiptId == receiptId &&
            other.receiptDate == receiptDate &&
            other.language == language &&
            other.ocrName == ocrName &&
            other.lastConsumedAt == lastConsumedAt &&
            other.isDeposit == isDeposit &&
            other.isDiscount == isDiscount &&
            other.origin == origin &&
            other.aiEstimated == aiEstimated &&
            other.neverStocked == neverStocked;
  }

  @override
  int get hashCode {
    return Object.hashAll(<Object?>[
      id,
      globalFoodItemId,
      productSnapshot,
      entryDate,
      storeName,
      quantity,
      initialQuantity,
      unitPrice,
      currencyCode,
      weight,
      initialAmount,
      currentAmount,
      amountScale,
      amountUnit,
      const MapEquality<String, double>().hash(discounts),
      receiptId,
      receiptDate,
      language,
      ocrName,
      lastConsumedAt,
      isDeposit,
      isDiscount,
      origin,
      aiEstimated,
      neverStocked,
    ]);
  }
}

class _ConsumptionProgress {
  const new({required this.initial, required this.remaining});

  final int initial;
  final int remaining;
}

Map<String, dynamic> _readMap(Object? value) {
  if (value is Map<String, dynamic>) {
    return value;
  }
  if (value is Map) {
    return value.map(
      (key, nestedValue) =>
          MapEntry<String, dynamic>(key.toString(), nestedValue),
    );
  }
  return const <String, dynamic>{};
}

DateTime? _readDateTime(Object? value) {
  if (value is DateTime) {
    return value;
  }
  if (value is String) {
    return DateTime.tryParse(value.trim());
  }
  return null;
}

String? _normalizeOcrName(Object? value) {
  final trimmed = _readTrimmedString(value);
  if (trimmed == null || trimmed.isEmpty) {
    return null;
  }
  return trimmed;
}

bool _requiredBool(Object? value, String key) {
  if (value is bool) {
    return value;
  }
  throw FormatException('Expected a bool for $key but got: $value');
}

bool? _readBool(Object? value) {
  if (value is bool) {
    return value;
  }
  if (value is num) {
    return value != 0;
  }
  if (value is String) {
    final normalized = value.trim().toLowerCase();
    if (normalized == 'true' || normalized == '1') {
      return true;
    }
    if (normalized == 'false' || normalized == '0') {
      return false;
    }
  }
  return null;
}

int? _readInt(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return null;
}

double? _readDouble(Object? value) {
  if (value is num) {
    return value.toDouble();
  }
  if (value is String) {
    return double.tryParse(value.trim());
  }
  return null;
}

InventoryAmountUnit? _readAmountUnit(Object? value) {
  final raw = value is String ? value.trim() : '';
  for (final unit in InventoryAmountUnit.values) {
    if (unit.code == raw) {
      return unit;
    }
  }
  return null;
}

Map<String, double> _readDiscounts(Object? value) {
  if (value is! Map) {
    return const <String, double>{};
  }
  final discounts = <String, double>{};
  for (final entry in value.entries) {
    final amount = _readDouble(entry.value);
    if (amount == null) {
      continue;
    }
    discounts[entry.key.toString()] = amount;
  }
  return discounts;
}

String? _readTrimmedString(Object? value) {
  if (value is! String) {
    return null;
  }
  final trimmed = value.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  return trimmed;
}

String? _normalizeCurrencyCodeValue(Object? value) {
  if (value is! String) {
    return null;
  }
  return normalizeCurrencyCode(value);
}

String? _normalizeWeightText(Object? rawWeight) {
  if (rawWeight is! String) {
    return null;
  }
  final trimmed = rawWeight.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  return trimmed;
}

String? _normalizeGlobalFoodItemId(String? value) {
  final trimmed = value?.trim();
  if (trimmed == null || trimmed.isEmpty) {
    return null;
  }
  return trimmed;
}

String _resolveGlobalFoodItemId({
  required String? globalFoodItemId,
  required InventoryItemProductSnapshot productSnapshot,
}) {
  return _normalizeGlobalFoodItemId(globalFoodItemId) ??
      buildPendingGlobalFoodItemId(productSnapshot.resolvedFoodFingerprint);
}

InventoryItemOrigin _readInventoryItemOrigin(Object? value) {
  final raw = value is String ? value.trim() : '';
  return InventoryItemOrigin.values.firstWhere(
    (origin) => origin.name == raw,
    orElse: () => InventoryItemOrigin.standard,
  );
}

const Object _keepValue = Object();
const _amountParser = InventoryAmountParser();
