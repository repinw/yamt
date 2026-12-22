import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_meal_view_constants.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_keys.dart';

/// The top line of a meal block: the meal's name, a small arrow that says it
/// opens, and [trailing] flush right, so its end meets the end of the bar
/// whatever the name's length. The name shows whole, never broken inside a
/// word; [trailing] stands under it, at the left, when both do not fit in one
/// line.
///
/// The name's text is left out of the semantics, because both callers wrap
/// the heading in a `Semantics` node whose label is the name; the macros and
/// the numbers of [trailing] stay audible.
class DiaryMealBarHeading extends StatelessWidget {
  /// Creates the heading of [meal].
  const new({required this.meal, required this.name, this.trailing, super.key});

  /// The meal time the heading belongs to.
  final MealType meal;

  /// The meal's name.
  final String name;

  /// What stands flush right: the macro line, or the number of an empty meal
  /// time.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // The name and the arrow stand whole at the left, [trailing] at the right
    // end; where both do not fit in one line, [trailing] goes under the name.
    return Wrap(
      key: DiaryMealBarKeys.heading(meal),
      alignment: WrapAlignment.spaceBetween,
      runAlignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xxs,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: KeyedSubtree(
                key: DiaryMealBarKeys.headingName(meal),
                child: ExcludeSemantics(
                  child: Text(
                    name,
                    style: context
                        .graphitNameOn(theme.textTheme.titleSmall)
                        ?.copyWith(color: theme.colorScheme.onSurface),
                  ),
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
        ?trailing,
      ],
    );
  }
}
