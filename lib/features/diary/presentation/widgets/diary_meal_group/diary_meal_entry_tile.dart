import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';
import 'package:yamt/features/diary/presentation/models/diary_burn_week_balance/diary_balance_formatters.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_food_row.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_macro_summary.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_portion_formatter.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_thumb.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// One logged food: image, name, macros, kcal, and amount.
class DiaryMealEntryTile extends StatelessWidget {
  /// Creates a diary entry row.
  const new({
    required this.entry,
    required this.onTap,
    this.count = 1,
    this.countLabel,
    this.expanded,
    this.tag,
    this.portionText,
    this.figuresGap = AppSpacing.md,
    super.key,
  });

  /// Entry to display, or the combined entry of a merged group.
  final DiaryMealEntry entry;

  /// How many logged entries the row stands for.
  final int count;

  /// What the count badge reads aloud; defaults to "N entries".
  final String? countLabel;

  /// Expansion state of a merged group; `null` for a single entry.
  final bool? expanded;

  /// Called when the row is tapped.
  final VoidCallback onTap;

  /// Shown under the macros, for example the Meal Prep tag of a plan.
  final Widget? tag;

  /// The amount text instead of the one stored with [entry].
  final String? portionText;

  /// The room between the name column and the kcal and amount.
  final double figuresGap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final numberFormat = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toLanguageTag(),
    );
    final portionText =
        this.portionText ?? formatDiaryMealPortionLabel(context, entry);

    return Material(
      key: DiaryMealsSectionKeys.entryTile(entry.id),
      color: Colors.transparent,
      child: DiaryFoodRow(
        thumb: KeyedSubtree(
          key: DiaryMealsSectionKeys.rowImage(entry.id),
          child: MealThumb(entry: entry, heroEnabled: count == 1),
        ),
        name: entry.name,
        // A reminder has no macros to sum up.
        macros: entry.nutritionPending
            ? null
            : DiaryMacroSummary(
                protein: entry.totalProtein,
                carbs: entry.totalCarbs,
                fat: entry.totalFat,
              ),
        tag: tag,
        kcalText: entry.nutritionPending
            ? l10n.diaryPlanNutritionPending
            : entry.nutritionEstimated
            ? l10n.diaryEntryKcalEstimated(
                numberFormat.format(entry.totalKcal.round()),
              )
            : formatDiaryKcal(
                numberFormat,
                entry.totalKcal,
                l10n.caloriesUnitKcal,
              ),
        amount: portionText,
        count: count,
        countLabel: countLabel ?? l10n.diaryMealEntryCount(count),
        expanded: expanded,
        figuresGap: figuresGap,
        onTap: onTap,
      ),
    );
  }
}
