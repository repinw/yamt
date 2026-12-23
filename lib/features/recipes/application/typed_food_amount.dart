import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

/// The name of a food as typed without its amount, and that amount in g or ml.
typedef TypedFoodAmount = ({
  String name,
  int amount,
  TemplateIngredientUnit unit,
});

// Only these units make an amount: "2 Eier", "2 EL Öl" and "Milch 3,5 %" are
// all name.
const _amount = r'\d+(?:[.,]\d+)?\s*(?:kg|g|ml|l)';

final _amountFirst = RegExp('^($_amount)\\s+(.+)\$', caseSensitive: false);
final _amountLast = RegExp('^(.+?)\\s+($_amount)\$', caseSensitive: false);

/// Reads the amount in g, kg, ml or l that [text] names before or after a
/// food, such as "200g Apfel" or "Milch 1,5 l". Null when [text] names no such
/// amount, or nothing but one.
TypedFoodAmount? readTypedFoodAmount(String text) {
  final trimmed = text.trim();
  final first = _amountFirst.firstMatch(trimmed);
  final last = _amountLast.firstMatch(trimmed);
  final (amount, name) = first != null
      ? (first[1], first[2])
      : (last?[2], last?[1]);
  if (amount == null || name == null) return null;
  // Only the amount: the parser would drop words of the name ("Dose", "groß").
  final read = const TemplateIngredientParser().parseName(amount);
  return read == null
      ? null
      : (name: name, amount: read.amount, unit: read.unit);
}
