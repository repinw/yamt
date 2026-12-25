import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/presentation/'
    'prepared_meal_pending_food_flow.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_actions.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_controller.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_action_flow.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_take_flow.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_change_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_pick_sheet.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// "Hab ich", "Austauschen", "Kaufen" or "Weglassen" of one line. No food is
/// ever taken by itself: the cook picks it in "Welches nimmst du?"
/// (`KochmodusPickSheet`). When the one food he picked holds a bit more than
/// the line needs, he is asked how much he takes (`KochmodusTakeFlow`).
abstract final class KochmodusLineAssignFlow {
  const new _();

  /// "Ändern" of [line] of the cooking of [target]: asks what it does ("Zutat
  /// ändern", or "Was hast du da?" while it is open) and stores the answer.
  /// Free cooking has no shopping list, and without [canShop] it is not
  /// offered either: from "Portion" a shopping line would lock "Kochen" and
  /// "Portion". Returns whether the answer was stored; `false` when the cook
  /// backed out, the line is gone or the write failed.
  static Future<bool> assign({
    required BuildContext context,
    required KochmodusTarget target,
    required KochmodusLineView line,
    bool canShop = true,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final view = _viewOf(context, target, line.id);
    if (view == null || view.lines.every((other) => other.id != line.id)) {
      return false;
    }
    final answer = await KochmodusChangeSheet.show(
      context,
      title: line.settlement is LineOpen
          ? l10n.kochmodusAssignTitle
          : l10n.kochmodusChangeTitle,
      line: line.text,
      answers: [
        KochmodusChange.have,
        if (line.settlement is LineOpen) KochmodusChange.swap,
        // A line that came in while cooking is cleared on "Portion", which
        // has no pause for the shopping.
        if (canShop &&
            !view.isFree &&
            !line.isNew &&
            line.settlement is! LineShopping)
          KochmodusChange.shop,
        if (line.settlement is! LineIgnored || line.notCounted)
          KochmodusChange.ignore,
      ],
    );
    if (answer == null || !context.mounted) return false;
    return await store(
      context: context,
      target: target,
      line: line,
      answer: answer,
    );
  }

  /// Stores [answer] for [line] of the cooking of [target]: "Hab ich" and
  /// "Austauschen" pick a food ([have]), "Kaufen" and "Weglassen" settle the
  /// line. [onFood] hears of a picked food once it is stored; [weighed] as
  /// for [have].
  /// Returns whether it was stored; `false` when the cook backed out, the line
  /// is gone or the write failed.
  static Future<bool> store({
    required BuildContext context,
    required KochmodusTarget target,
    required KochmodusLineView line,
    required KochmodusChange answer,
    ValueChanged<KochmodusNewFood>? onFood,
    int? weighed,
  }) async {
    final choice = switch (answer) {
      KochmodusChange.have || KochmodusChange.swap => await have(
        context: context,
        target: target,
        line: line,
        onFood: onFood,
        weighed: weighed,
        swap: answer == KochmodusChange.swap,
      ),
      KochmodusChange.shop => _settled(line.id, const LineShopping()),
      KochmodusChange.ignore => _settled(line.id, const LineIgnored()),
    };
    if (choice == null || !context.mounted) return false;
    return await KochmodusActionFlow.run(context, target, choice);
  }

  /// "Zweite Packung" of [line]: "Welches nimmst du?" for what its items
  /// lack, which keep their place; [onFood] as for [store]. Returns whether
  /// the pick was stored.
  static Future<bool> pickMore({
    required BuildContext context,
    required KochmodusTarget target,
    required KochmodusLineView line,
    ValueChanged<KochmodusNewFood>? onFood,
  }) async {
    final choice = await have(
      context: context,
      target: target,
      line: line,
      onFood: onFood,
      keep: true,
    );
    if (choice == null || !context.mounted) return false;
    return await KochmodusActionFlow.run(context, target, choice);
  }

  // [lineId] goes on the shopping list or is left out ([settlement]).
  static KochmodusLineChoice _settled(
    String lineId,
    LineSettlement settlement,
  ) =>
      (controller) => controller.settle(lineId, settlement);

  /// "Hab ich" of [line] of the cooking of [target], without storing it: the
  /// cook picks in "Welches nimmst du?", and the picked food replaces the
  /// line's foods ("Anderes nehmen"); with [keep] ("Zweite Packung") they
  /// stay and it gives only what is still missing. With [swap]
  /// ("Austauschen"), and in place of the food of a swapped line, the line is
  /// called like the pick. When the line takes
  /// that one food, he may be asked "Wie viel nimmst du?" with the cooking as
  /// it is after the pick (`KochmodusTakeFlow`), unless he typed the grams
  /// [weighed] already, which go in with the food. [onFood] hears of the food
  /// once it is stored.
  ///
  /// Returns the choice to store, `null` when the cook backed out, closed
  /// the question, or the line is gone. A food new to the Vorrat is in it
  /// already then, and leaves it again when the cook closes the question or
  /// the choice fails to store. When the page is gone before it can store the
  /// choice, this flow stores it, with the recipe's amount as if nothing had
  /// been asked, and returns `null`.
  static Future<KochmodusLineChoice?> have({
    required BuildContext context,
    required KochmodusTarget target,
    required KochmodusLineView line,
    ValueChanged<KochmodusNewFood>? onFood,
    int? weighed,
    bool swap = false,
    bool keep = false,
  }) async {
    final lineId = line.id;
    final view = _viewOf(context, target, lineId);
    final before = view?.lines.firstWhereOrNull((other) => other.id == lineId);
    if (before == null) return null;
    final container = ProviderScope.containerOf(context, listen: false);
    final provider = kochmodusControllerProvider(target);
    // The page's controller stays until the pick is stored, also when the
    // page goes while a sheet is open.
    final alive = container.listen(provider, (_, _) {});
    try {
      final picked = await KochmodusPickSheet.show(
        context,
        target: target,
        lineId: lineId,
        keep: keep,
        swap: swap,
      );
      if (picked == null) return null;
      final item = picked.items.first;
      // "Anderes nehmen" on a swapped line takes the new food's name too.
      final renames = swap || (before.swapped && !keep);
      final name = renames ? picked.name : null;
      final ids = [for (final each in picked.items) each.id];
      final others = [
        if (keep)
          for (final take in before.takes)
            if (!ids.contains(take.itemId)) take.itemId,
      ];
      KochmodusLineChoice choice(
        KochmodusTakeAmount? own, {
        int? weighed,
        int? whole,
      }) => KochmodusTakeFlow.told(
        picked.fromStock
            ? (controller) => controller.assignItems(
                lineId,
                [...others, ...ids],
                own: own,
                weighed: weighed,
                swap: name,
                whole: whole,
              )
            : (controller) async {
                final stored = await controller.assignFound(
                  lineId,
                  item,
                  own: own,
                  weighed: weighed,
                  alone: !keep,
                  swap: name,
                  whole: whole,
                );
                if (!stored) {
                  await PreparedMealPendingFoodFlow.remove(container, item.id);
                }
                return stored;
              },
        onFood,
        (lineId: lineId, item: item, fromStock: picked.fromStock),
      );

      // The cooking after the pick holds a new pack and its stock.
      final now = container
          .read(provider.notifier)
          .viewWithoutRest(lineId, swap: name);
      final lineNow = now?.lines.firstWhereOrNull((each) => each.id == lineId);
      final asked = now == null || lineNow == null || !context.mounted
          ? choice(null, weighed: weighed)
          : await KochmodusTakeFlow.taken(
              context,
              view: now,
              line: lineNow,
              // Asked only when the line takes this one food alone.
              items: others.isEmpty ? picked.items : const [],
              weighed: weighed,
              choice: choice,
              swap: swap,
            );
      if (asked == null) {
        if (!picked.fromStock) {
          await PreparedMealPendingFoodFlow.remove(container, item.id);
        }
        return null;
      }
      if (context.mounted) return asked;
      await asked(container.read(provider.notifier));
      return null;
    } finally {
      alive.close();
    }
  }

  // The page with [lineId] decided anew (`viewWithoutRest`): a pick asks for
  // the whole amount of a line with a rest on the shopping list.
  static KochmodusView? _viewOf(
    BuildContext context,
    KochmodusTarget target,
    String lineId,
  ) => ProviderScope.containerOf(
    context,
    listen: false,
  ).read(kochmodusControllerProvider(target).notifier).viewWithoutRest(lineId);
}
