import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_line_states.dart';
import 'package:yamt/features/cookbook_new/presentation/models/recipe_view.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/ingredient_amount_labels.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/ingredient_stock_text.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_line_picture.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// One ingredient of the recipe page: its picture, the amount in bold and
/// the food, and, while the recipe has a cook run, where the line stands in
/// it: "Aus deinem Vorrat gewählt" and how much its Vorrat food holds, "im
/// Einkauf", "weggelassen" (muted) or "zählt nicht mit", or "offen". The
/// picture is the drawn icon of its food, or the picture of the Vorrat item
/// the cook chose for it. The amount is what the run takes when the cook
/// changed it. Without a cook run, the line claims nothing about the Vorrat.
class RecipeIngredientTile extends StatelessWidget {
  /// Creates the tile for [line] with its cook session [state]; a tap calls
  /// [onTap]. Without [showPicture] the tile starts with the text, as for a
  /// recipe idea that has no assignment.
  const new({
    required this.line,
    this.state,
    this.onTap,
    this.showPicture = true,
    super.key,
  });

  /// Key of the tile for the ingredient at [index].
  static ValueKey<String> tileKey(int index) =>
      ValueKey<String>('recipe-ingredient-$index');

  /// The ingredient.
  final RecipeIngredientLine line;

  /// Where the line stands in the cook run; `null` without one, or when the
  /// run took another line at this place.
  final RecipeLineState? state;

  /// Called when the cook taps the tile; `null` turns the tap off.
  final VoidCallback? onTap;

  /// Whether the tile starts with the picture of the line.
  final bool showPicture;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final row = line.row;
    final amount = ingredientAmountLabel(
      l10n,
      _withOwn(row.requirement, state?.own),
    );
    // A line that does not count is still added, so it is not muted.
    final isIgnored =
        line.isIgnored ||
        switch (state) {
          RecipeLineIgnored(notCounted: false) => true,
          _ => false,
        };
    final textStyle = textTheme.bodyLarge?.copyWith(
      color: isIgnored ? colors.muted : colors.ink,
    );
    final stateStyle = textTheme.labelMedium?.copyWith(
      color: colors.muted,
      fontWeight: FontWeight.w600,
    );
    final assigned = state is RecipeLineAssigned ? state : null;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.rule)),
      ),
      child: AppInkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppGraphit.buttonHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Row(
              spacing: AppSpacing.md,
              children: [
                if (showPicture)
                  RecipeLinePicture(
                    line: line.ingredient,
                    icon: line.icon,
                    chosen: switch (assigned) {
                      RecipeLineAssigned(:final item) => item,
                      _ => null,
                    },
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            if (amount != null)
                              TextSpan(
                                text: '$amount ',
                                style: context.graphitNumberOn(textStyle),
                              ),
                            TextSpan(text: row.foodName),
                          ],
                        ),
                        style: textStyle,
                      ),
                      if (assigned != null)
                        Text(l10n.recipeLineFromStockChosen, style: stateStyle),
                    ],
                  ),
                ),
                switch (state) {
                  null => const SizedBox.shrink(),
                  RecipeLineAssigned(:final stock?, :final rest?) => Text(
                    l10n.recipeLineStockAndRest(
                      ingredientStockLabel(l10n, stock.amount, stock.unit),
                      ingredientStockLabel(l10n, rest.amount, rest.unit),
                    ),
                    style: stateStyle,
                  ),
                  RecipeLineAssigned(:final stock?) => IngredientStockText(
                    stock: stock,
                  ),
                  RecipeLineAssigned() => const SizedBox.shrink(),
                  RecipeLineShopping() => Text(
                    l10n.recipeLineShopping,
                    style: stateStyle,
                  ),
                  RecipeLineOpen() => Text(
                    l10n.recipeLineOpen,
                    style: stateStyle,
                  ),
                  RecipeLineIgnored(:final notCounted) => Text(
                    notCounted
                        ? l10n.recipeLineNotCounted
                        : l10n.recipeLineIgnored,
                    style: stateStyle,
                  ),
                },
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// [requirement] with the run's own amount [own] instead of the recipe's;
// a line whose text names no amount takes the unit the cook typed it in.
TemplateIngredientRequirement? _withOwn(
  TemplateIngredientRequirement? requirement,
  RecipeLineOwnAmount? own,
) {
  if (own == null) return requirement;
  final unit = requirement?.unit ?? own.unit;
  if (unit == null) return requirement;
  return TemplateIngredientRequirement(
    amount: own.amount,
    unit: unit,
    name: requirement?.name ?? '',
    countMeasureLabel: requirement?.countMeasureLabel,
  );
}
