import 'package:meta/meta.dart';

/// The names the portion list gives what the food data does not name, and the
/// decimal separator of the number, in the language of the app.
typedef EatPortionNames = ({
  String portion,
  String piece,
  String package,
  String halfPackage,
  String quarterPackage,
  String decimalSeparator,
});

/// A named amount of the portion list, such as "Klein" 90 g.
@immutable
final class EatPortion {
  /// Creates the portion.
  const new({required this.name, required this.amount, this.isPackage = false});

  /// The name the list shows and the diary counts in.
  final String name;

  /// What one holds, in grams or milliliters.
  final double amount;

  /// Whether it is a package or a share of one.
  final bool isPackage;

  @override
  bool operator ==(Object other) =>
      other is EatPortion &&
      other.name == name &&
      other.amount == amount &&
      other.isPackage == isPackage;

  @override
  int get hashCode => Object.hash(name, amount, isPackage);
}
