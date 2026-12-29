import 'package:meta/meta.dart';

/// The receipt line a search is for, as the search shows it (#350, K97).
@immutable
class ProductSearchReceiptLine {
  /// Creates the line.
  const new({required this.name, required this.quantity, required this.price});

  /// The text printed on the receipt, such as "KOELLN HAFERFL.".
  final String name;

  /// How many, such as "2x".
  final String quantity;

  /// What was paid, with its currency, such as "3,58 €".
  final String price;
}
