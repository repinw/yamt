import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';
import 'package:yamt/features/diary/presentation/models/diary_burn_week_balance/diary_balance_formatters.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_food_row.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_macro_summary.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_thumb.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// One food of a combined diary entry: name, macros, kcal, and amount.
class DiaryCombinedFoodRow extends StatelessWidget {
  /// Creates the row.
  const new({required this.food, required this.onTap, super.key});

  /// The food.
  final CalorieEntryBundleComponent food;

  /// Called when the row is tapped; opens the combined entry.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final numberFormat = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toLanguageTag(),
    );
    return DiaryFoodRow(
      thumb: MealThumb.food(food: food),
      name: food.name,
      macros: DiaryMacroSummary(
        protein: food.totalProtein,
        carbs: food.totalCarbs,
        fat: food.totalFat,
      ),
      kcalText: formatDiaryKcal(
        numberFormat,
        food.totalKcal,
        l10n.caloriesUnitKcal,
      ),
      trailingLines: [food.amountLabel],
      onTap: onTap,
    );
  }
}
