import 'package:json_annotation/json_annotation.dart';
import 'package:meta/meta.dart';

part 'planned_recipe_cooking.g.dart';

/// The cooking a recipe plan is linked to: several meals, or a meal in
/// pieces. It carries what counting the portions left needs, so the plan
/// does not depend on the recipe's last cooking, which the next one
/// replaces.
@immutable
@JsonSerializable(
  fieldRename: FieldRename.snake,
  disallowUnrecognizedKeys: true,
)
class PlannedRecipeCooking {
  /// Creates the link to the cooking [cookingId].
  const new({
    required this.cookingId,
    required this.mealIds,
    required this.portions,
    required this.totalKcal,
  });

  /// Reads a link.
  factory fromJson(Map<String, dynamic> json) =>
      _$PlannedRecipeCookingFromJson(json);

  /// The cooking.
  @JsonKey(required: true)
  final String cookingId;

  /// The meals the cooking made.
  @JsonKey(required: true)
  final List<String> mealIds;

  /// The portions the cooking counts for plans.
  @JsonKey(required: true)
  final int portions;

  /// The kcal of the whole cooking.
  @JsonKey(required: true)
  final double totalKcal;

  /// The stored form.
  Map<String, dynamic> toJson() => _$PlannedRecipeCookingToJson(this);
}
