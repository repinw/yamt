import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

/// What a change of a line does with its rest on the shopping list.
extension CookRunRestChanges on CookRun {
  /// The run without the rest of the line [lineId] on the shopping list
  /// (`cookRestLineId`); the line then has its whole amount again.
  CookRun withoutRest(String lineId) {
    final rest = cookRestLineId(lineId);
    return lineOf(rest)?.settlement is LineShopping
        ? removeLine(rest).withAmount(lineId, null)
        : this;
  }
}
