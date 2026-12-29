import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/router/fade_page_route.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/inventory/domain/inventory_stock_count.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_item_eat_sheet_result.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_meal_food_pick.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_action_card.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/inventory_item_eat_sheet_body.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'manual_product_weight_input.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_editor_flow.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Key of the edit line on the eat page of a picked food.
const productSearchHubEatPageEditKey = Key('product_search_hub_eat_page_edit');

const _mealFoodIds = Uuid();

/// Shows the eat page for a food picked for a meal. "Bearbeiten" there opens
/// the editor and comes back to the eat page with the edited food.
///
/// Returns the food with the entered amount as `pick`, which is null when
/// the user closes the page; `result` then holds the last edit. The food
/// gets a new id: a recent item keeps the id of its stock item, which may
/// already be part of the meal.
Future<
  ({InventoryMealFoodPick? pick, InventoryReceiptManualProductResult result})
>
pickProductSearchHubMealFood({
  required BuildContext context,
  required ProductSearchHubRouteArgs args,
  required InventoryReceiptManualProductResult result,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final picked = await _eatWithEdit(
    context: context,
    args: args,
    result: result.withItem(result.item.copyWith(id: _mealFoodIds.v4())),
    page: (item) =>
        _EditableEatPage(item: item, confirmLabel: l10n.eatPageCombineAddFood),
  );
  final eat = picked.eat;
  return (
    pick: eat == null ? null : (result: picked.result, request: eat.request),
    result: picked.result,
  );
}

/// Shows the eat page for a food picked in the diary. "Bearbeiten" there
/// opens the editor and comes back to the eat page with the edited food.
///
/// Returns the food with the entered eat request. One food is logged per
/// pick (#519). When the user closes the page, `closed` is true and the
/// result holds the last edit. `toStock` is true when the user puts the food
/// into the Vorrat instead of eating it, which [canStore] offers. [loggedAt]
/// replaces the route's preselected day, and [mealType] its meal. With
/// [plans], the page's button says "Einplanen" and the food is planned for its
/// day, also for today. With [collects] it says "Hinzufügen" (K52). The page
/// starts with the [typed] amount (K62). With [offersMore] it has "Noch
/// etwas", and the result then joins a collection.
Future<
  ({InventoryReceiptManualProductResult result, bool closed, bool toStock})
>
eatProductSearchHubDiaryFood({
  required BuildContext context,
  required ProductSearchHubRouteArgs args,
  required InventoryReceiptManualProductResult result,
  DateTime? loggedAt,
  MealType? mealType,
  bool canStore = true,
  bool plans = false,
  bool collects = false,
  bool offersMore = false,
  CollectedMeasure? typed,
}) async {
  final picked = await _eatWithEdit(
    context: context,
    args: args,
    // A food without a package size counts in the typed unit too.
    result: typed == null
        ? result
        : result.withItem(result.item.withWeightUnitWithoutPackage(typed.unit)),
    page: (item) => _EditableEatPage(
      item: item,
      initialInventoryAmount: collectedStartAmount(item, typed),
      initialLoggedAt: loggedAt ?? args.preselectedLoggedAt,
      initialMealType: mealType ?? args.preselectedMealType,
      canStore: canStore,
      plansOnly: plans,
      collects: collects,
      offersMore: offersMore,
    ),
  );
  final eat = picked.eat;
  if (eat == null) {
    return (
      result: picked.result,
      closed: !picked.toStock,
      toStock: picked.toStock,
    );
  }
  final eaten = typed == null
      ? picked.result
      : _sizedToEaten(picked.result, eat.request.inventoryAmount, typed.unit);
  return (
    result: eaten.withEatRequest(eat.request),
    closed: false,
    toStock: false,
  );
}

// The saved item takes its unit from a package size, so a food without one is
// sized to what is eaten, like every food made only to be eaten (K54).
InventoryReceiptManualProductResult _sizedToEaten(
  InventoryReceiptManualProductResult result,
  int amount,
  InventoryAmountUnit unit,
) =>
    (result.item.weight ?? '').isNotEmpty ||
        // A count of pieces is no weight.
        result.item.amountUnit == InventoryAmountUnit.piece
    ? result
    : result.withItem(stockItemWithPackWeight(result.item, amount, unit));

typedef _EatWithEditResult = ({
  InventoryReceiptManualProductResult result,
  InventoryItemEatSheetResult? eat,
  bool toStock,
});

/// Loops between the eat page and the editor until the user eats on the
/// page, puts the food into the Vorrat (`toStock`), or closes it. Without
/// `eat`, the food was not eaten; the result still holds the last edit.
Future<_EatWithEditResult> _eatWithEdit({
  required BuildContext context,
  required ProductSearchHubRouteArgs args,
  required InventoryReceiptManualProductResult result,
  required Widget Function(InventoryItem item) page,
}) async {
  final shown = await showProductSearchHubPickPage<_EatStep>(
    context: context,
    args: args,
    result: result,
    show: (current) => pushEatPage(
      context,
      current.item,
      FadePageRoute<_EatStep>(builder: (_) => page(current.item)),
    ),
    isEdit: (step) => step is _EatEdit,
  );
  return switch (shown.step) {
    _EatSubmitted(:final result, :final collectsMore) => (
      result: collectsMore ? shown.result.joiningCollection() : shown.result,
      eat: result,
      toStock: false,
    ),
    _EatStore() => (result: shown.result, eat: null, toStock: true),
    null || _EatEdit() => (result: shown.result, eat: null, toStock: false),
  };
}

sealed class _EatStep {
  const new();
}

final class _EatSubmitted extends _EatStep {
  const new(this.result, {this.collectsMore = false});

  final InventoryItemEatSheetResult result;

  /// Whether "Noch etwas" was tapped.
  final bool collectsMore;
}

final class _EatEdit extends _EatStep {
  const new();
}

final class _EatStore extends _EatStep {
  const new();
}

/// Eat page of a picked food with a "Bearbeiten" line. The food has no stock
/// yet, so its amount is open.
class _EditableEatPage extends StatelessWidget {
  const new({
    required this.item,
    this.confirmLabel,
    this.initialInventoryAmount,
    this.initialLoggedAt,
    this.initialMealType,
    this.canStore = false,
    this.plansOnly = false,
    this.collects = false,
    this.offersMore = false,
  });

  final InventoryItem item;
  final String? confirmLabel;
  final num? initialInventoryAmount;
  final DateTime? initialLoggedAt;
  final MealType? initialMealType;
  final bool canStore;
  final bool plansOnly;
  final bool collects;
  final bool offersMore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return InventoryItemEatSheetBody(
      item: item,
      confirmIntent: InventoryItemEatSheetIntent.logOnly,
      initialInventoryAmount: initialInventoryAmount,
      initialLoggedAt: initialLoggedAt,
      initialMealType: initialMealType,
      hasOpenStock: true,
      confirmLabel: confirmLabel,
      plansOnly: plansOnly,
      collects: collects,
      offersPlanDays: true,
      onSubmitted: (result) => Navigator.of(context).pop(_EatSubmitted(result)),
      onCollectMore: offersMore
          ? (result) =>
                Navigator.of(context)
                    .pop(_EatSubmitted(result, collectsMore: true))
          : null,
      onCompleteValues: () => Navigator.of(context).pop(const _EatEdit()),
      onStore: canStore
          ? () => Navigator.of(context).pop(const _EatStore())
          : null,
      footer: EatActionCard(
        title: l10n.eatPageItemTitle,
        actions: [
          (
            key: productSearchHubEatPageEditKey,
            icon: Icons.edit_rounded,
            label: l10n.inventoryReceiptReviewEditAction,
            color: FoodLabelColors.of(context).ink,
            onPressed: () => Navigator.of(context).pop(const _EatEdit()),
          ),
        ],
      ),
    );
  }
}
