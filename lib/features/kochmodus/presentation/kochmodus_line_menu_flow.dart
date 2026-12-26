import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/presentation/'
    'prepared_meal_pending_food_flow.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_controller.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_said_controller.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_action_flow.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_estimate_flow.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_line_assign_flow.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_change_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_line_menu_sheet.dart';

/// Does what the cook picked in the menu of a line (`KochmodusLineMenuSheet`).
abstract final class KochmodusLineMenuFlow {
  const new _();

  /// Does [choice] of [line] of the cooking of [target].
  static Future<void> choose(
    BuildContext context,
    KochmodusTarget target,
    KochmodusLineView line,
    KochmodusLineChoice choice,
  ) async {
    final said = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(kochmodusSaidControllerProvider(target).notifier);
    switch (choice) {
      case KochmodusLineChoice.changeAmount:
        await KochmodusActionFlow.weigh(context, target, line);
      case KochmodusLineChoice.swap:
        await KochmodusLineAssignFlow.store(
          context: context,
          target: target,
          line: line,
          answer: KochmodusChange.swap,
        );
      case KochmodusLineChoice.addBack:
        await KochmodusActionFlow.addBack(context, target, line);
      case KochmodusLineChoice.notWeighed:
        await KochmodusEstimateFlow.notWeigh(
          context,
          target,
          line.id,
          store: (controller) =>
              said.leaveOut(controller, line.id, notWeighed: true),
        );
      case KochmodusLineChoice.weighAgain:
        await _weighAgain(context, target, line, said);
      case KochmodusLineChoice.leaveOut:
        await KochmodusActionFlow.run(
          context,
          target,
          (controller) => said.leaveOut(controller, line.id),
        );
    }
  }

  // "Doch wiegen": [line] is as it was before "Nicht wiegen", and the food its
  // estimate put into the Vorrat goes again; where the page does not know the
  // line as it was, it counts again with the food the cook chose. Where there
  // is no such food, or the line was open, the cook picks in "Welches nimmst
  // du?"; closing it leaves the line "nicht gewogen".
  static Future<void> _weighAgain(
    BuildContext context,
    KochmodusTarget target,
    KochmodusLineView line,
    KochmodusSaidController said,
  ) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final cooking = container.read(
      kochmodusControllerProvider(target).notifier,
    );
    if (!said.canWeighAgain(cooking, line.id)) {
      await KochmodusLineAssignFlow.store(
        context: context,
        target: target,
        line: line,
        answer: KochmodusChange.have,
      );
      return;
    }
    final estimates = await KochmodusActionFlow.result(
      context,
      target,
      (controller) => said.weighAgain(controller, line.id),
    );
    for (final itemId in estimates ?? const <String>{}) {
      await PreparedMealPendingFoodFlow.remove(container, itemId);
    }
  }
}
