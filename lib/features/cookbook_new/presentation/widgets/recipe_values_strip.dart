import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/core/widgets/macro_grams.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_values_line.dart';
import 'package:yamt/l10n/app_localizations.dart';

// Values of the usual number of digits, for the places of a waiting strip.
const _usualFacts = NutritionFacts(kcal: 888, protein: 88, carbs: 88, fat: 88);

/// The strip that joins the bottom of the recipe photo: the kcal of one
/// portion in bold, then fat, carbohydrates, and protein. It is a dark surface
/// on a dark and on a light page, because the macro colors do not all read on
/// a light one; on a dark page it is a step lighter than the page. Large text
/// puts the three macros on a line of their own.
class RecipeValuesStrip extends StatelessWidget {
  /// Creates the strip of [facts].
  const new({
    required NutritionFacts this.facts,
    required this.estimated,
    this.valuesKey,
    super.key,
  }) : message = null;

  /// Creates the strip that says [message] in the place of the values, as
  /// high as they are.
  const new message(String this.message, {super.key})
    : facts = null,
      estimated = true,
      valuesKey = null;

  /// One portion; `null` with a [message].
  final NutritionFacts? facts;

  /// Whether an estimate is in [facts], shown with "≈".
  final bool estimated;

  /// Why no values show; `null` with [facts].
  final String? message;

  /// Key of the strip with values.
  final Key? valuesKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark
        ? FoodLabelColors.dark.copyWith(paper: FoodLabelColors.dark.tile)
        : FoodLabelColors.dark;
    return Theme(
      data: theme.copyWith(extensions: [...theme.extensions.values, dark]),
      // The builder reads the dark colors.
      child: Builder(builder: _strip),
    );
  }

  Widget _strip(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    return ColoredBox(
      key: valuesKey,
      color: colors.paper,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppGraphit.recipeValuesStripHeight,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.tight,
          ),
          child: Center(
            child: switch (message) {
              null => _Values(facts: facts!, estimated: estimated),
              final message => Stack(
                alignment: Alignment.center,
                children: [
                  // Laid out but never painted or read out, so the message
                  // is as high as the values.
                  const Visibility(
                    visible: false,
                    maintainSize: true,
                    maintainAnimation: true,
                    maintainState: true,
                    child: _Values(facts: _usualFacts, estimated: true),
                  ),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(color: colors.muted),
                  ),
                ],
              ),
            },
          ),
        ),
      ),
    );
  }
}

class _Values extends StatelessWidget {
  const new({required this.facts, required this.estimated});

  final NutritionFacts facts;
  final bool estimated;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final tones = MacroGrams.textColors(context, palette: colors);
    final kcal = switch (facts.kcal?.round()) {
      final kcal? when estimated => l10n.recipeValuesKcal(kcal),
      final kcal? => l10n.commonKcalValue(kcal),
      null => l10n.productSearchKcal(recipeUnknownValue),
    };
    // Letters and numbers have one size, so a group stands on one baseline.
    final macroStyle = context.graphitRegularNumberOn(textTheme.titleMedium);
    final letterStyle = textTheme.bodyLarge?.copyWith(color: colors.muted);
    final parts = [
      TextSpan(
        text: kcal,
        style: context
            .graphitRegularNumberOn(textTheme.titleLarge)
            ?.copyWith(color: colors.ink),
      ),
      for (final (letter, grams, color) in [
        (l10n.caloriesFatShortLetter, facts.fat, tones.fat),
        (l10n.macroGramsCarbsShort, facts.carbs, tones.carbs),
        (l10n.caloriesProteinShortLetter, facts.protein, tones.protein),
      ])
        TextSpan(
          children: [
            TextSpan(text: '$letter$noBreakSpace', style: letterStyle),
            TextSpan(
              text: grams == null
                  ? recipeUnknownValue
                  : recipeGramsText(l10n, grams),
              style: macroStyle?.copyWith(color: color),
            ),
          ],
        ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final texts = [
          // The kcal never breaks; only one wider than the strip shrinks.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text.rich(parts.first, softWrap: false),
          ),
          for (final part in parts.skip(1)) Text.rich(part),
        ];
        final width = parts.fold(
          AppSpacing.md * (parts.length - 1),
          (width, part) => width + measureLineWidth(context, part),
        );
        // All four apart over the whole width, or else the macros on a line
        // of their own under the kcal.
        if (width <= constraints.maxWidth) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: texts,
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            texts.first,
            Wrap(spacing: AppSpacing.md, children: texts.sublist(1)),
          ],
        );
      },
    );
  }
}
