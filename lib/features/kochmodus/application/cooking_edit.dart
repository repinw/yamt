import 'dart:math' show max;

import 'package:meta/meta.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/application/cook_estimate.dart';
import 'package:yamt/features/kochmodus/application/cook_line_amount.dart';
import 'package:yamt/features/kochmodus/application/cook_line_parse.dart';
import 'package:yamt/features/kochmodus/application/cook_refill.dart';
import 'package:yamt/features/kochmodus/application/cook_takes.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_rest.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

/// What applying a change of "Für dieses Kochen ändern" needs of the Vorrat.
typedef CookingEditStock = ({
  List<InventoryItem> items,
  Map<String, int> otherReservations,
  TemplateIngredientParser parser,
  CookRefill refill,
});

/// One change of "Für dieses Kochen ändern". It is applied to the run as it is
/// then, also to one another device changed meanwhile, so it keeps quiet about
/// a line that is gone.
@immutable
sealed class CookingEditChange {
  const new();

  /// [run] with this change.
  CookRun apply(CookRun run, CookingEditStock stock);
}

/// The line [lineId] at [amount] in its own unit, or in [unit] when its text
/// names none, for the portions of the run; `null` goes back to the recipe's.
class CookingAmountChange extends CookingEditChange {
  /// Creates the change.
  const new(this.lineId, this.amount, {this.unit});

  /// The line.
  final String lineId;

  /// The amount; `null` for the recipe's.
  final int? amount;

  /// The unit of a line whose text names none.
  final TemplateIngredientUnit? unit;

  @override
  CookRun apply(CookRun run, CookingEditStock stock) {
    if (run.lineOf(lineId) == null) return run;
    // The new amount decides anew, so the rest on the shopping list goes.
    final next = run.withoutRest(lineId).withAmount(lineId, amount, unit: unit);
    final grown = cookGrownEstimate(run, next, lineId, stock.items);
    return cookRefillLine(grown, lineId, stock.refill);
  }
}

/// The line [lineId] leaves: a recipe line is "weggelassen", an added one is
/// taken out, and the rest of it on the shopping list goes too.
class CookingRemoveChange extends CookingEditChange {
  /// Creates the change.
  const new(this.lineId);

  /// The line.
  final String lineId;

  @override
  CookRun apply(CookRun run, CookingEditStock stock) {
    final line = run.lineOf(lineId);
    if (line == null) return run;
    final next = line.origin == CookLineOrigin.recipe
        ? run.settle(lineId, const LineIgnored())
        : run.removeLine(lineId);
    final rest = cookRestLineId(lineId);
    return next.lineOf(rest) == null ? next : next.removeLine(rest);
  }
}

/// The new [line]; no Vorrat food is chosen for it.
class CookingAddChange extends CookingEditChange {
  /// Creates the change.
  const new(this.line);

  /// The line.
  final CookRunLine line;

  @override
  CookRun apply(CookRun run, CookingEditStock stock) =>
      run.lineOf(line.id) == null ? run.addLine(line) : run;
}

/// The run for [portions] portions. Added amounts grow with them, and every
/// line that was not weighed takes again from the same foods; one that needs
/// more than is free for more portions is open again.
class CookingPortionsChange extends CookingEditChange {
  /// Creates the change.
  const new(this.portions);

  /// The portions.
  final int portions;

  @override
  CookRun apply(CookRun run, CookingEditStock stock) {
    final before = run.portions;
    if (before == portions) return run;
    var next = run.copyWith(portions: portions);
    for (final line in run.lines) {
      // A recipe line scales by itself; what the cook added is as written.
      if (line.origin == CookLineOrigin.recipe) continue;
      final parsed = parseKochmodusLine(stock.parser, run, line);
      final need = cookLineNeed(run, line, parsed);
      if (need == null) continue;
      // The part of a piece, not the whole one it is rounded to.
      final count = need.exactQuantity ?? need.amount;
      next = next.withAmount(
        line.id,
        max(need.amount > 0 ? 1 : 0, (count * portions / before).round()),
        unit: parsed == null ? line.amountUnit : null,
      );
    }
    for (final line in run.lines) {
      // A rest goes with its line when that opens.
      if (line.weighed != null || next.lineOf(line.id) == null) continue;
      next = cookGrownEstimate(run, next, line.id, stock.items);
      next = cookRefillLine(next, line.id, stock.refill);
      if (portions > before) next = _openWhenShort(next, line.id, stock);
    }
    return next;
  }

  CookRun _openWhenShort(CookRun run, String id, CookingEditStock stock) {
    final line = run.lineOf(id)!;
    final settlement = line.settlement;
    if (settlement is! LineAssigned) return run;
    final byId = {for (final item in stock.items) item.id: item};
    final held = [for (final take in settlement.takes) ?byId[take.itemId]];
    if (held.isEmpty) return run;
    final need = cookLineNeed(
      run,
      line,
      parseKochmodusLine(stock.parser, run, line),
      firstItem: held.first,
    );
    // A guessed weight takes what there is, and so does a line with its
    // estimated food: nobody asks for it again.
    if (need == null ||
        run.isNotWeighed(id) ||
        (held.length == 1 && cookTakeIsEstimate(run, line, held.single)) ||
        cookTakeGuessed(line, need, held.first)) {
      return run;
    }
    final free = cookLineAvailable(
      run,
      line,
      need,
      held,
      stock.otherReservations,
    );
    return free != null && free < need.amount
        ? run.withTakes(id, const []).withoutRest(id)
        : run;
  }
}
