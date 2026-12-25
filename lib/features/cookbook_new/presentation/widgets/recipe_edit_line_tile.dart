import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_difference.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_edit_row.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// One ingredient line of "Bearbeiten": its picture, the amount as a button,
/// the food, "statt …" when it differs from the Original, and "Austauschen"
/// and "Entfernen".
class RecipeEditLineTile extends StatelessWidget {
  /// Creates the tile of the line that reads as [parts].
  const new({
    required this.parts,
    required this.picture,
    required this.change,
    required this.onAmount,
    required this.onSwap,
    required this.onRemove,
    this.amountKey,
    super.key,
  });

  /// What the line reads as.
  final RecipeEditLineParts parts;

  /// The picture of its food.
  final Widget picture;

  /// How it differs from the Original's line; `null` when it does not.
  final RecipeDifferencePart? change;

  /// Asks for another amount.
  final VoidCallback onAmount;

  /// Asks for another food; `null` shows no "Austauschen".
  final VoidCallback? onSwap;

  /// Takes the line out.
  final VoidCallback onRemove;

  /// Key of the amount button.
  final Key? amountKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final note = switch (change) {
      RecipeAmountChanged(:final originalAmount, :final unit) =>
        l10n.kochmodusTileReplacedState(
          unit == null ? originalAmount : '$originalAmount $unit',
        ),
      RecipeFoodSwapped(:final originalFood, originalAmount: final amount?) =>
        l10n.kochmodusTileReplacedState('$amount $originalFood'),
      RecipeFoodSwapped(:final originalFood) => l10n.recipeRowSwapped(
        originalFood,
      ),
      _ => null,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.rule)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          spacing: AppSpacing.xs,
          children: [
            picture,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      OutlinedButton(
                        key: amountKey,
                        onPressed: onAmount,
                        // A line without an amount can get one.
                        child: Text(parts.amount ?? l10n.eatPageCombineAmount),
                      ),
                      Text(
                        parts.food,
                        style: textTheme.bodyLarge?.copyWith(color: colors.ink),
                      ),
                    ],
                  ),
                  if (note != null)
                    Text(
                      note,
                      style: textTheme.bodySmall?.copyWith(color: colors.muted),
                    ),
                ],
              ),
            ),
            if (onSwap != null)
              IconButton(
                tooltip: l10n.recipeLineSwapAction,
                onPressed: onSwap,
                icon: const Icon(Icons.swap_horiz_rounded),
              ),
            IconButton(
              tooltip: l10n.cookbookRemoveAction,
              onPressed: onRemove,
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
