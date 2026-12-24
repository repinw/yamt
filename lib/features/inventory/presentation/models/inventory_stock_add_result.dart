/// What the user picked on the page that puts a new product into the
/// Vorrat.
sealed class InventoryStockAddResult {
  const new();
}

/// Put [packages] packages of the product into the Vorrat.
final class InventoryStockAddConfirmed extends InventoryStockAddResult {
  /// Creates the result.
  const new(this.packages, {this.collectsMore = false});

  /// Number of packages, at least one.
  final int packages;

  /// Whether "Noch etwas" confirmed them: the product joins a collection.
  final bool collectsMore;
}

/// Open the product editor, then come back to the page with [packages].
final class InventoryStockAddEdit extends InventoryStockAddResult {
  /// Creates the result.
  const new(this.packages);

  /// Number of packages picked so far.
  final int packages;
}

/// Eat the product instead of putting it into the Vorrat.
final class InventoryStockAddEat extends InventoryStockAddResult {
  /// Creates the result.
  const new();
}

/// Put [packages] packages of the product into the Vorrat and plan it from
/// them for [day].
final class InventoryStockAddPlan extends InventoryStockAddResult {
  /// Creates the result.
  const new(this.day, this.packages);

  /// The picked day.
  final DateTime day;

  /// Number of packages, at least one.
  final int packages;
}
