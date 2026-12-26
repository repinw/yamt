import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_line_picture.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_amount_text.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// One line of "Für dieses Kochen ändern": its picture, the amount as a
/// button, the food, what the recipe says where the cooking differs, and
/// "Entfernen".
class KochmodusCookingEditRow extends StatelessWidget {
  /// Creates the row of [line].
  const new({
    required this.line,
    required this.onAmount,
    required this.onRemove,
    super.key,
  });

  /// Key of the amount button of the line [lineId].
  static ValueKey<String> amountKey(String lineId) =>
      ValueKey<String>('cooking-edit-amount-$lineId');

  /// Key of "Entfernen" of the line [lineId].
  static ValueKey<String> removeKey(String lineId) =>
      ValueKey<String>('cooking-edit-remove-$lineId');

  /// The line as the cooking will have it.
  final KochmodusLineView line;

  /// Asks for another amount.
  final VoidCallback onAmount;

  /// Takes the line out of the cooking.
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final need = line.need;
    final parsed = line.parsed;
    final noteStyle = textTheme.bodySmall?.copyWith(color: colors.muted);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.rule)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          spacing: AppSpacing.xs,
          children: [
            RecipeLinePicture(
              line: line.namedText,
              icon: line.icon,
              chosen: line.pictureItem,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      OutlinedButton(
                        key: amountKey(line.line.id),
                        onPressed: onAmount,
                        // A line without an amount can get one.
                        child: Text(
                          need == null
                              ? l10n.eatPageCombineAmount
                              : kochmodusNeedText(l10n, need),
                        ),
                      ),
                      Text(
                        need?.name ?? line.namedText,
                        style: textTheme.bodyLarge?.copyWith(color: colors.ink),
                      ),
                    ],
                  ),
                  if (line.swappedFrom case final food?)
                    Text(l10n.recipeRowSwapped(food), style: noteStyle),
                  if (line.replaced && parsed != null)
                    Text(
                      l10n.recipeRowInRecipe(kochmodusNeedText(l10n, parsed)),
                      style: noteStyle,
                    ),
                ],
              ),
            ),
            IconButton(
              key: removeKey(line.line.id),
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
