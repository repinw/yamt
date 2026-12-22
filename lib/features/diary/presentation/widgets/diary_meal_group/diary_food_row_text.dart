import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_macro_summary.dart';

/// The text of a diary food row, in two lines: [details] (the name) with the
/// kcal at the right end, then the [macros] with the amount at the right end,
/// each of them whole on one line. A [tag] stands under them.
///
/// Where the kcal would leave the name less than
/// [AppSizes.foodRowNameMinWidth] (scaled with the text), they stand under
/// [details] at the right end instead. Where the macros and the amount do not
/// fit side by side, the amount stands alone at the right end and the macros
/// under it, so the macros keep their size and the columns of every row stand
/// at the same x.
class DiaryFoodRowText extends StatelessWidget {
  /// Creates the text of a row.
  const new({
    required this.details,
    required this.kcalText,
    required this.amount,
    this.macros,
    this.tag,
    this.figuresGap = AppSpacing.md,
    super.key,
  });

  /// The name.
  final Widget details;

  /// Calories text, such as "190 kcal".
  final String kcalText;

  /// Small text under the kcal, such as the amount.
  final String? amount;

  /// The macros under the name; none for a reminder.
  final DiaryMacroSummary? macros;

  /// Shown under the macros, for example the Meal Prep tag of a plan.
  final Widget? tag;

  /// The room between the name or the macros and the kcal or the amount.
  final double figuresGap;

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
    final nameMin = MediaQuery.textScalerOf(context)
        .scale(AppSizes.foodRowNameMinWidth);

    return LayoutBuilder(
      builder: (context, box) {
        final macros = this.macros;
        final amountBeside =
            macros != null &&
            amountText != null &&
            macros.naturalWidth(context) +
                    figuresGap +
                    measureTextWidth(context, amountText, amountStyle) <=
                box.maxWidth;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (box.maxWidth - figuresGap - kcalWidth >= nameMin)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: details),
                  SizedBox(width: figuresGap),
                  kcal,
                ],
              )
            else ...[
              details,
              Align(alignment: Alignment.centerRight, child: kcal),
            ],
            if (amountBeside)
              Row(children: [macros, const Spacer(), ?amountLine])
            else ...[
              if (amountLine != null)
                Align(alignment: Alignment.centerRight, child: amountLine),
              ?macros,
            ],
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
