import 'package:collection/collection.dart';
import 'package:yamt/features/recipes/domain/cook_line_not_counted.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

/// What the lines of a cook run say.
mixin CookRunContents {
  /// The lines, in the recipe's order and then as added.
  List<CookRunLine> get lines;

  /// Items put into the Vorrat for lines that are removed since.
  List<String> get droppedItemIds;

  /// The ignored lines that are "zählt nicht mit", by id.
  Set<String> get notWeighed;

  /// Every item that search, barcode or AI put into the Vorrat for the run.
  Set<String> get addedItemIds => {
    for (final line in lines) ...line.addedItemIds,
    ...droppedItemIds,
  };

  /// The line [lineId], or `null`.
  CookRunLine? lineOf(String lineId) =>
      lines.firstWhereOrNull((line) => line.id == lineId);

  /// Whether the line [lineId] is "zählt nicht mit" ([notWeighed]).
  bool isNotWeighed(String lineId) => notWeighed.contains(lineId);

  /// The ignored lines whose text does not count in the nutrition
  /// ([cookNotWeighed]): what [notWeighed] is for a cooking that says nothing
  /// else.
  Set<String> get notWeighedByText => cookNotWeighed(lines);

  /// How many lines are not settled yet.
  int get openCount =>
      lines.where((line) => line.settlement is LineOpen).length;

  /// How many lines wait for the shopping.
  int get shoppingCount =>
      lines.where((line) => line.settlement is LineShopping).length;

  /// What the run takes from each item, by item id.
  Map<String, int> get reservations {
    final sums = <String, int>{};
    for (final line in lines) {
      if (line.settlement case LineAssigned(:final takes)) {
        for (final take in takes) {
          sums[take.itemId] = (sums[take.itemId] ?? 0) + take.amount;
        }
      }
    }
    return sums;
  }
}

/// The ignored lines of [lines] that are "zählt nicht mit", by id in their
/// order: those in [ids], or without [ids] those whose text does not count in
/// the nutrition, such as a pinch of salt ([cookLineNotCounted]).
Set<String> cookNotWeighed(List<CookRunLine> lines, [Set<String>? ids]) =>
    Set.unmodifiable({
      for (final line in lines)
        if (line.settlement is LineIgnored &&
            (ids?.contains(line.id) ?? cookLineNotCounted(line.text)))
          line.id,
    });
