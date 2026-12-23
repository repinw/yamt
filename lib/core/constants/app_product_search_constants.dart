/// Sizes of the product search page.
abstract final class AppProductSearch {
  /// Edge of the picture at the left of a food row.
  static const double pictureSize = 40;

  /// Diameter of the plus of a food row; its tap area is larger.
  static const double plusSize = 44;

  /// Least diameter of the count in the collection bar.
  static const double countSize = 28;

  /// Least height of a food row.
  static const double rowMinHeight = 56;

  /// The widest value a column of F, KH or E holds; it sets its width.
  static const double widestMacroValue = 88.8;

  /// Above this text scale the scan button drops its word, so the search
  /// field keeps room, the two bottom actions stack icon over label, and a
  /// row's kcal stand below its name.
  static const double largeTextScale = 1.3;
}
