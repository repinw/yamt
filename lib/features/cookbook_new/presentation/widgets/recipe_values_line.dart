import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/widgets/macro_grams.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// What stands where nobody knows the value.
const recipeUnknownValue = '–';

/// The energy [kcal] as the values of a recipe say it, with "≈" while
/// [estimated], on one line.
String recipeKcalText(
  AppLocalizations l10n,
  double kcal, {
  required bool estimated,
}) => keepTogether(
  estimated
      ? l10n.recipeValuesKcal(kcal.round())
      : l10n.commonKcalValue(kcal.round()),
);

/// [grams] in whole grams with its unit, on one line.
String recipeGramsText(AppLocalizations l10n, double grams) {
  final number = NumberFormat.decimalPattern(l10n.localeName)
    ..maximumFractionDigits = 0;
  return keepTogether('${number.format(grams)} ${l10n.caloriesUnitGram}');
}

/// [text] as blank places of about its width that break where it does, so
/// a text that is still to come keeps its height.
String recipeBlankText(String text) =>
    text.replaceAll(RegExp('[^ ]'), _figureSpace);

// As wide as a digit, and no line breaks at it.
const _figureSpace = '\u2007';

/// The kcal, fat, carbohydrates, and protein of one portion on one line,
/// which breaks only between the four; an unknown one as "–". The macro
/// numbers are in their fixed colors, the letters are not.
class RecipeValuesLine extends StatelessWidget {
  /// Creates the line for [facts].
  const new({required this.facts, required this.estimated, super.key});

  /// One portion.
  final NutritionFacts facts;

  /// Whether an estimate is in [facts], shown with "≈".
  final bool estimated;

  /// The style the line is written in.
  static TextStyle? styleOf(BuildContext context) =>
      Theme.of(context).textTheme.bodyLarge
          ?.copyWith(color: FoodLabelColors.of(context).ink);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = styleOf(context);
    final muted = style?.copyWith(color: FoodLabelColors.of(context).muted);
    final tones = MacroGrams.textColors(context);
    final kcal = switch (facts.kcal) {
      final kcal? => recipeKcalText(l10n, kcal, estimated: estimated),
      null => keepTogether('$recipeUnknownValue ${l10n.caloriesUnitKcal}'),
    };
    return Wrap(
      spacing: AppSpacing.md,
      children: [
        Text(kcal, style: context.graphitNumberOn(style)),
        for (final (letter, grams, color) in [
          (l10n.caloriesFatShortLetter, facts.fat, tones.fat),
          (l10n.macroGramsCarbsShort, facts.carbs, tones.carbs),
          (l10n.caloriesProteinShortLetter, facts.protein, tones.protein),
        ])
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '$letter$noBreakSpace', style: muted),
                TextSpan(
                  text: grams == null
                      ? recipeUnknownValue
                      : recipeGramsText(l10n, grams),
                  style: context
                      .graphitRegularNumberOn(style)
                      ?.copyWith(color: color),
                ),
              ],
            ),
            style: style,
          ),
      ],
    );
  }
}
