import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/app_input_theme.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/core/widgets/app_unit_field.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// A row of an editable food label: the nutrient name and its number input
/// with the unit. A required input that is still empty gets an accent frame.
class EatLabelInputRow extends StatelessWidget {
  /// Creates the row.
  const new({
    required this.fieldKey,
    required this.label,
    required this.unit,
    required this.controller,
    required this.focusNode,
    required this.bottom,
    required this.onChanged,
    required this.onSubmitted,
    this.accent,
    this.isPart = false,
    this.isRequired = false,
    this.autofocus = false,
    super.key,
  });

  /// Key of the input.
  final Key fieldKey;

  /// Nutrient name.
  final String label;

  /// Unit shown in the input, such as "g".
  final String unit;

  /// Text of the input.
  final TextEditingController controller;

  /// Focus of the input.
  final FocusNode focusNode;

  /// Rule under the row.
  final BorderSide bottom;

  /// Called when the input changes.
  final ValueChanged<String> onChanged;

  /// Called when the input is confirmed on the keyboard.
  final VoidCallback onSubmitted;

  /// Diary macro color of the row, or null for a plain row.
  final Color? accent;

  /// Whether the row is a muted, indented line such as "of which sugars".
  final bool isPart;

  /// Whether the value must be filled in.
  final bool isRequired;

  /// Whether the input takes the focus, and so the keyboard, when it appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final color = accent ?? (isPart ? colors.muted : colors.ink);
    // Names in regular text, values in tabular figures.
    final base = (isPart ? textTheme.bodySmall : textTheme.bodyMedium)
        ?.copyWith(color: color);
    final nameStyle = base?.copyWith(
      fontWeight: isPart
          ? FontWeight.w400
          : accent == null
          ? FontWeight.w500
          : FontWeight.w600,
    );
    final name = Text(label, style: nameStyle);
    final isMissing = isRequired && controller.text.trim().isEmpty;
    // Values in tabular figures, so the numbers line up from row to row.
    final valueStyle = textTheme.bodyLarge?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    // Room for a value such as "1234,5" and its unit.
    final valueWidth = appUnitFieldWidth(
      context,
      longest: '0000,0',
      unit: unit,
      minWidth: AppFoodLabel.labelValueField,
      sidePadding: AppSpacing.xs,
      style: valueStyle,
    );
    final field = SizedBox(
      width: valueWidth,
      child: TextField(
        key: fieldKey,
        controller: controller,
        focusNode: focusNode,
        autofocus: autofocus,
        style: valueStyle,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [_decimalInputFormatter],
        textAlign: TextAlign.end,
        textInputAction: isRequired
            ? TextInputAction.next
            : TextInputAction.done,
        onChanged: onChanged,
        onSubmitted: (_) => onSubmitted(),
        onTapUpOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
        // At the end of the field the suffix stands one space behind the
        // number (F11).
        decoration: InputDecoration(
          isDense: true,
          hintText: AppLocalizations.of(context)!.eatPageAmountUnknown,
          suffixText: ' $unit',
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.xs,
          ),
          enabledBorder: isMissing ? appMissingFieldBorder(colors) : null,
        ),
      ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(border: Border(bottom: bottom)),
      child: Padding(
        padding: EdgeInsets.only(
          left: isPart ? AppSpacing.md : 0,
          top: AppSpacing.xxs,
          // The rule is painted inside the row, so the field stays off it.
          bottom: AppSpacing.xxs + bottom.width,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final room = constraints.maxWidth - valueWidth - AppSpacing.xs;
            // A long name wraps beside the field. One with a word that does
            // not fit there, as with large text, stands above it.
            if (measureWidestWord(context, label, nameStyle) <= room) {
              return Row(
                spacing: AppSpacing.xs,
                children: [
                  Expanded(child: name),
                  field,
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                name,
                Align(alignment: AlignmentDirectional.centerEnd, child: field),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Keeps digits and one decimal separator, so a value like "12,5" stays
/// parseable.
final TextInputFormatter _decimalInputFormatter =
    TextInputFormatter.withFunction((oldValue, newValue) {
      final sanitizedText = _sanitizeDecimalInput(newValue.text);
      if (sanitizedText == newValue.text) {
        return newValue;
      }
      return TextEditingValue(
        text: sanitizedText,
        selection: TextSelection.collapsed(offset: sanitizedText.length),
      );
    });

String _sanitizeDecimalInput(String rawText) {
  final buffer = StringBuffer();
  var hasSeparator = false;
  for (final char in rawText.split('')) {
    if ('0123456789'.contains(char)) {
      buffer.write(char);
    } else if (!hasSeparator && (char == ',' || char == '.')) {
      hasSeparator = true;
      buffer.write(char);
    }
  }
  return buffer.toString();
}
