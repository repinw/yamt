import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_meal_view_constants.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_macro_summary.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_keys.dart';

/// The top line of a meal block: the meal's name, a small arrow that says it
/// opens, and the macros flush right, so their end meets the end of the bar
/// whatever the name's length.
class DiaryMealBarHeading extends StatelessWidget {
  /// Creates the heading of [meal].
  const new({
    required this.meal,
    required this.name,
    required this.macros,
    super.key,
  });

  /// The meal time the heading belongs to.
  final MealType meal;

  /// The meal's name.
  final String name;

  /// Protein, carbs and fat shown at the end; null for a meal without
  /// anything counted.
  final ({double protein, double carbs, double fat})? macros;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final macros = this.macros;
    return Row(
      key: DiaryMealBarKeys.heading(meal),
      children: [
        // One Expanded holds the name and the arrow, so the macro line is
        // flush right whatever the name's width.
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: KeyedSubtree(
                  key: DiaryMealBarKeys.headingName(meal),
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context
                        .graphitNameOn(theme.textTheme.titleSmall)
                        ?.copyWith(color: theme.colorScheme.onSurface),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xxs),
              ExcludeSemantics(
                child: Icon(
                  Icons.chevron_right_rounded,
                  key: DiaryMealBarKeys.headingArrow(meal),
                  size: AppMealView.headingArrow,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (macros != null) ...[
          const SizedBox(width: AppSpacing.md),
          KeyedSubtree(
            key: DiaryMealBarKeys.macroLine(meal),
            child: DiaryMacroSummary(
              protein: macros.protein,
              carbs: macros.carbs,
              fat: macros.fat,
            ),
          ),
        ],
      ],
    );
  }
}
