import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/core/widgets/app_meal_chips.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/features/calories/domain/diary_day_window.dart';
import 'package:yamt/features/calories/presentation/widgets/diary_plan_days_grid.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Asks on which days to plan the food named [name] with the arrow of the
/// eat page: the days from [today] to the last day that can be planned. The
/// day, meal and amount come from the eat page. Resolves with the picked days
/// in order, or null when the sheet closes without a confirm.
///
/// The sheet saves nothing, so it has no errors to show; the page that
/// opened it saves the plans.
Future<List<DateTime>?> showEatPlanDaysSheet(
  BuildContext context, {
  required String name,
  required DateTime today,
}) {
  return showAppSheet<List<DateTime>>(
    context,
    builder: (_) => EatPlanDaysSheet(name: name, today: today),
  );
}

/// Opens the same sheet with a choice of the meal below the days, with [meal]
/// picked at first, for a page that has no meal of its own, such as a recipe.
/// Resolves with the picked days in order and the meal, or null when the
/// sheet closes without a confirm. Saves nothing.
Future<({List<DateTime> days, MealType mealType})?> showEatPlanDaysMealSheet(
  BuildContext context, {
  required String name,
  required DateTime today,
  required MealType meal,
}) async {
  var mealType = meal;
  final days = await showAppSheet<List<DateTime>>(
    context,
    builder: (_) => EatPlanDaysSheet(
      name: name,
      today: today,
      meal: (preset: meal, onChanged: (type) => mealType = type),
    ),
  );
  return days == null ? null : (days: days, mealType: mealType);
}

/// The sheet "Für welche Tage?": the day grid, the meal when the opener asks
/// for one, and, fixed at the bottom, the button that plans the picked days.
class EatPlanDaysSheet extends StatefulWidget {
  /// Creates the sheet.
  const new({required this.name, required this.today, this.meal, super.key});

  /// Key of the button that plans the picked days.
  static const confirmKey = Key('eat_plan_days_confirm');

  /// Key of the cell of [day].
  static Key dayKey(DateTime day) =>
      Key('eat_plan_days_${day.year}-${day.month}-${day.day}');

  /// Key of the chip of [type] in the choice of the meal.
  static Key mealKey(MealType type) =>
      ValueKey<String>('recipe-plan-meal-${type.name}');

  /// The name of the food.
  final String name;

  /// The current day, the first one that can be picked.
  final DateTime today;

  /// The choice of the meal: the one picked at first and what hears a new
  /// pick; `null` for no choice.
  final ({MealType preset, ValueChanged<MealType> onChanged})? meal;

  @override
  State<EatPlanDaysSheet> createState() => _EatPlanDaysSheetState();
}

class _EatPlanDaysSheetState extends State<EatPlanDaysSheet> {
  final _days = <DateTime>{};
  late MealType? _mealType = widget.meal?.preset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return AppSheet(
      title: l10n.eatPlanDaysTitle,
      footer: FilledButton(
        key: EatPlanDaysSheet.confirmKey,
        onPressed: _days.isEmpty
            ? null
            : () => Navigator.of(context).pop(_days.toList()..sort()),
        child: Text(l10n.eatPlanDaysConfirm(_days.length)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Text(
            widget.name,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          DiaryPlanDaysGrid(
            today: dateOnly(widget.today),
            selected: _days,
            cellKey: EatPlanDaysSheet.dayKey,
            title: l10n.eatPlanDaysRange(diaryPlanAheadDayCount),
            plain: true,
            onToggle: (day) => setState(
              () => _days.contains(day) ? _days.remove(day) : _days.add(day),
            ),
          ),
          if (_mealType case final mealType?)
            AppMealChips(
              selected: mealType,
              chipKey: EatPlanDaysSheet.mealKey,
              onSelected: (type) {
                setState(() => _mealType = type);
                widget.meal?.onChanged(type);
              },
            ),
        ],
      ),
    );
  }
}
