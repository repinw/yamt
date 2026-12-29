import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_components_list.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_head.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_ingredient.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_ingredient_list.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_meal_missing_row.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// "Zutaten" box of a meal's detail page: every ingredient with its picture
/// and its amount in the whole meal and an x that takes it out again, then
/// the missing recipe ingredients in the low color with links to fill or
/// ignore them, then the ignored ones struck through, which can still be
/// filled or opened again. An ingredient whose label lacks values says so,
/// since the meal's nutrients leave them out.
class EatMealIngredientsBox extends ConsumerWidget {
  /// Creates the box for [meal].
  const new({
    required this.meal,
    required this.onFill,
    required this.onIgnore,
    required this.onUnignore,
    required this.onUnassign,
    super.key,
  });

  /// Key of the x that takes the food of the Vorrat item [itemId] out.
  static ValueKey<String> unassignKey(String itemId) =>
      ValueKey<String>('ingredient_remove_$itemId');

  /// Key of the open row [row].
  static ValueKey<String> openRowKey(String row) =>
      ValueKey<String>('eat_meal_missing_$row');

  /// Key of the ignored row [row].
  static ValueKey<String> ignoredRowKey(String row) =>
      ValueKey<String>('eat_meal_ignored_$row');

  /// Key of "Zutat ergänzen" of the open or ignored row [row].
  static ValueKey<String> fillKey(String row) =>
      ValueKey<String>('eat_meal_fill_$row');

  /// Key of "Nicht mehr ignorieren" of the ignored row [row].
  static ValueKey<String> unignoreKey(String row) =>
      ValueKey<String>('eat_meal_unignore_$row');

  /// Key of the note that the ingredient from the Vorrat item [itemId]
  /// lacks nutrition values.
  static Key incompleteKey(String itemId) =>
      ValueKey('eat_meal_ingredient_incomplete_$itemId');

  /// The meal.
  final PreparedMeal meal;

  /// Fills an open or ignored row from Vorrat foods; null while busy.
  final ValueChanged<String>? onFill;

  /// Ignores an open row; null while busy.
  final ValueChanged<String>? onIgnore;

  /// Opens an ignored row again; null while busy.
  final ValueChanged<String>? onUnignore;

  /// Takes a food out of the meal again; null while busy or once the
  /// ingredients can no longer change.
  final ValueChanged<PreparedMealComponent>? onUnassign;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final icons = ref.watch(itemIconsProvider);
    final onUnassign = this.onUnassign;
    return EatIngredientList(
      key: const Key('eat_meal_ingredients_box'),
      ingredients: eatMealIngredients(l10n, icons, [
        for (final component in meal.components)
          (component: component, amount: null),
      ], onRemove: onUnassign),
      footer: [
        for (final ingredient in meal.pendingRecipeIngredients)
          EatMealMissingRow(
            key: openRowKey(ingredient),
            name: ingredient,
            isIgnored: false,
            fillKey: fillKey(ingredient),
            toggleKey: ValueKey('eat_meal_ignore_$ingredient'),
            onFill: _bind(onFill, ingredient),
            onToggle: _bind(onIgnore, ingredient),
          ),
        for (final ingredient in meal.ignoredPendingRecipeIngredients)
          EatMealMissingRow(
            key: ignoredRowKey(ingredient),
            name: ingredient,
            isIgnored: true,
            fillKey: fillKey(ingredient),
            toggleKey: unignoreKey(ingredient),
            onFill: _bind(onFill, ingredient),
            onToggle: _bind(onUnignore, ingredient),
          ),
      ],
    );
  }

  static VoidCallback? _bind(ValueChanged<String>? action, String row) =>
      action == null ? null : () => action(row);
}

/// The rows of list A for [parts] of a meal, each as [eatMealIngredient]
/// makes it. A Vorrat item that is several foods of the meal gives each of
/// its rows an id of its own. [onRemove] takes a food out again.
List<AppIngredient> eatMealIngredients(
  AppLocalizations l10n,
  KnownItemIcons icons,
  List<({PreparedMealComponent component, double? amount})> parts, {
  ValueChanged<PreparedMealComponent>? onRemove,
}) {
  final ids = eatRowIds([
    for (final part in parts) part.component.inventoryItemId,
  ]);
  return [
    for (final (index, (:component, :amount)) in parts.indexed)
      eatMealIngredient(
        l10n,
        icons,
        component,
        rowId: ids[index],
        amount: amount,
        onRemove: onRemove == null ? null : () => onRemove(component),
      ),
  ];
}

/// The picture of the food [component] of a meal.
EatFoodPicture eatMealFoodPicture(
  KnownItemIcons icons,
  PreparedMealComponent component,
) => eatFoodPicture(
  component.name,
  imageUrl: component.imageUrl,
  icon: icons.shownIcon(
    component.name,
    icons.ofItem(component.inventoryItemId) ??
        component.sourceItemSnapshot.icon,
  ),
);

/// The row of list A for [component] of a meal, with [amount] of it in place
/// of its whole amount. An ingredient whose label lacks values says so.
AppIngredient eatMealIngredient(
  AppLocalizations l10n,
  KnownItemIcons icons,
  PreparedMealComponent component, {
  String? rowId,
  double? amount,
  VoidCallback? onRemove,
}) {
  final itemId = component.inventoryItemId;
  final whole = preparedMealComponentDisplayAmount(component);
  final share = amount == null || whole <= 0 ? 1.0 : amount / whole;
  final label = component.sourceItemSnapshot.nutrition;
  double? value(double total, double? per100) =>
      switch (eatListedValue(total, per100)) {
        final total? => total * share,
        null => null,
      };
  return AppIngredient(
    id: rowId ?? itemId,
    name: component.name,
    picture: eatIngredientPicture(eatMealFoodPicture(icons, component)),
    amount: eatComponentAmount(l10n, amount ?? whole, component.usedUnit),
    kcal: value(component.totalKcal, label?.per100Kcal),
    fat: value(component.totalFat, label?.per100Fat),
    carbs: value(component.totalCarbs, label?.per100Carbs),
    protein: value(component.totalProtein, label?.per100Protein),
    isEstimated: component.sourceItemSnapshot.aiEstimated,
    notes: [
      if (component.hasIncompleteNutrition)
        l10n.eatPageIngredientNutritionIncomplete,
    ],
    noteKey: EatMealIngredientsBox.incompleteKey(itemId),
    buttons: [
      if (onRemove != null)
        (
          key: EatMealIngredientsBox.unassignKey(itemId),
          icon: Icons.close_rounded,
          tooltip: l10n.preparedMealUnassignAction,
          onPressed: onRemove,
        ),
    ],
  );
}
