import 'dart:math' show max;

import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/kochmodus/application/cook_estimate_take.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_controller.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_run_edits.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_rest.dart';

/// The actions only "Vorbereiten" has. Each is one change of the run
/// (`KochmodusController.change`) and returns whether it worked.
extension KochmodusPrepareActions on KochmodusController {
  /// "Nicht wiegen" of the line [lineId] (`cookWithoutWeighing`); where it
  /// keeps no food, an estimate comes behind (`assignEstimate`).
  Future<bool> notWeigh(String lineId) {
    final view = viewWithoutRest(lineId);
    return change(
      (run) => cookWithoutWeighing(
        run.withoutRest(lineId),
        lineId,
        view?.items ?? const {},
        view?.allReservations ?? const {},
      ),
    );
  }

  /// Gives the "nicht gewogen" line [lineId] its estimated food [found], just
  /// put into the Vorrat and asked for [portions]. It takes what it needs now
  /// (`refillTakes`), so "1/2 Zitrone" half of the whole one asked for, and
  /// where [found] cannot say that need, all of it scaled to the portions; it
  /// stays "nicht gewogen". Does nothing and returns `false` when the line no
  /// longer waits for it (`kochmodusAwaitsEstimate`); also when the write
  /// failed. The caller then takes the food out of the Vorrat again.
  /// [onLanding] hears of the line as it is to be stored with the estimate.
  Future<bool> assignEstimate(
    String lineId,
    InventoryItem found, {
    required int portions,
    void Function(CookRunLine line)? onLanding,
  }) async {
    var applied = false;
    final done = await change((run) {
      applied = kochmodusAwaitsEstimate(run, lineId);
      if (!applied) return run;
      final scaled = found.availableAmount * run.portions / portions;
      final next = run
          .addedItem(lineId, found.id)
          .withTakes(lineId, [
            ItemTake(itemId: found.id, amount: max(1, scaled.round())),
          ])
          .withEstimateNotWeighed(lineId);
      final landed = refillTakes(next, lineId, [found.id], found: found);
      onLanding?.call(landed.lineOf(lineId)!);
      return landed;
    });
    return done && applied;
  }

  /// "Auswahl zurücknehmen": the line [lineId] is open again, with the
  /// recipe's food and amount and without its weight; what it held is
  /// released, and the rest it put on the shopping list leaves it.
  Future<bool> unpick(String lineId) => change(
    (run) => run
        .withoutRest(lineId)
        .withTakes(lineId, const [])
        .withAmount(lineId, null)
        .withoutSwap(lineId)
        .weigh(lineId, null),
  );

  /// Adds the lines [texts] of "Zutat hinzufügen"; their ids, `null` when it
  /// failed.
  Future<List<String>?> addLines(List<String> texts) async {
    final lines = [
      for (final text in texts) kochmodusNewLine(text, CookLineOrigin.added),
    ];
    return await change(
          (run) => lines.fold(run, (run, line) => run.addLine(line)),
        )
        ? [for (final line in lines) line.id]
        : null;
  }

  /// "Als eine Zeile": the one line [text] in place of the lines [ids].
  Future<bool> mergeLines(List<String> ids, String text) => change(
    (run) => ids
        .fold(run, (run, id) => run.removeLine(id))
        .addLine(kochmodusNewLine(text, CookLineOrigin.added)),
  );
}
