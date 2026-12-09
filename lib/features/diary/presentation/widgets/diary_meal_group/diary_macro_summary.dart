import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final numberStyle = context.graphitRegularNumberOn(style);
    final accents = MetricAccentColors.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    // Every row gives its numbers the width of three digits, so the columns
    // stand at the same place in all rows with any font and text size.
    final measure = TextPainter(
      text: TextSpan(text: '000', style: numberStyle),
      textDirection: Directionality.of(context),
      textScaler: scaler,
    )..layout();
    final numberWidth = measure.width;
    measure.dispose();
    final macros = [
      (l10n.caloriesProteinShortLetter, protein, accents.protein),
      (l10n.caloriesCarbsShortLetter, carbs, accents.carbs),
      (l10n.caloriesFatShortLetter, fat, accents.fat),
    ];
    final separatorKeys = [
      DiaryMealsSectionKeys.macroSeparatorFirst,
      DiaryMealsSectionKeys.macroSeparatorSecond,
    ];

    // Scales down only when the name column is too narrow for the columns.
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (index, (letter, grams, color)) in macros.indexed) ...[
            if (index > 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: SizedBox(
                  key: separatorKeys[index - 1],
                  width: AppSizes.hairline,
                  height: scaler.scale(AppSizes.macroSeparatorHeight),
                  child: ColoredBox(color: theme.colorScheme.outlineVariant),
                ),
              ),
            Text(letter, style: style),
            const SizedBox(width: AppSpacing.tight),
            SizedBox(
              width: numberWidth,
              child: Text(
                // Half-up: from ,5 on the number goes up.
                '${grams.round()}',
                textAlign: TextAlign.right,
                maxLines: 1,
                softWrap: false,
                style: numberStyle?.copyWith(color: color),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
