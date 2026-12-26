import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

/// What the lines of [runs] that are not "nicht gewogen" take from each item,
/// by item id. Only these take stock away from such a line of another cooking,
/// while it cooks and when it finishes: a "nicht gewogen" one gives way to it.
Map<String, int> cookFirmTakes(Iterable<CookRun> runs) {
  final sums = <String, int>{};
  for (final run in runs) {
    for (final line in run.lines) {
      if (run.isNotWeighed(line.id)) continue;
      if (line.settlement case LineAssigned(:final takes)) {
        for (final take in takes) {
          sums[take.itemId] = (sums[take.itemId] ?? 0) + take.amount;
        }
      }
    }
  }
  return sums;
}
