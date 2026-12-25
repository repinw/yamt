import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/application/prepared_meal_mutation_models.dart';
import 'package:yamt/features/inventory/domain/eat_meal_nutrition.dart';
import 'package:yamt/features/inventory/domain/eat_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_plan_pack.dart';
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
    required this._baseFacts,
    required this._baseAmount,
    required this._startAmount,
    required this._freeStock,
    this._takesStock = true,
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
      baseFacts: component.nutritionFacts,
      baseAmount: component.usedAmount.toDouble(),
      startAmount: snapshot.neverStocked ? 0 : component.usedAmount,
      freeStock: available,
      takesStock: !snapshot.neverStocked,
    );
  }

  /// Row of a stock item that joins the meal with [amount], or null when
  /// the item has no nutrition values. [id] must differ from the id of every
  /// other row of the editor. [reach] is what the item can give the row when
  /// the editor removed all its rows before (see [stockReach]); it replaces
  /// the live stock, which does not hold what those rows took.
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
      baseFacts: EatNutrition.fromPer100(nutrition, _per100).eaten,
      // As [preparedMealNutritionFactor] counts it: per 100 g or ml, also of
      // pieces with a piece weight, else the label once per piece.
      baseAmount: unit == InventoryAmountUnit.piece
          ? _pieceBaseAmount(item)
          : _per100,
      startAmount: 0,
      freeStock: freeStock,
    );
  }

  static const _per100 = 100.0;

  // The stock amount the label counts for, of an item kept in pieces.
  static double _pieceBaseAmount(InventoryItem item) {
    final piece = item.usesAmountProgress ? item.amountScale : 1;
    final grams = inventoryStockInConsumedUnit(item, piece)?.amount;
    return grams == null || grams <= 0
        ? piece.toDouble()
        : piece * _per100 / grams;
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

  final NutritionFacts _baseFacts;
  final double _baseAmount;

  // What the meal already took of the item for this row, what the stock still
  // holds of it for all its rows, and whether this row takes from it at all.
  final int _startAmount;
  final int _freeStock;
  final bool _takesStock;

  /// What the Vorrat item can give this row if no other row of the editor
  /// takes any: what the meal took of it plus the free stock.
  int get stockReach => _startAmount + _freeStock;

  /// Whether the amount can change on a ruler: only grams and milliliters.
  bool get hasRuler => _consumedUnit != null && maxAmount > 0;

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
      baseFacts: _baseFacts,
      baseAmount: _baseAmount,
      startAmount: _startAmount,
      freeStock: freeStock ?? _freeStock,
      takesStock: _takesStock,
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
        maxAmount: !row._takesStock
            ? null
            : row._startAmount +
                  row._freeStock -
                  where(
                    (other) =>
                        other._takesStock &&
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
