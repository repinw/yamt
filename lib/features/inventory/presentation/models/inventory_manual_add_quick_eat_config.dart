import 'package:yamt/core/domain/meal_type.dart';

/// Scoped quick-eat settings for manual inventory add flows.
class InventoryManualAddQuickEatConfig {
  /// Creates quick-eat settings.
  const new({
    this.quickEatOnly = false,
    this.preselectedMealType,
    this.preselectedLoggedAt,
    this.collects = false,
    this.replaces = false,
    this.fillsReceiptLine = false,
    this.offersMore = false,
  });

  /// Default non quick-eat settings.
  static const standard = InventoryManualAddQuickEatConfig();

  /// Whether only eat actions should be shown.
  final bool quickEatOnly;

  /// Preselected meal type for eat flow.
  final MealType? preselectedMealType;

  /// Preselected logged-at for eat flow.
  final DateTime? preselectedLoggedAt;

  /// Whether the food joins a collection, so its page says "Hinzufügen" (K52).
  final bool collects;

  /// Whether the food replaces the product of a food of the Vorrat, so its
  /// page says "Ersetzen" (#940).
  final bool replaces;

  /// Whether the food goes to a receipt line, so its page says "Übernehmen"
  /// instead of naming the Vorrat (#350).
  final bool fillsReceiptLine;

  /// Whether the food's page offers "Noch etwas", which starts a collection
  /// with it (K52).
  final bool offersMore;
}
