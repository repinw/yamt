import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/application/prepared_meal_mutation_models.dart';
import 'package:yamt/features/inventory/domain/eat_meal_nutrition.dart';
import 'package:yamt/features/inventory/domain/eat_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';

/// What the meal editor saves: the name, a changed picture, the portions,
/// the amount of each ingredient, and the rows the cook deleted. An
/// ingredient left out of [items] only loses its food: its row is open
/// again.
@immutable
class PreparedMealEditResult {
  /// Creates the result.
  const new({
    required this.name,
    required this.imageChanged,
    required this.imageBytes,
    required this.totalPortions,
    required this.items,
    this.deletedRows = const <String>[],
  });

  /// The meal name.
  final String name;

  /// Whether the picture changed; [imageBytes] is then the new picture, or
  /// null when the user removed it.
  final bool imageChanged;

  /// The new picture.
  final Uint8List? imageBytes;

  /// Portions the whole meal makes.
  final int totalPortions;

  /// Ingredients with the amount the meal uses.
  final List<PreparedMealItemInput> items;

  /// Open or ignored rows that leave the meal.
  final List<String> deletedRows;
}

/// One ingredient on the meal editor.
@immutable
class PreparedMealEditRow {
  const new _({
    required this.id,
    required this.componentIndex,
    required this.itemId,
    required this.name,
    required this.imageUrl,
    required this.unit,
    required this.amount,
    required this.maxAmount,
    required this.item,
    required this._baseFacts,
    required this._baseAmount,
    required this._startAmount,
    required this._freeStock,
    this.takesStock = true,
  });

  /// Row of the food at [index] of the meal's foods. [available] is what the
  /// stock still holds of it, so the meal can take that much more. A food
  /// made only for a cooking (`neverStocked`) takes none; stock is no limit.
  factory ofComponent(
    PreparedMealComponent component, {
    required int index,
    int available = 0,
  }) {
    final snapshot = component.sourceItemSnapshot;
    return PreparedMealEditRow._(
      id: index,
      componentIndex: index,
      itemId: component.inventoryItemId,
      name: component.name,
      imageUrl: component.imageUrl,
      unit: component.usedUnit,
      amount: component.usedAmount,
      maxAmount:
          component.usedAmount +
          (snapshot.neverStocked
              ? mealFoodMaxAmount(snapshot, hasOpenStock: true)
              : available),
      item: snapshot,
      baseFacts: component.nutritionFacts,
      baseAmount: component.usedAmount.toDouble(),
      startAmount: snapshot.neverStocked ? 0 : component.usedAmount,
      freeStock: available,
      takesStock: !snapshot.neverStocked,
    );
  }

  /// Row of a stock item that joins the meal with [amount], null without
  /// nutrition values. [id] differs from every other row's id. [reach] is
  /// what the item can give when the editor removed all its rows before (see
  /// [stockReach]); it replaces the live stock, which lacks what they took.
  static PreparedMealEditRow? ofItem(
    InventoryItem item,
    int amount,
    int id, {
    int? reach,
  }) {
    final nutrition = item.nutrition;
    if (nutrition == null) {
      return null;
    }
    final unit = item.amountUnit ?? InventoryAmountUnit.piece;
    final freeStock = reach ?? mealFoodMaxAmount(item);
    return PreparedMealEditRow._(
      id: id,
      componentIndex: null,
      itemId: item.id,
      name: item.name,
      imageUrl: item.imageUrl,
      unit: unit,
      amount: amount,
      maxAmount: freeStock,
      item: item,
      baseFacts: EatNutrition.fromPer100(nutrition, 100).eaten,
      baseAmount: mealFoodLabelAmount(item),
      startAmount: 0,
      freeStock: freeStock,
    );
  }

  /// Identity of the row in the editor. A Vorrat item can fill several rows,
  /// so [itemId] does not tell them apart.
  final int id;

  /// Index in the meal's foods of the food this row continues, or null for
  /// a food that joins the meal.
  final int? componentIndex;

  /// Stock item the ingredient comes from.
  final String itemId;

  /// Ingredient name.
  final String name;

  /// Ingredient picture.
  final String? imageUrl;

  /// Unit of [amount].
  final InventoryAmountUnit unit;

  /// Amount the meal uses.
  final int amount;

  /// Largest amount the stock allows, with the other rows of the same Vorrat
  /// item at their current amounts (see [PreparedMealEditRows.sharingStock]).
  final int maxAmount;

  /// The food as it lies in the Vorrat, or the meal's copy of it.
  final InventoryItem item;
  final NutritionFacts _baseFacts;
  final double _baseAmount;

  // What the meal took for this row, and the free stock for all its rows.
  final int _startAmount;
  final int _freeStock;

