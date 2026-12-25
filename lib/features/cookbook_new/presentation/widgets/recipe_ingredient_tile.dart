import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_line_states.dart';
import 'package:yamt/features/cookbook_new/presentation/models/recipe_view.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/ingredient_amount_labels.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_line_picture.dart';
import 'package:yamt/features/inventory/domain/ingredient_match_lexicon.dart';
import 'package:yamt/features/inventory/domain/ingredient_match_tokens.dart';
import 'package:yamt/features/recipes/domain/cook_line_measure.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// One ingredient of the recipe page: its picture, the amount in bold and
/// the food, and, while the recipe has a cook run, where the line stands in
/// it at its end: "bereit", "im Einkauf", "weggelassen" (muted), "nicht
/// gewogen", or "offen"; at a large text that word stands under the food. Under
/// the food stands "statt …" for a swapped line and
/// "Im Rezept …" for another amount than the recipe's. The picture is the
/// drawn icon of its food, or the picture of the Vorrat item the cook chose
/// for it. Without a cook run, the line claims nothing about the Vorrat.
class RecipeIngredientTile extends StatelessWidget {
  /// Creates the tile for [line] with its cook session [state]; a tap calls
  /// [onTap]. Without [showPicture] the tile starts with the text, as for a
  /// recipe idea that has no assignment.
  const new({
    required this.line,
    this.state,
    this.onTap,
    this.showPicture = true,
    this.isAdded = false,
    this.isOmittedLastTime = false,
    this.below,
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

  /// Called when the cook taps the tile; `null` turns the tap off, and no
  /// arrow shows.
  final VoidCallback? onTap;

  /// Whether the tile starts with the picture of the line.
  final bool showPicture;

  /// Whether the cooking added the line: it is in no recipe, so no
  /// "Im Rezept …" stands under it.
  final bool isAdded;

  /// Whether the last cooking left the line out, in "Wie letztes Mal": it is
  /// struck and says so.
  final bool isOmittedLastTime;

  /// What stands under the food, such as a question about its amount.
  final Widget? below;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final row = line.row;
    final recipeAmount = isAdded
        ? null
        : ingredientAmountLabel(l10n, row.requirement);
    final amount = ingredientAmountLabel(
      l10n,
      _withOwn(row.requirement, state?.own),
    );
    final swappedTo = state?.swappedTo;
    final food = isOmittedLastTime
        ? l10n.recipeVersionLastTimeOmitted(row.foodName)
        : swappedTo ?? row.foodName;
    // A line without an amount may start with a measure in words ("1 Prise"),
    // which is bold like an amount. The text stays as it is.
    final measure = swappedTo != null || isOmittedLastTime
        ? null
        : _endedMeasure(food) ??
              (amount == null ? cookTextMeasure(food)?.measure : null);
    final measureEnd = measure == null
        ? 0
        : food.indexOf(measure) + measure.length;
    // While a cooking runs, the line's state there decides, also for a line
    // the recipe leaves out. A line that does not count is still added, so it
    // is not muted.
    final isIgnored = switch (state) {
      null => line.isIgnored || isOmittedLastTime,
      RecipeLineIgnored(notCounted: false) => true,
      _ => false,
    };
    final textStyle = textTheme.bodyLarge?.copyWith(
      color: isIgnored ? colors.muted : colors.ink,
    );
    final noteStyle = textTheme.bodySmall?.copyWith(color: colors.muted);
    final stateStyle = textTheme.labelMedium?.copyWith(
      color: colors.muted,
      fontWeight: FontWeight.w600,
    );
    final word = switch (state) {
      null => null,
      RecipeLineAssigned(:final stock?, :final rest?) =>
        l10n.recipeLineStockAndRest(
          ingredientStockLabel(l10n, stock.amount, stock.unit),
          ingredientStockLabel(l10n, rest.amount, rest.unit),
        ),
      RecipeLineAssigned() => l10n.recipeRowReady,
      RecipeLineShopping() => l10n.recipeLineShopping,
      RecipeLineOpen() => l10n.recipeLineOpen,
      RecipeLineIgnored(notCounted: true) => l10n.recipeLineNotCounted,
      RecipeLineIgnored() => l10n.recipeLineIgnored,
    };
    final stateWord = word == null ? null : Text(word, style: stateStyle);

    final label = TextSpan(
      children: [
        if (amount != null)
          TextSpan(text: '$amount ', style: context.graphitNumberOn(textStyle)),
        if (measureEnd > 0)
          TextSpan(
            text: food.substring(0, measureEnd),
            style: context.graphitNumberOn(textStyle),
          ),
        TextSpan(text: food.substring(measureEnd)),
      ],
    );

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
            child: LayoutBuilder(
              builder: (context, constraints) {
                // At a large text the word has no room beside the food. Nor
                // at any size where only the word makes the food wrap, which
                // would leave the amount alone above it.
                final wordUnderFood =
                    isLargeText(context) ||
                    (word != null &&
                        _wrapsOnlyBeside(
                          context,
                          label: TextSpan(style: textStyle, children: [label]),
                          word: measureTextWidth(context, word, stateStyle),
                          room:
                              constraints.maxWidth -
                              (showPicture
                                  ? AppGraphit.rowTile + AppSpacing.md
                                  : 0) -
                              (onTap == null
                                  ? 0
                                  : IconTheme.of(context).size! +
                                        AppSpacing.md),
                        ));
                return Row(
                  spacing: AppSpacing.md,
                  children: [
                    if (showPicture)
                      RecipeLinePicture(
                        line: swappedTo ?? line.ingredient,
                        // The stored icon is that of the recipe's own food.
                        icon: swappedTo == null ? line.icon : null,
                        chosen: switch (state) {
                          RecipeLineAssigned(:final item) => item,
                          _ => null,
                        },
                      ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(
                            label,
                            style: isOmittedLastTime
                                ? textStyle?.copyWith(
                                    decoration: TextDecoration.lineThrough,
                                  )
                                : textStyle,
                          ),
                          if (wordUnderFood) ?stateWord,
                          if (swappedTo != null)
                            Text(
                              l10n.recipeRowSwapped(row.foodName),
                              style: noteStyle,
                            ),
                          if (recipeAmount != null && amount != recipeAmount)
                            Text(
                              l10n.recipeRowInRecipe(recipeAmount),
                              style: noteStyle,
                            ),
                          ?below,
                        ],
                      ),
                    ),
                    if (!wordUnderFood) ?stateWord,
                    if (onTap != null)
                      Icon(Icons.chevron_right_rounded, color: colors.muted),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

// Whether [label] fits the [room] of the text on one line, but not once the
// state word, [word] wide, stands beside it.
bool _wrapsOnlyBeside(
  BuildContext context, {
  required InlineSpan label,
  required double word,
  required double room,
}) {
  final width = measureLineWidth(context, label);
  return width <= room && width > room - word - AppSpacing.md;
}

// The measure at the start of [food] that is written with an ending, "1
// Prise(n)" or "1,5 Stange/n", if the app knows its word; else `null`.
String? _endedMeasure(String food) {
  final match = _measureWithEnding.firstMatch(food);
  if (match == null) return null;
  final word = match[2]!;
  final isKnown =
      cookTextStartsWithMeasure(word) ||
      fallbackIngredientMatchLexicon.prefixTokens.contains(
        normalizeIngredientMatchText(word).replaceAll(' ', ''),
      );
  return isKnown ? match[1] : null;
}

final _measureWithEnding = RegExp(
  r'^((?:[\d¼½¾⅓⅔⅛.,/]+\s+)?([a-zA-ZäöüÄÖÜß]+)(?:\(n\)|/n))(?=\s+\S)',
);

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
