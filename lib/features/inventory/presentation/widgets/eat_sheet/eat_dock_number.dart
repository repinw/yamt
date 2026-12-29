import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/app_field_border.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_dock_amount.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The number of a dock. A number too long for the field, at large text or on
/// a narrow phone, gets smaller digits, so it shows whole; the field keeps
/// its height.
class EatDockNumber extends StatelessWidget {
  /// Creates the number field.
  const new({required this.amount, required this.width, super.key});

  /// The amount it enters.
  final EatDockAmount amount;

  /// The width of the field.
  final double width;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final style = context
        .graphitNumberOn(Theme.of(context).textTheme.headlineMedium)!
        .copyWith(color: colors.ink);
    // With one line of the number this makes the field 52 high.
    const padding = EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.xs,
    );
    // The field's border keeps room on both sides beside the padding, and
    // the cursor takes room beside the digits.
    final room =
        width -
        padding.horizontal -
        2 * const AppFieldBorder().gapPadding -
        AppSpacing.tight;

    // The number has no visible label.
    return Semantics(
      label: AppLocalizations.of(context)!.eatPageCombineAmount,
      child: ListenableBuilder(
        listenable: amount.number.controller,
        builder: (context, _) {
          final fitted = _fitted(context, style, room);
          // Smaller digits leave the field as high as before, and stand in
          // its middle.
          final gap =
              (measureTextHeight(context, '0', style) -
                  measureTextHeight(context, '0', fitted)) /
              2;
          return TextField(
            key: const Key('eat_dock_number'),
            controller: amount.number.controller,
            focusNode: amount.number.focusNode,
            autofocus: amount.autofocus,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
            ],
            textInputAction: TextInputAction.done,
            textAlignVertical: TextAlignVertical.center,
            style: fitted,
            decoration: InputDecoration(
              isDense: true,
              contentPadding: padding.add(EdgeInsets.symmetric(vertical: gap)),
            ),
            onChanged: amount.onChanged,
            // Also a number that has the focus already: typing replaces it.
            onTap: amount.number.selectAll,
          );
        },
      ),
    );
  }

  /// [style], smaller as far as the number needs to fit [room].
  TextStyle _fitted(BuildContext context, TextStyle style, double room) {
    final text = amount.number.controller.text;
    var fitted = style;
    var needed = measureTextWidth(context, text, fitted);
    while (needed > room && room > 0) {
      // Rounded down, so the loop also ends where the text scale is not
      // linear.
      final size = (fitted.fontSize! * room / needed).floorToDouble();
      fitted = fitted.copyWith(fontSize: size);
      needed = measureTextWidth(context, text, fitted);
    }
    return fitted;
  }
}
