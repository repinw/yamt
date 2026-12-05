import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_budget_card_constants.dart';
import 'package:yamt/core/theme/app_fonts.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';

/// The big number or word of the budget card, on one line. It is [size] big
/// and takes a smaller font size when that does not fit its column, so that
/// it fills the column and never runs out of it.
class DiaryBudgetBigText extends StatelessWidget {
  /// Creates the text.
  const new(this.text, {required this.size, required this.color, super.key});

  /// The number or the word.
  final String text;

  /// Largest font size.
  final double size;

  /// Text color.
  final Color color;

  @override
  Widget build(BuildContext context) {
    TextStyle? styleOf(double fontSize) =>
        Theme.of(context).textTheme.displayLarge?.copyWith(
          fontFamily: AppFonts.geist,
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          height: AppBudgetCard.bigNumberLineHeight,
          letterSpacing: fontSize * AppBudgetCard.bigNumberTracking,
          color: color,
          fontFeatures: const [FontFeature.tabularFigures()],
        );

    return LayoutBuilder(
      builder: (context, constraints) {
        // The font scale of the system is not linear on every device, so a
        // size scaled once by the ratio can still be too wide: measure again
        // until the text fits.
        var fitted = size;
        for (var i = 0; i < AppBudgetCard.fitSteps; i++) {
          final natural = measureTextWidth(context, text, styleOf(fitted));
          if (natural <= constraints.maxWidth) break;
          fitted *= constraints.maxWidth / natural * AppBudgetCard.fitMargin;
        }
        return Text(
          text,
          key: DiaryBudgetCardKeys.kcalValue,
          maxLines: 1,
          softWrap: false,
          style: styleOf(fitted),
        );
      },
    );
  }
}
