import 'package:collection/collection.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:meta/meta.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';

part 'generic_food.g.dart';

/// Which form of a plain food the search server lists first (#967).
enum GenericFoodOrder {
  /// As it is eaten: cooked rice before raw rice.
  eaten,

  /// As it is bought and cooked with: raw rice before cooked rice.
  raw,
}

/// A portion of a plain food, such as "1 Glas".
@immutable
@JsonSerializable()
class GenericFoodPortion {
  /// Creates the portion.
  const new({
    required this.id,
    required this.name,
    required this.amount,
    required this.counted,
  });

  /// Reads a portion as the server sends it and as an item stores it.
  factory fromJson(Map<String, dynamic> json) =>
      _$GenericFoodPortionFromJson(json);

  /// The server's id of the portion, unique within its food.
  final String id;

  /// The name in the user's language.
  final String name;

  /// How much it holds, in the unit of its food.
  final double amount;

  /// Whether the Vorrat can count it as one piece.
  final bool counted;

  /// The stored form.
  Map<String, dynamic> toJson() => _$GenericFoodPortionToJson(this);

  @override
  bool operator ==(Object other) =>
      other is GenericFoodPortion &&
      other.id == id &&
      other.name == name &&
      other.amount == amount &&
      other.counted == counted;

  @override
  int get hashCode => Object.hash(id, name, amount, counted);
}

/// The portion that a count of pieces of a plain food takes ("2 Eier"): the
/// medium counted one, else the smallest counted one, of [portions], smallest
/// first. Null without a counted portion.
GenericFoodPortion? genericFoodCountedPiece(
  Iterable<GenericFoodPortion> portions,
) {
  final counted = portions.where((portion) => portion.counted);
  return counted.firstWhereOrNull((portion) => portion.id == 'medium') ??
      counted.firstOrNull;
}

/// A plain food without a brand from the search server's list (#967).
@immutable
@JsonSerializable(createToJson: false)
class GenericFood {
  /// Creates the plain food.
  const new({
    required this.id,
    required this.name,
    required this.note,
    required this.icon,
    required this.unit,
    required this.nutrition,
    required this.portions,
  });

  /// Reads a plain food as the server sends it.
  factory fromJson(Map<String, dynamic> json) => _$GenericFoodFromJson(json);

  /// The server's id of the food.
  final String id;

  /// The name in the user's language.
  final String name;

  /// What tells the food apart from others of its name, such as "roh".
  final String? note;

  /// The name of its drawn icon.
  final String icon;

  /// What its values and amounts count: grams or millilitres.
  @JsonKey(name: 'basis')
  final InventoryAmountUnit unit;

  /// The values per 100 g or 100 ml.
  @JsonKey(fromJson: _readNutrition)
  final GlobalFoodNutrition nutrition;

  /// The portions, smallest first.
  final List<GenericFoodPortion> portions;
}

/// What a saved item keeps of its plain food, beside its name, values and
/// icon.
@immutable
@JsonSerializable(explicitToJson: true)
class SavedGenericFood {
  /// Creates the saved food.
  const new({required this.id, required this.unit, required this.portions});

  /// Reads a stored plain food.
  factory fromJson(Map<String, dynamic> json) =>
      _$SavedGenericFoodFromJson(json);

  /// The server's id of the food.
  final String id;

  /// What its values and portions count: grams or millilitres.
  final InventoryAmountUnit unit;

  /// The portions, smallest first.
  final List<GenericFoodPortion> portions;

  /// The stored form.
  Map<String, dynamic> toJson() => _$SavedGenericFoodToJson(this);

  @override
  bool operator ==(Object other) =>
      other is SavedGenericFood &&
      other.id == id &&
      other.unit == unit &&
      const ListEquality<GenericFoodPortion>().equals(other.portions, portions);

  @override
  int get hashCode => Object.hash(
    id,
    unit,
    const ListEquality<GenericFoodPortion>().hash(portions),
  );
}

// The server sends all seven values of every plain food, from the
// Bundeslebensmittelschlüssel.
GlobalFoodNutrition _readNutrition(Map<String, dynamic> json) {
  double read(String key) => (json[key] as num).toDouble();
  return GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.verified,
    per100Kcal: read('energy_kcal'),
    per100Fat: read('fat'),
    per100SaturatedFat: read('saturated_fat'),
    per100Carbs: read('carbohydrates'),
    per100Sugar: read('sugars'),
    per100Protein: read('proteins'),
    per100Salt: read('salt'),
  );
}
