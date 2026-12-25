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

  /// The lines that are "nicht gewogen" ([cookNotWeighed]), by id.
  Set<String> get notWeighed;

  /// The Fassung the cooking started with, `null` for the Original.
  String? get versionId;

  /// The food that took the place of a line's own, by line id. The line's
  /// text stays as it was.
  Map<String, String> get swaps;

  /// The text of the Original's line that a line of a Fassung comes from, by
  /// line id, `null` for an added line; empty for a cooking of the Original.
  Map<String, String?> get originals;

  /// Every item that search, barcode or AI put into the Vorrat for the run.
  Set<String> get addedItemIds => {
    for (final line in lines) ...line.addedItemIds,
    ...droppedItemIds,
  };

  /// The line [lineId], or `null`.
  CookRunLine? lineOf(String lineId) =>
      lines.firstWhereOrNull((line) => line.id == lineId);

  /// The food that took the place of the line [lineId]'s own, or `null`.
  String? swapOf(String lineId) => swaps[lineId];

  /// The text of the Original's line that the line [lineId] comes from, `null`
  /// when the Original has none. The Original's recipe lines are their own.
  String? originalOf(String lineId) {
    if (versionId != null) return originals[lineId];
    final line = lineOf(lineId);
    return line?.origin == CookLineOrigin.recipe ? line?.text : null;
  }

  /// Whether the line [lineId] is "nicht gewogen" ([notWeighed]).
  bool isNotWeighed(String lineId) => notWeighed.contains(lineId);

  /// Whether the line [lineId] stays "nicht gewogen" when it takes [takes]: it
  /// takes its estimated food and these are the same items again. Another item
  /// is an ordinary pick.
  bool keepsEstimate(String lineId, List<ItemTake> takes) =>
      isNotWeighed(lineId) &&
      lines.any(
        (line) =>
            line.id == lineId &&
            switch (line.settlement) {
              LineAssigned(takes: final old) =>
                old.length == takes.length &&
                    takes.every(
                      (take) => old.any((other) => other.itemId == take.itemId),
                    ),
              _ => false,
            },
      );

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

  /// Whether a line of the recipe or one added while assigning is open or
  /// waits for the shopping. Lines that came in while cooking do not count.
  bool get hasLineToAssign => lines.any(
    (line) =>
        line.origin != CookLineOrigin.cooking &&
        (line.settlement is LineOpen || line.settlement is LineShopping),
  );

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

/// The lines of [lines] that are "nicht gewogen", by id in their order. An
/// ignored line is one when [ids] names it, or without [ids] (a cooking stored
/// by an older app) when its text does not count in the nutrition, such as a
/// pinch of salt ([cookLineNotCounted]). An assigned line is one when [ids]
/// names it and it takes only from foods it put into the Vorrat itself: its
/// estimate, not a pick from the Vorrat.
Set<String> cookNotWeighed(List<CookRunLine> lines, [Set<String>? ids]) =>
    Set.unmodifiable({
      for (final line in lines)
        if (switch (line.settlement) {
          LineIgnored() =>
            ids?.contains(line.id) ?? cookLineNotCounted(line.text),
          LineAssigned(:final takes) =>
            (ids?.contains(line.id) ?? false) &&
                takes.every((take) => line.addedItemIds.contains(take.itemId)),
          LineOpen() || LineShopping() => false,
        })
          line.id,
    });

/// [byLineId] with the ids of [lines] only.
Map<String, T> cookOfLines<T>(
  List<CookRunLine> lines,
  Map<String, T> byLineId,
) => Map.unmodifiable({
  for (final CookRunLine(:id) in lines)
    if (byLineId.containsKey(id)) id: byLineId[id] as T,
});
