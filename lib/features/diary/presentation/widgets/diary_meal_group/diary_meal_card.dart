import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_budget_card_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_keys.dart';

/// The one card of the view "Balken" that holds all meal times. It has the
/// colour, the radius and the side padding of the budget card; thin lines set
/// the meal times in [children] apart. The air around a line belongs to the
/// blocks next to it.
class DiaryMealCard extends StatelessWidget {
  /// Creates the card around [children], the meal times from top to bottom.
  const new({required this.children, super.key});

  /// The block of each meal time.
  final List<Widget> children;

  /// The thin line that sets the block of [meal] apart from the next one.
  static Widget divider(MealType meal) => Divider(
    key: DiaryMealBarKeys.divider(meal),
    height: AppSizes.dividerThickness,
    thickness: AppSizes.dividerThickness,
  );

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: DiaryMealBarKeys.card,
      decoration: BoxDecoration(
        color: FoodLabelColors.of(context).card,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppBudgetCard.padding,
          vertical: AppSpacing.xs,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}
