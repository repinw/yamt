import 'package:yamt/features/recipes/domain/template_ingredient_quantity.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_units.dart';

/// The name of a food as typed without its amount, and that amount in g or ml.
typedef TypedFoodAmount = ({
  String name,
  double amount,
  TemplateIngredientUnit unit,
});

// Only these units make an amount: "2 Eier", "2 EL Öl" and "Milch 3,5 %" are
// all name.
const _amount = r'(\d+(?:[.,]\d+)?)\s*(kg|g|ml|l)';

final _amountFirst = RegExp('^$_amount\\s+(.+)\$', caseSensitive: false);
final _amountLast = RegExp('^(.+?)\\s+$_amount\$', caseSensitive: false);

/// Reads the amount in g, kg, ml or l that [text] names before or after a
/// food, such as "200g Apfel" or "Milch 1,5 l", with its decimals. Null when
/// [text] names no such amount, or nothing but one.
TypedFoodAmount? readTypedFoodAmount(String text) {
  final trimmed = text.trim();
  final first = _amountFirst.firstMatch(trimmed);
  final last = _amountLast.firstMatch(trimmed);
  final (number, written, name) = first != null
      ? (first[1], first[2], first[3])
      : (last?[2], last?[3], last?[1]);
  if (number == null || written == null || name == null) return null;
  // Number and unit as a recipe line reads them, but not rounded to whole g.
  final quantity = parseTemplateIngredientQuantity(number);
  final conversion =
      templateIngredientUnitConversions[normalizeIngredientToken(written)];
  if (quantity == null || conversion == null) return null;
  // To a thousandth, or "2,01 kg" would not be 2010 g.
  final amount = (quantity * conversion.multiplier * 1000).round() / 1000;
  return amount <= 0
      ? null
      : (name: name, amount: amount, unit: conversion.unit);
}
