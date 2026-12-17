import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Kcal with protein, carbs and fat in one line: "120 kcal · E 3 · K 12 ·
/// F 4".
///
/// The kcal show rounded, the macros with up to one decimal in the locale. The
/// numbers of the three macros show in their fixed colours; the letters and
/// the dots keep the text colour. No pill, box or border.
///
/// The line wraps only between its groups, and a dot stays at the end of the
/// group before it, so "120 kcal", "E 3", "K 12" and "F 4" never split.
class AppMacroLine extends StatelessWidget {
  /// Creates the line for one food, meal or day.
  const new({
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.kcalText,
    super.key,
  });

  /// Energy in kcal.
  final double kcal;

  /// Protein in grams.
  final double protein;

  /// Carbohydrates in grams.
  final double carbs;

  /// Fat in grams.
  final double fat;

  /// The kcal as text, such as "≈ 120 kcal" for an estimate; `null` for
  /// "120 kcal".
  final String? kcalText;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accents = MetricAccentColors.of(context);
    final textStyle = Theme.of(context).textTheme.bodyMedium;
    final numberStyle = context.graphitNumberStyle;
    final format = NumberFormat(
      '#,##0.#',
      Localizations.localeOf(context).toLanguageTag(),
    );
    final macros = [
      (l10n.diaryDashboardMacroProteinShort, protein, accents.protein),
      (l10n.diaryDashboardMacroCarbsShort, carbs, accents.carbs),
      (l10n.diaryDashboardMacroFatShort, fat, accents.fat),
    ];
    return Text.rich(
      TextSpan(
        style: textStyle,
        children: [
          TextSpan(
            text: keepTogether(kcalText ?? l10n.commonKcalValue(kcal.round())),
            style: numberStyle,
          ),
          for (final (letter, grams, color) in macros) ...[
            const TextSpan(text: '$noBreakSpace· '),
            TextSpan(text: '$letter$noBreakSpace'),
            TextSpan(
              text: format.format(grams),
              style: numberStyle.copyWith(color: color),
            ),
          ],
        ],
      ),
    );
  }
}
