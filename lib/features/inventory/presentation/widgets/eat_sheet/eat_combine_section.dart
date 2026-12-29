import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/utils/decimal_mark.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient.dart';
import 'package:yamt/features/inventory/domain/eat_meal_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_policy.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_combine_controller.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_sheet_controller.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_sheet_state.dart';
import 'package:yamt/features/inventory/presentation/inventory_amount_unit_l10n.dart';
import 'package:yamt/features/inventory/presentation/inventory_combine_pick_flow.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_item_hub_result.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_combine_row.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_ingredient.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_ingredient_list.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_row_amount_field.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_l10n.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_text_link.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Hub section of a meal: [hubItem] logged together with other foods.
///
/// Shows one row per food with its amount and calories, and a link to add
/// more. The hub's item card picks the first foods. A tap on a row or its
/// amount opens the field to type the amount. The hub item's row drives the
/// hub's own amount. The hub item can leave the meal like any other food.
class EatCombineSection extends ConsumerStatefulWidget {
  /// Creates the section.
  const new({
    required this.hubItem,
    required this.onRemoveHubItem,
    this.includesHubItem = true,
    super.key,
  });

  /// Key of the link that adds a food.
  static const addKey = Key('ingredient_add');

  /// Key of the tappable amount in the row of the food [itemId].
  static Key amountKey(String itemId) => Key('ingredient_amount_$itemId');

  /// Key of the amount field in the row of the food [itemId].
  static Key amountFieldKey(String itemId) =>
      Key('ingredient_amount_field_$itemId');

  /// The hub's item.
  final InventoryItem hubItem;

  /// Whether the hub's item is part of the meal.
  final bool includesHubItem;

  /// Called when the user takes the hub's item out of the meal.
  final VoidCallback onRemoveHubItem;

  @override
  ConsumerState<EatCombineSection> createState() => _EatCombineSectionState();
}

class _EatCombineSectionState extends ConsumerState<EatCombineSection> {
  // One row is open at a time. Each opening gets a new field.
  String? _openId;
  var _field = GlobalKey<EatRowAmountFieldState>();

  InventoryItem get hubItem => widget.hubItem;

  InventoryItemEatSheetControllerProvider get _hubProvider =>
      inventoryItemEatSheetControllerProvider(
        item: hubItem,
        names: eatPortionNames(AppLocalizations.of(context)!),
      );

  InventoryItemCombineControllerProvider get _combineProvider =>
      inventoryItemCombineControllerProvider(hubItem.id);

  // A hub item that left the meal can come back as a picked food.
  bool get _isHubOpen => widget.includesHubItem && _openId == hubItem.id;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final picks = ref.watch(_combineProvider);
    final icons = ref.watch(itemIconsProvider);
    return EatIngredientList(
      ingredients: [
        if (widget.includesHubItem)
          _hubRow(ref.watch(_hubProvider), icons, l10n),
        for (final pick in picks) _pickRow(pick, icons, l10n),
      ],
      footer: [
        EatTextLink(
          buttonKey: EatCombineSection.addKey,
          label: l10n.eatPageCombineAdd,
          onPressed: _add,
        ),
      ],
    );
  }

  /// Row of the hub's item. Its amount is the page's own and is checked
  /// like there: an invalid amount shows its error once the page confirms.
  AppIngredient _hubRow(
    InventoryItemEatSheetState hubState,
    KnownItemIcons icons,
    AppLocalizations l10n,
  ) {
    final eaten = hubState.nutrition?.eaten;
    // The page's own amount field is hidden in a meal, so its error shows
    // here.
    final error = hubState.amountError(l10n);
    return eatCombineRow(
      l10n,
      icons,
      hubItem,
      amount: hubState.enteredAmountLabel(l10n),
      kcal: eaten?.kcal,
      fat: eaten?.fat,
      carbs: eaten?.carbs,
      protein: eaten?.protein,
      isOpen: _isHubOpen,
      onToggle: () => _toggle(hubItem.id),
      onType: () => _type(hubItem.id),
      onRemove: widget.onRemoveHubItem,
      errorText: _isHubOpen ? null : error,
      editor: inventoryItemUsesFixedCalorieUnit(hubItem)
          ? EatRowAmountField(
              key: _isHubOpen ? _field : null,
              fieldKey: EatCombineSection.amountFieldKey(hubItem.id),
              amount: hubState.amountText,
              unit: hubState.stockUnit(l10n),
              errorText: error,
              onTyped: (text) {
                ref.read(_hubProvider.notifier).setAmountText(text);
                return null;
              },
            )
          : null,
    );
  }

  /// Row of a picked food.
  AppIngredient _pickRow(
    InventoryCombinePick pick,
    KnownItemIcons icons,
    AppLocalizations l10n,
  ) {
    final id = pick.item.id;
    // Only foods counted in grams or milliliters take an amount here.
    final unit = defaultMealFoodAmount(pick.item) == null
        ? null
        : pick.item.amountUnit;
    final isOpen = _openId == id;
    final label = pick.item.nutrition;
    final component = pick.component;
    return eatCombineRow(
      l10n,
      icons,
      pick.item,
      amount: localizeDecimalMark(component.amountLabel, l10n.localeName),
      kcal: eatListedValue(component.totalKcal, label?.per100Kcal),
      fat: eatListedValue(component.totalFat, label?.per100Fat),
      carbs: eatListedValue(component.totalCarbs, label?.per100Carbs),
      protein: eatListedValue(component.totalProtein, label?.per100Protein),
      isOpen: isOpen,
      onToggle: () => _toggle(id),
      onType: () => _type(id),
      onRemove: () => ref.read(_combineProvider.notifier).remove(id),
      errorText: null,
      editor: unit == null
          ? null
          : EatRowAmountField(
              key: isOpen ? _field : null,
              fieldKey: EatCombineSection.amountFieldKey(id),
              amount: '${pick.request.inventoryAmount}',
              unit: unit.localizedName(l10n),
              keepAmount: () {
                final combine = ref.read(_combineProvider.notifier);
                return () => combine.putBack(pick);
              },
              onTyped: (text) =>
                  ref.read(_combineProvider.notifier).setAmountText(id, text)
                  ? null
                  : eatRowAmountRefusal(
                      l10n,
                      text,
                      // A food found by search does not lie in the Vorrat.
                      takesStock: pick.searchResult == null,
                      max: mealFoodMaxAmount(pick.item),
                      unit: unit.localizedName(l10n),
                    ),
            ),
    );
  }

  void _toggle(String id) => _openId == id ? _show(null) : _show(id);

  /// Opens the row of [id] to type its amount.
  void _type(String id) =>
      _openId == id ? _field.currentState?.focus() : _show(id);

  /// Opens the row of [id], or closes all rows for null.
  void _show(String? id) => setState(() {
    _openId = id;
    _field = GlobalKey<EatRowAmountFieldState>();
  });

  void _add() => InventoryCombinePickFlow.pick(
    context: context,
    ref: ref,
    hubItem: hubItem,
    includesHubItem: widget.includesHubItem,
  );
}
