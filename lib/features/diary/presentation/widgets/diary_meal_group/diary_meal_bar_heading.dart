import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_meal_view_constants.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_keys.dart';

/// The top line of a meal block: the meal's name, a small arrow that says it
/// opens, and [trailing] flush right, so its end meets the end of the bar
/// whatever the name's length. The name shows in full over as many lines as
/// it needs.
class DiaryMealBarHeading extends StatelessWidget {
  /// Creates the heading of [meal].
  const new({
    required this.meal,
    required this.name,
    this.trailing,
    super.key,
  });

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
        if (trailing case final trailing?) ...[
          const SizedBox(width: AppSpacing.md),
          trailing,
        ],
      ],
    );
  }
}
