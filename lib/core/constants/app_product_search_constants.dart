import 'package:yamt/core/constants/app_sizes.dart';

/// Sizes of the product search page.
abstract final class AppProductSearch {
  /// Edge of the picture at the left of a food row.
  static const double pictureSize = 40;

  /// Diameter of the plus of a food row; its tap area is larger.
  static const double plusSize = 44;

  /// Least diameter of the count in the collection bar.
  static const double countSize = 28;

  /// Least height of a food row in the search.
  static const double rowMinHeight = 64;

  /// Height of the picture of a search row, above its kcal bar (K85).
  static const double kcalPictureHeight = 36;

  /// Height of the kcal bar of a search row at the default text size.
  static const double kcalBarHeight = 18;

  /// Corner radius of the picture with its kcal bar.
  static const double kcalPictureRadius = 10;

  /// The kcal the kcal bars of a page are at least wide enough for (K85).
  static const double widestKcal = 888;

  /// The widest value a column of F, KH or E holds; it sets its width.
  static const double widestMacroValue = 88.8;

  /// Above this text scale the scan button drops its word, so the search
  /// field keeps room, the two bottom actions stack icon over label, and a
  /// food row puts its name above its picture (K87).
  static const double largeTextScale = AppSizes.largeTextScale;
}
