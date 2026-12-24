import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/widgets/nutrition_facts_rows.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/eat_meal_nutrition.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_label_table.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_l10n.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The rows of the nutrition table of [meal].
List<NutritionFactsRow> eatMealFacts(
  BuildContext context,
  EatMealNutrition meal,
) => nutritionFactsRows(
  context,
  eaten: meal.total,
  per100: meal.per100,
  listed: meal.listed,
  unknownEaten: AppLocalizations.of(context)!.eatPageMealUnknownValue,
  atLeast: meal.incomplete,
);

/// The amounts of the foods of [meal] with their units, such as
/// "200 g + 300 ml".
String eatMealAmounts(AppLocalizations l10n, EatMealNutrition meal) {
  final number = NumberFormat.decimalPattern(l10n.localeName)
    ..maximumFractionDigits = 1;
  return [
    for (final MapEntry(key: unit, value: amount) in meal.amounts.entries)
      // A no-break space keeps the amount and unit on one line when the
      // header wraps under "total".
      number.format(amount) + noBreakSpace + consumedUnitSymbol(l10n, unit),
  ].join(' + ');
}

/// Nutrition label of a whole meal: per 100 g or ml of the meal, and the
/// total of all foods, or one portion of it when the meal makes several.
/// Energy or a macro that one food does not list shows "–"; any other
/// nutrient that a food lacks shows the sum of the others as a minimum.
class EatMealTable extends StatelessWidget {
  /// Creates the table.
  const new({required this.meal, this.portions = 1, super.key});

  /// Key of the table.
  static const tableKey = Key('eat_meal_nutrition_table');

  /// The meal's nutrients.
  final EatMealNutrition meal;

  /// Portions the meal makes; above one the label shows one portion.
  final int portions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final meal = this.meal.perPortion(portions);
    final amounts = eatMealAmounts(l10n, meal);
    final singleUnit = meal.amounts.length == 1
        ? meal.amounts.keys.single
        : ConsumedUnit.grams;

    return EatLabelTable(
      key: tableKey,
      rows: eatMealFacts(context, meal),
      per100Header: meal.per100 == null
          ? null
          : l10n.caloriesEntryPer100Label(consumedUnitSymbol(l10n, singleUnit)),
      eatenHeader: portions > 1
          ? l10n.eatPageMealPerPortion(amounts)
          : l10n.eatPageMealTotal(amounts),
    );
  }
}
