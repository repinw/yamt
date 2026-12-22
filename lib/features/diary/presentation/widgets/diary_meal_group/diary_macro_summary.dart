import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Protein, carbs and fat of an entry in three fixed columns with whole
/// grams: a muted letter, then the number in its macro colour, with a thin
/// line between the columns. Every row stands its columns at the same place,
/// whatever "Makros immer bunt" says.
class DiaryMacroSummary extends StatelessWidget {
  /// Creates a macro summary.
  const new({
    required this.protein,
    required this.carbs,
    required this.fat,
    super.key,
  });

  /// Protein in grams.
  final double protein;

  /// Carbohydrates in grams.
  final double carbs;

  /// Fat in grams.
  final double fat;

  /// The style of the letters and of the numbers, and the one text scale of
  /// the whole line: capped, so that the row does not decide how large its
  /// numbers are and the columns stay lined up across rows.
  (TextStyle?, TextStyle?, TextScaler) _look(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return (
      style,
      context.graphitRegularNumberOn(style),
      MediaQuery.textScalerOf(context)
          .clamp(maxScaleFactor: AppSizes.macroLineMaxTextScale),
    );
  }

  /// The width of the line at its own text scale, as it is laid out. Every
  /// row gives its numbers at least the width of three digits.
  double naturalWidth(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (style, numberStyle, scaler) = _look(context);
    double widthOf(String text, TextStyle? style) =>
        measureTextWidth(context, text, style, textScaler: scaler);
    final minNumber = widthOf('000', numberStyle);
    final letters = [
      (l10n.caloriesProteinShortLetter, protein),
      (l10n.caloriesCarbsShortLetter, carbs),
      (l10n.caloriesFatShortLetter, fat),
    ];
    return 2 * (2 * AppSpacing.xs + AppSizes.hairline) +
        [
          for (final (letter, grams) in letters)
            widthOf(letter, style) +
                AppSpacing.tight +
                math.max(minNumber, widthOf('${grams.round()}', numberStyle)),
        ].reduce((sum, width) => sum + width);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final (style, numberStyle, scaler) = _look(context);
    final accents = MetricAccentColors.of(context);
    // Every row gives its numbers at least the width of three digits.
    final numberWidth = measureTextWidth(
      context,
      '000',
      numberStyle,
      textScaler: scaler,
    );
    final macros = [
      (l10n.caloriesProteinShortLetter, protein, accents.protein),
      (l10n.caloriesCarbsShortLetter, carbs, accents.carbs),
      (l10n.caloriesFatShortLetter, fat, accents.fat),
    ];
    final separatorKeys = [
      DiaryMealsSectionKeys.macroSeparatorFirst,
      DiaryMealsSectionKeys.macroSeparatorSecond,
    ];

    // The scale-down is a last resort for a row that is narrower than the
    // line at its own size; the rows give the line room, so it keeps its size.
    return Semantics(
      label: l10n.macroGramsSemanticLabel(
        protein.round(),
        carbs.round(),
        fat.round(),
      ),
      child: ExcludeSemantics(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (index, (letter, grams, color)) in macros.indexed) ...[
                if (index > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                    child: SizedBox(
                      key: separatorKeys[index - 1],
                      width: AppSizes.hairline,
                      height: scaler.scale(AppSizes.macroSeparatorHeight),
                      child: ColoredBox(
                        color: theme.colorScheme.outlineVariant,
                      ),
                    ),
                  ),
                Text(letter, style: style, textScaler: scaler),
                const SizedBox(width: AppSpacing.tight),
                // A rare four-digit number widens its column instead of
                // being cut off.
                ConstrainedBox(
                  constraints: BoxConstraints(minWidth: numberWidth),
                  child: Text(
                    // Half-up: from ,5 on the number goes up.
                    '${grams.round()}',
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    softWrap: false,
                    textScaler: scaler,
                    style: numberStyle?.copyWith(color: color),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
