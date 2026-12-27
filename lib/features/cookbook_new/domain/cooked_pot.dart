import 'package:meta/meta.dart';

/// The numbers of the "Gekocht" step: the pot on the scale, what it leaves
/// for the food, and what one portion holds.
@immutable
class CookedPot {
  /// Creates the numbers for the typed pot weight [grossInput], the empty pot
  /// [tareWeight] (`null` without a pot), [portions], and the meal's
  /// [totalKcal]. [ingredientsWeight] is the food weight when nothing is
  /// weighed, such as the sum of a combined meal's ingredients.
  const new({
    required this.grossInput,
    required this.tareWeight,
    required this.portions,
    required this.totalKcal,
    this.ingredientsWeight,
  });

  /// The typed weight of the pot on the scale; empty when it was not weighed.
  final String grossInput;

  /// The weight of the empty pot in grams, or `null` when no pot is picked.
  final int? tareWeight;

  /// The number of portions; at least 1.
  final int portions;

  /// The kcal of the whole meal.
  final double totalKcal;

  /// The food weight without weighing, or `null` when it is not known.
  final int? ingredientsWeight;

  /// The pot on the scale in grams, or `null` when it was not weighed.
  int? get grossWeight => int.tryParse(grossInput);

  /// The empty pot's weight to store with the meal, or `null` when the pot
  /// was only picked and not weighed.
  int? get weighedTare => grossWeight == null ? null : tareWeight;

  /// The food weight: the pot on the scale minus the empty pot, or
  /// [ingredientsWeight] when the pot was not weighed. `null` when neither
  /// is known, no pot is picked, or the pot is not heavier than empty.
  int? get netWeight => switch ((grossWeight, tareWeight)) {
    (final gross?, final tare?) when gross > tare => gross - tare,
    (null, _) => ingredientsWeight,
    _ => null,
  };

  /// Whether the pot was weighed without picking the pot. Without its weight
  /// the food weight would be wrong, so the step cannot be saved then.
  bool get needsUtensil => grossWeight != null && tareWeight == null;

  /// Whether the pot was weighed but is not heavier than the empty pot. The
  /// step cannot be saved then.
  bool get isTooLight =>
      grossWeight != null && tareWeight != null && netWeight == null;

  /// Grams of food per portion, or `null` without a food weight.
  int? get gramsPerPortion => switch (netWeight) {
    final net? => (net / portions).round(),
    null => null,
  };

  /// kcal per portion.
  int get kcalPerPortion => (totalKcal / portions).round();
}
