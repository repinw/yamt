import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

/// How one written unit ("kg", "EL", "Stück") turns a recipe number into a
/// [TemplateIngredientUnit] amount.
class TemplateIngredientUnitConversion {
  /// The conversion of one unit spelling.
  const new({
    required this.unit,
    required this.multiplier,
    required this.consumesUnitToken,
    this.countMeasureLabel,
    this.measure,
    this.allowsDirectPieceInventoryMatch = true,
  });

  /// The unit the amount is counted in.
  final TemplateIngredientUnit unit;

  /// The factor from the written unit to [unit] ("kg" is 1000 g).
  final double multiplier;

  /// Whether the unit word is not part of the ingredient name.
  final bool consumesUnitToken;

  /// The written count label ("EL") shown with the amount.
  final String? countMeasureLabel;

  /// The measure the spellings of a count have in common ("EL", "Esslöffel").
  final String? measure;

  /// Whether a pantry item counted in pieces can cover this amount directly.
  final bool allowsDirectPieceInventoryMatch;

  /// A copy with [countMeasureLabel] replaced.
  TemplateIngredientUnitConversion copyWith({String? countMeasureLabel}) {
    return TemplateIngredientUnitConversion(
      unit: unit,
      multiplier: multiplier,
      consumesUnitToken: consumesUnitToken,
      countMeasureLabel: countMeasureLabel ?? this.countMeasureLabel,
      measure: measure,
      allowsDirectPieceInventoryMatch: allowsDirectPieceInventoryMatch,
    );
  }
}

/// [value] in lower case without anything but letters and digits, the form
/// the unit and word tables are keyed by.
String normalizeIngredientToken(String value) {
  return value.trim().toLowerCase().replaceAll(RegExp('[^a-z0-9äöüß]+'), '');
}

/// The unit spellings a recipe line may use, keyed by
/// [normalizeIngredientToken].
const templateIngredientUnitConversions =
    <String, TemplateIngredientUnitConversion>{
      'g': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.gram,
        multiplier: 1,
        consumesUnitToken: true,
      ),
      'gr': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.gram,
        multiplier: 1,
        consumesUnitToken: true,
      ),
      'gramm': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.gram,
        multiplier: 1,
        consumesUnitToken: true,
      ),
      'gram': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.gram,
        multiplier: 1,
        consumesUnitToken: true,
      ),
      'grams': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.gram,
        multiplier: 1,
        consumesUnitToken: true,
      ),
      'kg': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.gram,
        multiplier: 1000,
        consumesUnitToken: true,
      ),
      'kgs': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.gram,
        multiplier: 1000,
        consumesUnitToken: true,
      ),
      'kilogramm': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.gram,
        multiplier: 1000,
        consumesUnitToken: true,
      ),
      'kilogram': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.gram,
        multiplier: 1000,
        consumesUnitToken: true,
      ),
      'kilograms': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.gram,
        multiplier: 1000,
        consumesUnitToken: true,
      ),
      'ml': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.milliliter,
        multiplier: 1,
        consumesUnitToken: true,
      ),
      'milliliter': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.milliliter,
        multiplier: 1,
        consumesUnitToken: true,
      ),
      'milliliters': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.milliliter,
        multiplier: 1,
        consumesUnitToken: true,
      ),
      'millilitre': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.milliliter,
        multiplier: 1,
        consumesUnitToken: true,
      ),
      'millilitres': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.milliliter,
        multiplier: 1,
        consumesUnitToken: true,
      ),
      'cl': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.milliliter,
        multiplier: 10,
        consumesUnitToken: true,
      ),
      'dl': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.milliliter,
        multiplier: 100,
        consumesUnitToken: true,
      ),
      'l': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.milliliter,
        multiplier: 1000,
        consumesUnitToken: true,
      ),
      'liter': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.milliliter,
        multiplier: 1000,
        consumesUnitToken: true,
      ),
      'liters': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.milliliter,
        multiplier: 1000,
        consumesUnitToken: true,
      ),
      'litre': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.milliliter,
        multiplier: 1000,
        consumesUnitToken: true,
      ),
      'litres': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.milliliter,
        multiplier: 1000,
        consumesUnitToken: true,
      ),
      'pc': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.piece,
        multiplier: 1,
        consumesUnitToken: true,
        measure: 'piece',
      ),
      'piece': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.piece,
        multiplier: 1,
        consumesUnitToken: true,
        measure: 'piece',
      ),
      'pieces': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.piece,
        multiplier: 1,
        consumesUnitToken: true,
        measure: 'piece',
      ),
      'stk': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.piece,
        multiplier: 1,
        consumesUnitToken: true,
        measure: 'piece',
      ),
      'stuck': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.piece,
        multiplier: 1,
        consumesUnitToken: true,
        measure: 'piece',
      ),
      'stueck': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.piece,
        multiplier: 1,
        consumesUnitToken: true,
        measure: 'piece',
      ),
      'stück': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.piece,
        multiplier: 1,
        consumesUnitToken: true,
        measure: 'piece',
      ),
      'stücke': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.piece,
        multiplier: 1,
        consumesUnitToken: true,
        measure: 'piece',
      ),
      'el': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.piece,
        multiplier: 1,
        consumesUnitToken: true,
        measure: 'tablespoon',
        allowsDirectPieceInventoryMatch: false,
      ),
      'essloeffel': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.piece,
        multiplier: 1,
        consumesUnitToken: true,
        measure: 'tablespoon',
        allowsDirectPieceInventoryMatch: false,
      ),
      'esslöffel': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.piece,
        multiplier: 1,
        consumesUnitToken: true,
        measure: 'tablespoon',
        allowsDirectPieceInventoryMatch: false,
      ),
      'tbsp': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.piece,
        multiplier: 1,
        consumesUnitToken: true,
        measure: 'tablespoon',
        allowsDirectPieceInventoryMatch: false,
      ),
      'tl': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.piece,
        multiplier: 1,
        consumesUnitToken: true,
        measure: 'teaspoon',
        allowsDirectPieceInventoryMatch: false,
      ),
      'teeloeffel': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.piece,
        multiplier: 1,
        consumesUnitToken: true,
        measure: 'teaspoon',
        allowsDirectPieceInventoryMatch: false,
      ),
      'teelöffel': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.piece,
        multiplier: 1,
        consumesUnitToken: true,
        measure: 'teaspoon',
        allowsDirectPieceInventoryMatch: false,
      ),
      'teaspoon': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.piece,
        multiplier: 1,
        consumesUnitToken: true,
        measure: 'teaspoon',
        allowsDirectPieceInventoryMatch: false,
      ),
      'teaspoons': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.piece,
        multiplier: 1,
        consumesUnitToken: true,
        measure: 'teaspoon',
        allowsDirectPieceInventoryMatch: false,
      ),
      'tsp': TemplateIngredientUnitConversion(
        unit: TemplateIngredientUnit.piece,
        multiplier: 1,
        consumesUnitToken: true,
        measure: 'teaspoon',
        allowsDirectPieceInventoryMatch: false,
      ),
    };
