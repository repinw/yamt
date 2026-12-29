import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/features/progress/domain/progress_trends.dart';
import 'package:yamt/features/progress/presentation/models/progress_numbers.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Fett, Kohlenhydrate and Eiweiß in one line, each with its full name.
class ProgressMacroLine extends StatelessWidget {
  /// Creates the line.
  const new({required this.macros, super.key});

  /// The grams.
  final ProgressMacros macros;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = MetricAccentColors.of(context);
    final numbers = ProgressNumbers(context);
    final style = Theme.of(context).textTheme.bodySmall;
    return Wrap(
      spacing: AppSpacing.md,
      children: [
        for (final (name, color, grams) in [
          (l10n.caloriesFatLabel, colors.fat, macros.fat),
          (l10n.caloriesCarbsLabel, colors.carbs, macros.carbs),
          (l10n.caloriesProteinLabel, colors.protein, macros.protein),
        ])
          Text.rich(
            TextSpan(
              text: '$name ',
              children: [
                TextSpan(
                  text: l10n.progressGrams(numbers.whole(grams)),
                  style: context
                      .graphitRegularNumberOn(style)
                      ?.copyWith(color: color),
                ),
              ],
            ),
            style: style?.copyWith(color: color),
          ),
      ],
    );
  }
}
