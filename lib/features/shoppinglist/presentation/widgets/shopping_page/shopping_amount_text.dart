import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_amount_line.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_planned_meal_text.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// How much of [item] to buy: "2×", "500 g" or "2 × 500 g", on one line;
/// empty for one piece without an amount.
String shoppingAmountText(AppLocalizations l10n, ShoppingListItem item) {
  final (:count, :note) = shoppingAmountOf(item);
  return keepTogether(switch ((count, note)) {
    (null, null) => '',
    (null, final note?) => note,
    (final count?, null) => l10n.shoppingListQuantity(count),
    (final count?, final note?) => l10n.shoppingListQuantityOfNote(count, note),
  });
}

/// What stands under the name of [item] "Im Laden": brand, a note that is no
/// amount, and the planned meal; empty without any of them.
String shoppingDetailsText(
  BuildContext context,
  ShoppingListItem item, {
  required DateTime now,
}) {
  final (:brand, :note, :plannedFor) = shoppingDetailsOf(item);
  return [
    if (brand != null && brand.isNotEmpty) brand,
    if (note != null && note.isNotEmpty) keepNumbersWithUnits(note),
    if (plannedFor != null)
      shoppingPlannedForText(context, plannedFor, now: now),
  ].join(AppLocalizations.of(context)!.shoppingDetailSeparator);
}