  /// Whether the row takes from the Vorrat: a food made only for a cooking
  /// does not.
  final bool takesStock;

  /// What the Vorrat item can give this row if no other row of the editor
  /// takes any: what the meal took of it plus the free stock.
  int get stockReach => _startAmount + _freeStock;

  /// [amount] as a number of [unit]; a meal's food counts by its own scale.
  String get amountNumber => formatInventoryAmountValue(
    amount: amount,
    unit: unit,
    scale: componentIndex != null || item.usesAmountProgress
        ? item.amountScale
        : 1,
  );

  /// Whether the amount can be typed: only grams and milliliters.
  bool get takesTypedAmount => _consumedUnit != null && maxAmount > 0;

  /// This row with [amount], kept between one and [maxAmount].
  PreparedMealEditRow withAmount(int amount) =>
      _copy(amount: amount.clamp(1, maxAmount < 1 ? 1 : maxAmount));

  PreparedMealEditRow _copy({int? amount, int? maxAmount, int? freeStock}) {
    return PreparedMealEditRow._(
      id: id,
      componentIndex: componentIndex,
      itemId: itemId,
      name: name,
      imageUrl: imageUrl,
      unit: unit,
      amount: amount ?? this.amount,
      maxAmount: maxAmount ?? this.maxAmount,
      item: item,
      baseFacts: _baseFacts,
      baseAmount: _baseAmount,
      startAmount: _startAmount,
      freeStock: freeStock ?? _freeStock,
      takesStock: takesStock,
    );
  }

  /// Nutrients of [amount].
  NutritionFacts get eaten =>
      _baseAmount <= 0 ? _baseFacts : _baseFacts.scaled(amount / _baseAmount);

  /// The row as a meal food. Pieces add no weight to the meal.
  EatMealFood get food {
    final consumedUnit = _consumedUnit;
    return (
      eaten: eaten,
      amount: consumedUnit == null ? 0 : amount.toDouble(),
      unit: consumedUnit ?? ConsumedUnit.grams,
    );
  }

  /// The row as the input the meal update takes.
  PreparedMealItemInput get input => PreparedMealItemInput(
    itemId: itemId,
    usedAmount: amount,
    componentIndex: componentIndex,
    isNewFood: componentIndex == null,
  );

  ConsumedUnit? get _consumedUnit => switch (unit) {
    InventoryAmountUnit.gram => ConsumedUnit.grams,
    InventoryAmountUnit.milliliter => ConsumedUnit.milliliters,
    InventoryAmountUnit.piece => null,
  };
}

/// The rows of the editor, which can hold one Vorrat item several times.
extension PreparedMealEditRows on List<PreparedMealEditRow> {
  /// The rows with the amount of the row [id] set to [amount].
  List<PreparedMealEditRow> withAmountAt(int id, int amount) => [
    for (final row in this)
      if (row.id == id) row.withAmount(amount) else row,
  ].sharingStock();

  /// The rows without the row [id]. What the meal held for it goes back to
  /// the other rows of the same Vorrat item, so they can take it.
  List<PreparedMealEditRow> withoutRow(int id) {
    final removed = firstWhere((row) => row.id == id);
    return [
      for (final row in this)
        if (row.id != id)
          if (row.itemId == removed.itemId)
            row._copy(freeStock: row._freeStock + removed._startAmount)
          else
            row,
    ].sharingStock();
  }

  /// The rows with each [PreparedMealEditRow.maxAmount] set so that the rows
  /// of one Vorrat item together never take more than the stock holds: a row
  /// reaches its own starting amount plus the free stock, less what the other
  /// rows of the item take beyond theirs (or plus what they gave back). Rows
  /// that take no stock keep theirs and count for no other row.
  List<PreparedMealEditRow> sharingStock() => [
    for (final row in this)
      row._copy(
        maxAmount: !row.takesStock
            ? null
            : row._startAmount +
                  row._freeStock -
                  where(
                    (other) =>
                        other.takesStock &&
                        other.id != row.id &&
                        other.itemId == row.itemId,
                  ).fold(
                    0,
                    (sum, other) => sum + other.amount - other._startAmount,
                  ),
      ),
  ];

  /// Whether these are the same rows with the same amounts as [other].
  bool hasSameAmountsAs(List<PreparedMealEditRow> other) =>
      length == other.length &&
      [
        for (final (index, row) in indexed)
          row.id == other[index].id && row.amount == other[index].amount,
      ].every((same) => same);

  /// How many rows before the one at [position] hold the same Vorrat item.
  int occurrenceAt(int position) =>
      take(position)
          .where((other) => other.itemId == this[position].itemId)
          .length;
}
