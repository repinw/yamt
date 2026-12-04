import 'package:meta/meta.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/'
    'inventory_receipt_group.dart';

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

/// One row of the list of the Vorrat picker.
@immutable
sealed class KochmodusPickerRow {
  /// Creates the row.
  const new();
}

/// A Vorrat item the cook can tap.
final class KochmodusPickerOfferRow extends KochmodusPickerRow {
  /// Creates the row of [offer].
  const new(this.offer);

  /// The item as the picker offers it.
  final KochmodusOffer offer;
}

/// The header of the items of one receipt ("Nach Beleg").
final class KochmodusPickerReceiptRow extends KochmodusPickerRow {
  /// Creates the header of [group].
  const new(this.group);

  /// The receipt.
  final InventoryReceiptGroup group;
}
