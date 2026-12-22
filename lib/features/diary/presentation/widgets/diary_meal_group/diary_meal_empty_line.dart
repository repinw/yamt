import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_heading.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_keys.dart';

/// A meal time with no entries and no plans as one line: its name, the arrow
/// that says it opens, and "0 / target" at the end, or "0" without a target.
/// The whole line opens the meal page.
class DiaryMealEmptyLine extends StatelessWidget {
  /// Creates the line of [meal].
  const new({
    required this.meal,
    required this.name,
    required this.target,
    required this.onOpen,
    super.key,
  });

  /// The meal time.
  final MealType meal;

  /// The meal's name.
  final String name;

  /// The meal's target kcal, or null without one.
  final int? target;

  /// Opens the page of the meal.
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final format = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toLanguageTag(),
    ).format;
    final target = this.target;
    final number = target == null || target <= 0
        ? format(0)
        : '${format(0)} / ${format(target)}';
    return Semantics(
      button: true,
      label: name,
      onTap: onOpen,
      child: AppInkWell(
        key: DiaryMealBarKeys.emptyLine(meal),
        onTap: onOpen,
        excludeFromSemantics: true,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
          child: DiaryMealBarHeading(
            meal: meal,
            name: name,
            trailing: Text(
              number,
              key: DiaryMealBarKeys.barNumber(meal),
              maxLines: 1,
              style: context
                  .graphitNumberOn(theme.textTheme.labelMedium)
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ),
      ),
    );
  }
}
