import 'package:json_annotation/json_annotation.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/features/calories/domain/calories_json_converters.dart';

part 'calorie_entry_bundle_component.g.dart';

// Temporary compatibility, added in 3.4.1: the JSON defaults, unknown enum
// fallbacks, and flexible converters in this file go from 3.7.0 on, once a
// migration has re-saved the stored data in the strict shape.

/// Defines calorie entry bundle component.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class CalorieEntryBundleComponent {
  /// The calorie entry bundle component.
  const new({
    required this.name,
    required this.amountLabel,
    required this.totalKcal,
    required this.totalProtein,
    required this.totalCarbs,
    required this.totalFat,
    this.brand,
    this.imageUrl,
    this.icon,
    this.sourceInventoryItemId,
    this.sourceInventoryAmountToRestore,
    this.sourcePreparedMealId,
    this.sourcePortions,
  });

  /// Creates a [CalorieEntryBundleComponent] for from json.
  factory fromJson(Map<String, dynamic> json) {
    return _$CalorieEntryBundleComponentFromJson(json);
  }

  /// The name.
  final String name;

  /// The amount label.
  final String amountLabel;

  /// The brand.
  final String? brand;

  /// The image url.
  final String? imageUrl;

  /// The drawn icon of the food; null when it was never asked.
  @JsonKey(includeIfNull: false)
  final ItemIcon? icon;

  /// Stock item the component was eaten from, in a combined entry.
  final String? sourceInventoryItemId;

  /// Stock amount that deleting a combined entry can return to
  /// [sourceInventoryItemId].
  final int? sourceInventoryAmountToRestore;

  /// Cooked meal the component was taken from, in an entry of several
  /// meals.
  @JsonKey(includeIfNull: false)
  final String? sourcePreparedMealId;

  /// The portions or pieces taken from [sourcePreparedMealId].
  @JsonKey(includeIfNull: false)
  final num? sourcePortions;

  /// Whether deleting the entry can return this component's stock.
  bool get canRestoreToInventory {
    return (sourceInventoryItemId?.trim().isNotEmpty ?? false) &&
        (sourceInventoryAmountToRestore ?? 0) > 0;
  }

  /// The total kcal.
  @FlexibleDoubleConverter()
  final double totalKcal;

  /// The total protein.
  @FlexibleDoubleConverter()
  final double totalProtein;

  /// The total carbs.
  @FlexibleDoubleConverter()
  final double totalCarbs;

  /// The total fat.
  @FlexibleDoubleConverter()
  final double totalFat;

  /// To json.
  Map<String, dynamic> toJson() => _$CalorieEntryBundleComponentToJson(this);

  /// The same food with the drawn icon [drawn].
  CalorieEntryBundleComponent withIcon(ItemIcon? drawn) {
    return CalorieEntryBundleComponent(
      name: name,
      amountLabel: amountLabel,
      brand: brand,
      imageUrl: imageUrl,
      icon: drawn,
      totalKcal: totalKcal,
      totalProtein: totalProtein,
      totalCarbs: totalCarbs,
      totalFat: totalFat,
      sourceInventoryItemId: sourceInventoryItemId,
      sourceInventoryAmountToRestore: sourceInventoryAmountToRestore,
      sourcePreparedMealId: sourcePreparedMealId,
      sourcePortions: sourcePortions,
    );
  }

  /// The same food without the stock item or meal it was eaten from.
  CalorieEntryBundleComponent withoutStockSource() {
    return CalorieEntryBundleComponent(
      name: name,
      amountLabel: amountLabel,
      brand: brand,
      imageUrl: imageUrl,
      icon: icon,
      totalKcal: totalKcal,
      totalProtein: totalProtein,
      totalCarbs: totalCarbs,
      totalFat: totalFat,
    );
  }
}
