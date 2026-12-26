import 'dart:async';
import 'dart:developer' show log;

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/provider/network_connectivity.dart';
import 'package:yamt/features/inventory/domain/cook_line_food.dart';
import 'package:yamt/features/inventory/presentation/models/recipe_food_pick.dart';
import 'package:yamt/features/inventory/presentation/'
    'prepared_meal_pending_food_flow.dart';
import 'package:yamt/features/kochmodus/application/cook_estimate_take.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_controller.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_pick_list.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_prepare_actions.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_run_edits.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_said_controller.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_action_flow.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_pick_flow.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/product_search_hub/domain/recipe_guess_item.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_recipe_food_flow.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';

/// What "Nicht wiegen" asks an estimate for: the `line` as it was then, and the
/// `portions` of the cooking then.
typedef KochmodusEstimateAsk = ({KochmodusLineView line, int portions});

/// "Nicht wiegen": the line is answered at once and counts with an estimate
/// that comes behind it, what "Mit KI schätzen" gives: the plain food of the
/// line, else the AI's estimate, with what the line needs, new in the Vorrat
/// and used up by this cooking. Without a connection, or when the estimate
/// fails, its value stays unknown and nothing asks again.
abstract final class KochmodusEstimateFlow {
  const new _();

  /// "Nicht wiegen" of the line [lineId] of the cooking of [target]: stores it,
  /// with [store] where the page keeps more of it, and starts its estimate.
  /// Returns whether it was stored.
  static Future<bool> notWeigh(
    BuildContext context,
    KochmodusTarget target,
    String lineId, {
    Future<bool> Function(KochmodusController controller)? store,
  }) async {
    // The card moves on and the sheet closes; the app's own context stays.
    final app = Navigator.of(context, rootNavigator: true).context;
    final asked = toEstimate(
      ProviderScope.containerOf(context, listen: false)
          .read(kochmodusControllerProvider(target).notifier)
          .viewWithoutRest(lineId),
      lineId,
    );
    final stored = await KochmodusActionFlow.run(
      context,
      target,
      store ?? (controller) => controller.notWeigh(lineId),
    );
    if (stored && asked != null && app.mounted) {
      unawaited(estimate(app, target, asked));
    }
    return stored;
  }

  /// What "Nicht wiegen" asks an estimate for on the line [lineId], from
  /// [view], the page the change starts from: the page may show the old line
  /// for a moment after. `null` when the line keeps the estimate it has
  /// (`cookWithoutWeighing`), or is gone.
  static KochmodusEstimateAsk? toEstimate(KochmodusView? view, String lineId) {
    final line = view?.lines.firstWhereOrNull((each) => each.id == lineId);
    if (view == null || line == null) return null;
    final after = cookWithoutWeighing(
      view.run,
      lineId,
      view.items,
      view.allReservations,
    );
    return after.lineOf(lineId)?.settlement is LineAssigned
        ? null
        : (line: line, portions: view.run.portions);
  }

  /// Gets the estimated food of the "nicht gewogen" line of [ask]
  /// ([toEstimate]), as long as nothing answers the line otherwise. [app] is
  /// a context that outlives the pages of the cooking, such as the root
  /// navigator's.
  static Future<void> estimate(
    BuildContext app,
    KochmodusTarget target,
    KochmodusEstimateAsk ask,
  ) async {
    final asked = ask.line;
    final container = ProviderScope.containerOf(app, listen: false);
    final provider = kochmodusControllerProvider(target);
    // The page may go while the estimate is on its way.
    final alive = container.listen(provider, (_, _) {});
    try {
      final offline = container.listen(deviceOfflineProvider.future, (_, _) {});
      try {
        if (await offline.read()) return;
      } finally {
        offline.close();
      }
      final view = container.read(provider).value;
      if (view == null || !app.mounted) return;
      final args = KochmodusPickFlow.args(
        view,
        asked,
        // Without a need of its own, the amount the page suggests ("≈ 3 g").
        need:
            kochmodusPickNeed(asked, keep: false) ??
            (asked.needsOtherFood ? null : asked.suggestedNeed),
      );
      final food = args.initialQuery?.trim() ?? '';
      if (food.isEmpty) return;
      final swap = view.run.swapOf(asked.id);
      final ingredient = swap == null
          ? asked.text
          : cookLineWithFood(asked.text, swap);
      final found = await estimateProductSearchHubRecipeFood(
        app,
        args: args,
        food: food,
        description: recipeGuessDescription(food, ingredient),
        ingredient: ingredient,
      );
      final pick = found.pick;
      if (pick is! RecipeFoodNew) {
        // Only the type: the error can quote a name (GF14).
        log(
          'Estimate failed: ${found.error.runtimeType}',
          name: 'KochmodusEstimateFlow',
        );
        return;
      }
      // Nothing goes into the Vorrat for a line answered meanwhile.
      final now = container.read(provider).value;
      if (now == null ||
          now.ended ||
          !kochmodusAwaitsEstimate(now.run, asked.line.id) ||
          !app.mounted) {
        return;
      }
      final added = await PreparedMealPendingFoodFlow.add(
        app,
        pick.food,
        neverStocked: true,
      );
      final item = added.item;
      if (item == null) return;
      final said = container.read(
        kochmodusSaidControllerProvider(target).notifier,
      );
      final taken = await container
          .read(provider.notifier)
          .assignEstimate(
            asked.line.id,
            item,
            portions: ask.portions,
            onLanding: (line) => said.estimateLands(asked.line.id, line),
          );
      if (!taken) {
        await PreparedMealPendingFoodFlow.remove(container, item.id);
      }
    } finally {
      alive.close();
    }
  }
}
