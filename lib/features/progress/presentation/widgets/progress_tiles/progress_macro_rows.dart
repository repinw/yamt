import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/features/progress/domain/progress_trends.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Fett, Kohlenhydrate and Eiweiß below each other, each with its name and
/// its grams.
class ProgressMacroRows extends StatelessWidget {
  /// Creates the rows; [format] turns the grams into text.
  const new({required this.macros, required this.format, super.key});

  /// The grams.
  final ProgressMacros macros;

  /// Formats a number of grams, such as "+4".
  final String Function(double grams) format;

  /// Width that the longest name and grams of three digits need side by side.
  static double minWidth(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return measureTextWidth(
          context,
          l10n.caloriesCarbsLabel,
          _nameStyle(context),
        ) +
        AppSpacing.xs +
        measureTextWidth(
          context,
          l10n.progressGrams('+888'),
          _numberStyle(context),
        );
  }

  static TextStyle? _nameStyle(BuildContext context) =>
      Theme.of(context).textTheme.bodySmall;

  static TextStyle? _numberStyle(BuildContext context) => context
      .graphitRegularNumberOn(Theme.of(context).textTheme.bodySmall)
      ?.copyWith(color: FoodLabelColors.of(context).ink);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = MetricAccentColors.of(context);
    return Column(
      children: [
        for (final (name, color, grams) in [
          (l10n.caloriesFatLabel, colors.fat, macros.fat),
          (l10n.caloriesCarbsLabel, colors.carbs, macros.carbs),
          (l10n.caloriesProteinLabel, colors.protein, macros.protein),
        ])
          MergeSemantics(
            child: Row(
              spacing: AppSpacing.xs,
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: _nameStyle(context)?.copyWith(color: color),
                  ),
                ),
                Text(
                  l10n.progressGrams(format(grams)),
                  style: _numberStyle(context),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
