import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient_layout.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient_row.dart';

/// The ingredients of a recipe, a cooking or a meal, the same on every page.
/// All rows share one picture width and one set of macro columns; a thin line
/// parts them.
class AppIngredientRows extends StatelessWidget {
  /// Creates the rows of [ingredients], with [footer] rows below them.
  const new({
    required this.ingredients,
    this.footer = const <Widget>[],
    super.key,
  });

  /// The rows.
  final List<AppIngredient> ingredients;

  /// Further rows below the ingredients, such as the link to add one.
  final List<Widget> footer;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final layout = AppIngredientLayout.of(
        context,
        ingredients,
        constraints.maxWidth,
      );
      final rows = [
        for (final ingredient in ingredients)
          AppIngredientRow(
            key: ingredient.key ?? Key('ingredient_row_${ingredient.id}'),
            ingredient: ingredient,
            layout: layout,
          ),
        for (final row in footer)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: row,
          ),
      ];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, row) in rows.indexed)
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  bottom: index < rows.length - 1
                      ? BorderSide(color: FoodLabelColors.of(context).rule)
                      : BorderSide.none,
                ),
              ),
              child: row,
            ),
        ],
      );
    },
  );
}
