import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';

/// Text styles of the Graphit language.
///
/// Weight does the separation: 600 for titles and names, 500 for second lines
/// and labels, 400 for text. Numbers have their own style.
extension GraphitTextStyles on BuildContext {
  /// Style of a heading over a list or a group: sentence case, muted, no
  /// letter spacing.
  ///
  /// The text shows as the localization gives it, never in upper case.
  TextStyle get graphitHeadingStyle {
    final colors = FoodLabelColors.of(this);
    return Theme.of(this).textTheme.titleSmall!
        .copyWith(color: colors.muted, letterSpacing: 0);
  }

  /// Style of every number that must line up: kcal, macros, amounts and the
  /// big budget number. Its figures are tabular, so "111" and "888" take the
  /// same width.
  TextStyle get graphitNumberStyle =>
      graphitNumberOn(Theme.of(this).textTheme.bodyMedium)!;

  /// The number style for a plain value in a list of rows: tabular figures
  /// like [graphitNumberStyle], one step lighter (w700), so a bold row can
  /// stand out.
  TextStyle get graphitRegularNumberStyle =>
      graphitRegularNumberOn(Theme.of(this).textTheme.bodyMedium)!;

  /// The number style for the one number that leads a card, such as the
  /// kcal left today: the number style in the heaviest weight.
  TextStyle get graphitStrongNumberStyle =>
      graphitNumberStyle.copyWith(fontWeight: FontWeight.w900);

  /// [base] as a number: tabular figures in the number weight (w800). Keeps
  /// the size and color of [base].
  TextStyle? graphitNumberOn(TextStyle? base) => base?.copyWith(
    fontWeight: FontWeight.w800,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  /// [base] as a plain value number: tabular figures in the lighter number
  /// weight (w700).
  TextStyle? graphitRegularNumberOn(TextStyle? base) => base?.copyWith(
    fontWeight: FontWeight.w700,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  /// [base] as a name or a heading that stands out from the text around it:
  /// the title weight (w600) whatever weight [base] has in the theme. Keeps
  /// the size and color of [base].
  TextStyle? graphitNameOn(TextStyle? base) =>
      base?.copyWith(fontWeight: FontWeight.w600);

  /// [base] as a label: the weight between text and names (w500). Keeps the
  /// size and color of [base].
  TextStyle? graphitLabelOn(TextStyle? base) =>
      base?.copyWith(fontWeight: FontWeight.w500);

  /// Display style for names and numbers, built on [base].
  TextStyle? graphitDisplayStyle(TextStyle? base, {Color? color}) {
    final colors = FoodLabelColors.of(this);
    return base?.copyWith(
      fontWeight: FontWeight.w800,
      color: color ?? colors.ink,
      height: AppGraphit.displayLineHeight,
    );
  }
}
