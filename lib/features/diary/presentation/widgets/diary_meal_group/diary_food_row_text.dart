import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_macro_summary.dart';

/// The text of a diary food row: [details] (the name) beside the picture, the
/// [values] level with its kcal, and a [tag] under them.
class DiaryFoodRowText extends StatelessWidget {
  /// Creates the text of a row.
  const new({required this.details, this.values, this.tag, super.key});

  /// The name.
  final Widget details;

  /// The macros and the amount; none where they stand under the picture.
  final DiaryFoodRowValues? values;

  /// Shown under the values, for example the tag "Vorgekocht" of a plan.
  final Widget? tag;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppFoodLabel.rowPicture),
          child: Align(
            alignment: Alignment.centerLeft,
            heightFactor: 1,
            child: details,
          ),
        ),
        ?values,
        if (tag case final tag?) ...[
          const SizedBox(height: AppSpacing.xxs),
          tag,
        ],
      ],
    );
  }
}

/// The [macros] of a diary food row with the [amount] at the right end.
///
/// Where both do not fit on one line, the amount stands under the macros at
/// the right end, wrapping between its words where it is wider than the row.
class DiaryFoodRowValues extends StatelessWidget {
  /// Creates the values of a row.
  const new({required this.amount, this.macros, this.kcalOpen, super.key});

  /// The amount.
  final String? amount;

  /// The macros; none for a reminder.
  final DiaryMacroSummary? macros;

  /// Says that the values are still to come; stands in place of the macros.
  final String? kcalOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = context
        .graphitNumberOn(theme.textTheme.bodySmall)
        ?.copyWith(color: theme.colorScheme.onSurface);
    final macros = this.macros;
    final kcalOpen = this.kcalOpen;
    final openStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final values =
        macros ?? (kcalOpen == null ? null : Text(kcalOpen, style: openStyle));
    final amount = this.amount;
    if (amount == null) {
      return Align(alignment: Alignment.centerLeft, child: values);
    }

    return LayoutBuilder(
      builder: (context, box) {
        final amountWidth = measureTextWidth(context, amount, style);
        final valuesWidth =
            macros?.naturalWidth(context) ??
            (kcalOpen == null
                ? 0
                : measureTextWidth(context, kcalOpen, openStyle));
        final isBeside =
            valuesWidth + AppSpacing.md + amountWidth <= box.maxWidth;
        final amountText = Text(
          amountWidth > box.maxWidth ? keepNumbersWithUnits(amount) : amount,
          softWrap: !isBeside,
          textAlign: TextAlign.end,
          style: style,
        );
        if (isBeside) {
          return Row(
            children: [
              Expanded(
                child: Align(alignment: Alignment.centerLeft, child: values),
              ),
              amountText,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [?values, amountText],
        );
      },
    );
  }
}
