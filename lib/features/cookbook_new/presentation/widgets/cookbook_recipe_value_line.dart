import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/core/widgets/app_macro_line.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The kcal of one portion of [values] as the bar under a picture shows them,
/// with "≈" while [isEstimated]; `null`, for no bar, when they are unknown or
/// round to 0.
String? cookbookKcalText(
  AppLocalizations l10n,
  NutritionFacts? values, {
  required bool isEstimated,
}) => switch (values?.kcal?.round()) {
  null || <= 0 => null,
  final kcal when isEstimated => l10n.commonKcalEstimated(kcal),
  final kcal => l10n.commonKcalValue(kcal),
};

/// The macros of one portion under the name of a recipe. The kcal stand in the
/// bar under its picture; the screen reader reads them here, after the name,
/// with "pro Portion", which the bar does not show.
/// Unknown kcal read "kcal offen"; an unknown macro is left out, never 0.
class CookbookRecipeValueLine extends StatelessWidget {
  /// Creates the line of [values]; [kcalText] is what the bar shows.
  const new({required this.values, required this.kcalText, super.key});

  /// What one portion holds; `null` when nothing is known.
  final NutritionFacts? values;

  /// The text of the kcal bar; `null` without a bar.
  final String? kcalText;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      label: switch (kcalText) {
        final kcal? => spokenKcalText(l10n, '$kcal ${l10n.commonPerPortion}'),
        null => null,
      },
      child: _line(context),
    );
  }

  Widget _line(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final NutritionFacts(:kcal, :protein, :carbs, :fat) =
        values ?? const NutritionFacts();
    if (kcal != null && protein != null && carbs != null && fat != null) {
      return AppMacroLine(kcal: null, protein: protein, carbs: carbs, fat: fat);
    }
    // The shared macro line needs all three macros.
    final accents = MetricAccentColors.of(context);
    return Wrap(
      spacing: AppSpacing.md,
      children: [
        if (kcal == null)
          Text(
            l10n.diaryPlanNutritionPending,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: FoodLabelColors.of(context).muted),
          ),
        for (final (letter, grams, color) in [
          (l10n.diaryDashboardMacroFatShort, fat, accents.fat),
          (l10n.diaryDashboardMacroCarbsShort, carbs, accents.carbs),
          (l10n.diaryDashboardMacroProteinShort, protein, accents.protein),
        ])
          if (grams != null) _Macro(letter: letter, grams: grams, color: color),
      ],
    );
  }
}

class _Macro extends StatelessWidget {
  const new({required this.letter, required this.grams, required this.color});

  final String letter;
  final double grams;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final format = NumberFormat(
      '#,##0.#',
      Localizations.localeOf(context).toLanguageTag(),
    );
    return Text.rich(
      TextSpan(
        text: '$letter$noBreakSpace',
        children: [
          TextSpan(
            text: format.format(grams),
            style: context.graphitStrongNumberStyle.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
