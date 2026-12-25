import 'package:yamt/features/inventory/domain/inventory_item.dart';

/// One Vorrat item as the picker of a line offers it, in the item's unit
/// and scale: what it still has for the line (`available`), what other
/// runs and the run's other lines took (`reserved`, "verplant"), what the
/// line needs from it (`needed`, at most `available` for a guessed weight,
/// `null` when its unit cannot supply the line), what is missing when it
/// alone fills the line (`missing`, "fehlt"), and whether it has nothing left
/// for the line (`held`). A line without a need holds no item.
typedef KochmodusOffer = ({
  InventoryItem item,
  int available,
  int reserved,
  int? needed,
  int missing,
  bool held,
});

/// What the Vorrat picker of one line offers: the foods whose name resembles
/// the line, best first (`matches`, "Passt vielleicht"), and every other food
/// of the Vorrat (`rest`, "Alles im Vorrat").
typedef KochmodusPickerOffers = ({
  List<KochmodusOffer> matches,
  List<KochmodusOffer> rest,
});

/// What the cook picked in "Welches nimmst du?": the Vorrat `items` he took
/// (`fromStock`), or the one food just added to the Vorrat for this pick.
/// `name` is what the row he tapped showed.
typedef KochmodusPicked = ({
  List<InventoryItem> items,
  String name,
  bool fromStock,
});
