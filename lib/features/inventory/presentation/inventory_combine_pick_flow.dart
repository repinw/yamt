import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/eat_meal_nutrition.dart';
import 'package:yamt/features/inventory/domain/eat_portion.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_combine_controller.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_sheet_controller.dart';
import 'package:yamt/features/inventory/presentation/controllers/prepared_meal_selection_controller.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_item_hub_result.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_meal_food_pick.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_l10n.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Picks the foods that join the meal of an item hub, from the hub's item
/// card or from the meal's own add link. The inventory page continues the
/// meal in the selection mode (#654), and the hub of the meal opens again
/// with the amounts entered before.
abstract final class InventoryCombinePickFlow {
  /// Closes the hub of [hubItem] with the foods picked so far and, when
  /// [includesHubItem] is set, what its page has entered.
  static void pick({
    required BuildContext context,
    required WidgetRef ref,
    required InventoryItem hubItem,
    required bool includesHubItem,
  }) {
    // A second tap while the hub closes would pop the page below it.
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) {
      return;
    }
    final page = inventoryItemEatSheetControllerProvider(
      item: hubItem,
      names: eatPortionNames(AppLocalizations.of(context)!),
    );
    Navigator.of(context).pop(
      InventoryItemHubCombine(
        picks: ref.read(inventoryItemCombineControllerProvider(hubItem.id)),
        includesItem: includesHubItem,
        input: includesHubItem ? ref.read(page) : null,
      ),
    );
  }

  /// Starts the selection with the meal of [result], which the hub of the
  /// item [hubItemId] closed with: its foods start selected.
  static void select(
    WidgetRef ref,
    String hubItemId,
    InventoryItemHubCombine result,
  ) {
    final InventoryItemHubCombine(:picks, :includesItem, :input) = result;
    ref
        .read(preparedMealSelectionControllerProvider.notifier)
        .startFrom(
          anchorItemId: hubItemId,
          itemIds: {
            if (includesItem) hubItemId,
            for (final pick in picks)
              if (pick.searchResult == null) pick.item.id,
          },
          catalogFoods: [
            for (final pick in picks)
              if (pick.searchResult case final result?)
                (result: result, request: pick.request),
          ],
          amounts: {
            for (final pick in picks)
              if (pick.searchResult == null)
                pick.item.id: (input: null, request: pick.request),
            if (input != null) hubItemId: (input: input, request: null),
          },
        );
  }

  /// Puts the meal onto the hub of [item], which opens again: the stock foods
  /// [picks] and the catalog [foods] join it, with the amounts [entered]
  /// before. A food takes its usual amount when the entered one cannot be
  /// saved now, such as with less left.
  static void resume({
    required WidgetRef ref,
    required InventoryItem item,
    required EatPortionNames names,
    required List<InventoryItem> picks,
    required List<InventoryMealFoodPick> foods,
    required Map<String, InventoryEnteredAmount> entered,
  }) {
    // The hub's item first: adding the picks moves a later day back to today.
    if (entered[item.id] case (:final input, :final request)) {
      final page = ref.read(
        inventoryItemEatSheetControllerProvider(
          item: item,
          names: names,
        ).notifier,
      );
      if (input != null) page.takeInput(input);
      if (request != null) {
        page.pickAmount(request.inventoryAmount.toDouble());
      }
      page.restartUnsavableInput();
    }
    final combine = ref.read(
      inventoryItemCombineControllerProvider(item.id).notifier,
    );
    for (final pick in picks) {
      final request = entered[pick.id]?.request;
      if (request != null &&
          request.inventoryAmount <= mealFoodMaxAmount(pick)) {
        combine.add(pick, request);
      } else {
        combine.addWithDefaultAmount(pick);
      }
    }
    for (final (:result, :request) in foods) {
      combine.add(result.item, request, searchResult: result);
    }
  }
}
