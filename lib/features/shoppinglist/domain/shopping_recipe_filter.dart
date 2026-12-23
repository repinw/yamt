import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

/// The open entries as the recipe chips filter them.
///
/// - `chips`: the recipes of the open entries, in the order of the list; none
///   means no chips, not even "all".
/// - `picked`: the picked recipe; null for "all".
/// - `entries`: the entries to show.
typedef ShoppingRecipeFilter = ({
  List<String> chips,
  String? picked,
  List<ShoppingListItem> entries,
});

/// Filters the [open] entries by the recipe [picked]. A recipe that no open
/// entry is for any more counts as "all".
ShoppingRecipeFilter shoppingRecipeFilter(
  List<ShoppingListItem> open,
  String? picked,
) {
  final chips = {for (final item in open) ...item.recipes}.toList();
  final shown = chips.contains(picked) ? picked : null;
  return (
    chips: chips,
    picked: shown,
    entries: shown == null
        ? open
        : [
            for (final item in open)
              if (item.recipes.contains(shown)) item,
          ],
  );
}
