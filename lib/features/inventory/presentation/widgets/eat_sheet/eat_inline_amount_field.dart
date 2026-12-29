import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/app_input_theme.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_unit_field.dart';

/// A number field for a small extra amount, with its label inside, such as
/// "Gramm pro Stück". A unit that the cook can switch stands beside the field
/// as a button; any other unit stands inside it, behind the number.
class EatInlineAmountField extends StatelessWidget {
  /// Creates the field.
  const new({
    required this.fieldKey,
    required this.label,
    required this.unitLabel,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    this.hintText,
    this.errorText,
    this.unitKey,
    this.onUnitPressed,
    this.isAmountMissing = false,
    this.isUnitMissing = false,
    super.key,
  }) : assert(
         onUnitPressed == null || errorText == null,
         'The unit button would stretch over the error text.',
       );

  /// Key of the number field.
  final Key fieldKey;

  /// Label of the field.
  final String label;

  /// Unit of the number.
  final String unitLabel;

  /// Text controller of the field.
  final TextEditingController controller;

  /// Focus node of the field.
  final FocusNode focusNode;

  /// Called when the number is typed.
  final ValueChanged<String> onChanged;

  /// Hint of the empty field, before its unit.
  final String? hintText;

  /// Error under the field; not together with [onUnitPressed].
  final String? errorText;

  /// Key of the unit button.
  final Key? unitKey;

  /// Makes the unit a button beside the field, for example to switch between
  /// g and ml.
  final VoidCallback? onUnitPressed;

  /// Frames the number field in the accent color while a required amount is
  /// still empty.
  final bool isAmountMissing;

  /// Frames the unit button in the accent color while a required unit is
  /// still unset.
  final bool isUnitMissing;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final onUnit = onUnitPressed;
    final decoration = onUnit == null
        ? appUnitFieldDecoration(
            controller: controller,
            unit: unitLabel,
            hintText: hintText,
          )
        : InputDecoration(hintText: hintText);
    final field = TextField(
      key: fieldKey,
      controller: controller,
      focusNode: focusNode,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.done,
      onTapUpOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      decoration: decoration.copyWith(
        labelText: label,
        errorText: errorText,
        errorMaxLines: 2,
        enabledBorder: isAmountMissing ? appMissingFieldBorder(colors) : null,
      ),
      onChanged: onChanged,
      onSubmitted: (_) => FocusManager.instance.primaryFocus?.unfocus(),
    );
    if (onUnit == null) return field;

    // The button is as high as the field.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          Expanded(child: field),
          // Switching the unit keeps the keyboard for the amount.
          TextFieldTapRegion(
            child: FilledButton.tonal(
              key: unitKey,
              onPressed: onUnit,
              style: FilledButton.styleFrom(
                side: isUnitMissing
                    ? BorderSide(
                        color: colors.accent,
                        width: AppFoodLabel.outline,
                      )
                    : null,
              ),
              child: Text(unitLabel),
            ),
          ),
        ],
      ),
    );
  }
}
