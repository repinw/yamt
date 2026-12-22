import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_macro_summary.dart';

/// The text of a diary food row: [details] (the name) with the kcal at the
/// right end and the amount directly under the kcal. The [macros] stand on the
/// line directly under the name and always at full size. A [tag] stands under
/// them.
///
/// A name of one line shares its line with the kcal, and the macros share
/// theirs with the amount where both fit, else the amount stands alone at the
/// right end and the macros under it. A name of two lines or more leaves the
/// kcal and the amount at its right and the macros under it, whole.
///
/// Where the wider of kcal and amount would leave the name less than
/// [AppSizes.foodRowNameMinWidth] (scaled with the text), kcal and amount
/// stand under [details] at the right end instead, the amount wrapping
/// between its words where it is wider than the row.
class DiaryFoodRowText extends StatelessWidget {
  /// Creates the text of a row.
  const new({
    required this.details,
    required this.nameWidth,
    required this.kcalText,
    required this.amount,
    this.macros,
    this.tag,
    super.key,
  });

  /// The name.
  final Widget details;

  /// The width the name takes on one line.
  final double nameWidth;

  /// Calories text, such as "190 kcal".
  final String kcalText;

  /// Small text under the kcal, such as the amount.
  final String? amount;

  /// The macros under the name; none for a reminder.
  final DiaryMacroSummary? macros;

  /// Shown under the macros, for example the Meal Prep tag of a plan.
  final Widget? tag;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final kcalStyle = context
        .graphitNameOn(theme.textTheme.bodyMedium)
        ?.copyWith(color: colors.onSurface);
    final amountStyle = theme.textTheme.bodySmall?.copyWith(
      color: colors.onSurfaceVariant,
    );
    final kcal = Text(kcalText, softWrap: false, style: kcalStyle);
    final amountText = amount;
    final amountLine = amountText == null
        ? null
        : Text(amountText, softWrap: false, style: amountStyle);
    final kcalWidth = measureTextWidth(context, kcalText, kcalStyle);
    final amountWidth = amountText == null
        ? 0.0
        : measureTextWidth(context, amountText, amountStyle);
    final nameMin = MediaQuery.textScalerOf(context)
        .scale(AppSizes.foodRowNameMinWidth);

    return LayoutBuilder(
      builder: (context, box) {
        final macros = this.macros;
        // The room of a name beside the kcal only, and beside the wider of
        // kcal and amount. A name that is as wide as its room may still wrap
        // from rounding, so it counts as two lines.
        final nameRoom = box.maxWidth - AppSpacing.md - kcalWidth;
        final figuresRoom =
            box.maxWidth - AppSpacing.md - math.max(kcalWidth, amountWidth);
        final oneLine =
            nameRoom >= nameMin && nameWidth + AppSpacing.xxs <= nameRoom;
        final Widget top;
        final Widget? below;
        if (!oneLine && figuresRoom >= nameMin) {
          top = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: details),
              const SizedBox(width: AppSpacing.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [kcal, ?amountLine],
              ),
            ],
          );
          below = macros;
        } else {
          final amountBeside =
              macros != null &&
              amountText != null &&
              macros.naturalWidth(context) + AppSpacing.md + amountWidth <=
                  box.maxWidth;
          // An amount on a line of its own wraps between its words where it is
          // wider than the row, whole at the right, number and unit together.
          final ownLineAmount = amountText == null
              ? null
              : Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    amountWidth > box.maxWidth
                        ? keepNumbersWithUnits(amountText)
                        : amountText,
                    textAlign: TextAlign.end,
                    style: amountStyle,
                  ),
                );
          top = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (oneLine)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: details),
                    const SizedBox(width: AppSpacing.md),
                    kcal,
                  ],
                )
              else ...[
                details,
                Align(alignment: Alignment.centerRight, child: kcal),
              ],
              if (oneLine && amountBeside)
                Row(children: [macros, const Spacer(), ?amountLine])
              else ...[
                ?ownLineAmount,
                ?macros,
              ],
            ],
          );
          below = null;
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            top,
            ?below,
            if (tag case final tag?) ...[
              const SizedBox(height: AppSpacing.xxs),
              tag,
            ],
          ],
        );
      },
    );
  }
}
