import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/'
    'calorie_inventory_create_context.dart';
import 'package:yamt/features/calories/domain/calorie_product_lookup_models.dart';
import 'package:yamt/features/inventory/application/inventory_calorie_nutrient_details.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_policy.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';

/// Defines inventory calorie bridge flow.
class InventoryCalorieBridgeFlow {
  const new _();

  /// Build profile from inventory item.
  static CalorieProductProfile? buildProfileFromInventoryItem(
    InventoryItem item,
  ) {
    final nutrition = item.nutrition;
    if (nutrition?.hasAnyNutritionValue != true) {
      return null;
    }

    final barcode = item.normalizedBarcode ?? 'inventory-${item.id}';

    return CalorieProductProfile(
      barcode: barcode,
      name: item.name,
      brand: item.brand,
      per100Kcal: nutrition?.per100Kcal ?? 0,
      per100Protein: nutrition?.per100Protein ?? 0,
      per100Carbs: nutrition?.per100Carbs ?? 0,
      per100Fat: nutrition?.per100Fat ?? 0,
      source: CalorieProductSource.userOverride,
      offProductId: _resolveOffProductId(item.globalFoodItemId),
      imageUrl: item.imageUrl,
      nutrientDetails: calorieNutrientDetailsFrom(nutrition),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  /// Build scanned source ref.
  static CalorieScannedSourceRef? buildScannedSourceRef({
    required InventoryItem item,
    required CalorieProductProfile profile,
  }) {
    final barcode = item.normalizedBarcode;
    if (barcode == null) {
      return null;
    }

    return CalorieScannedSourceRef(
      barcode: barcode,
      source: profile.source,
      offProductId: profile.offProductId,
    );
  }

  /// Build inventory context.
  ///
  /// [stagedAmount] is what the stock actually gave, which may be less than
  /// the request when the stock ran low; deleting the entry returns that.
  static CalorieInventoryCreateContext buildInventoryContext({
    required InventoryItem item,
    required InventoryItemEatRequest request,
    int? stagedAmount,
  }) {
    final fixedUnit = inventoryItemConsumedUnit(item);
    final isUnweighed = countsUnweighedPieces(item, request);
    if (!request.hasManualCaloriePortion && fixedUnit == null && !isUnweighed) {
      throw StateError(
        'Manual calorie portion is required for inventory item ${item.id}.',
      );
    }

    // Pieces of an unknown weight count 1 each, so the diary shows their
    // number; such an entry has no values.
    final consumedAmount = isUnweighed
        ? request.portionCount!
        : request.hasManualCaloriePortion
        ? request.calorieAmount!
        : request.inventoryAmount.toDouble();
    final consumedUnit = isUnweighed
        ? request.portionBaseUnit!
        : request.hasManualCaloriePortion
        ? request.calorieUnit!
        : fixedUnit!;

    return CalorieInventoryCreateContext(
      inventoryItemId: item.id,
      foodFingerprint: item.resolvedFoodFingerprint,
      globalFoodItemId: item.globalFoodItemId,
      inventoryAmountToRestore: stagedAmount ?? request.inventoryAmount,
      itemName: item.name,
      itemBrand: item.brand,
      consumedAmount: consumedAmount,
      consumedUnit: consumedUnit,
      portionBaseAmount: request.portionBaseAmount,
      portionBaseUnit: request.portionBaseUnit,
      portionCount: request.portionCount,
      portionLabel: request.portionLabel,
      isPrivateFood: item.staysPrivate,
      countsUnweighedPieces: isUnweighed,
    );
  }

  /// Builds the diary entry for [request] from [profile] and
  /// [inventoryContext].
  ///
  /// The entry takes the drawn [icon] of its food along. A plan keeps the
  /// stock amount it takes once it is accepted. A food that
  /// is not in the Vorrat sets [inVorrat] to false and names no Vorrat item
  /// and no amount.
  static CalorieEntry buildCalorieEntry({
    required String id,
    required String userId,
    required CalorieProductProfile profile,
    required CalorieInventoryCreateContext inventoryContext,
    required InventoryItemEatRequest request,
    required DateTime now,
    bool inVorrat = true,
    ItemIcon? icon,
  }) {
    final hasValues = !inventoryContext.countsUnweighedPieces;
    final entry = CalorieEntry.create(
      id: id,
      userId: userId,
      name: profile.name,
      brand: profile.brand,
      imageUrl: profile.imageUrl,
      mealType: request.mealType,
      consumedAmount: inventoryContext.consumedAmount,
      consumedUnit: inventoryContext.consumedUnit,
      per100Kcal: hasValues ? profile.per100Kcal : 0,
      per100Protein: hasValues ? profile.per100Protein : 0,
      per100Carbs: hasValues ? profile.per100Carbs : 0,
      per100Fat: hasValues ? profile.per100Fat : 0,
      sourceInventoryItemId: inVorrat ? inventoryContext.inventoryItemId : null,
      sourceInventoryAmountToRestore: inVorrat
          ? inventoryContext.inventoryAmountToRestore
          : null,
      nutrientDetails: hasValues ? profile.nutrientDetails : null,
      loggedAt: request.loggedAt,
      createdAt: now,
      updatedAt: now,
    );
    return withCountedPortion(entry.copyWith(icon: icon), inventoryContext);
  }

  /// [entry] with the named portion of [inventoryContext] when its amount is
  /// still a count of that portion, so the diary shows "2× 40 g Scheibe";
  /// without the portion otherwise.
  static CalorieEntry withCountedPortion(
    CalorieEntry entry,
    CalorieInventoryCreateContext inventoryContext,
  ) {
    final label = inventoryContext.portionLabel?.trim() ?? '';
    final amount = label.isEmpty
        ? null
        : inventoryContext.portionAmountFor(
            entry.consumedAmount,
            entry.consumedUnit,
          );
    return entry.copyWith(
      portionAmount: amount,
      portionLabel: amount == null ? null : label,
    );
  }

  static String? _resolveOffProductId(String? globalFoodItemId) {
    final normalizedId = globalFoodItemId?.trim();
    if (normalizedId == null || normalizedId.isEmpty) {
      return null;
    }
    if (normalizedId.startsWith('off-')) {
      return normalizedId;
    }
    return null;
  }
}
