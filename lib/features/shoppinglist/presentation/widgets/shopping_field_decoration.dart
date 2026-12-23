import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_shopping_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';

/// The form of the input fields of the shopping list: filled, slightly rounded
/// and framed all round, with the label small inside above the text.
InputDecoration shoppingFieldDecoration(
  BuildContext context, {
  String? labelText,
  String? hintText,
}) {
  final theme = Theme.of(context);
  final colors = theme.colorScheme;
  InputBorder frame(Color color, [double width = 1]) => _FrameBorder(
    borderRadius: BorderRadius.circular(AppRadius.md),
    borderSide: BorderSide(color: color, width: width),
  );
  const strong = AppShopping.fieldStrongBorder;
  return InputDecoration(
    labelText: labelText,
    hintText: hintText,
    floatingLabelBehavior: FloatingLabelBehavior.always,
    floatingLabelStyle: WidgetStateTextStyle.resolveWith(
      (states) => theme.textTheme.bodyLarge!.copyWith(
        color: states.contains(WidgetState.error)
            ? colors.error
            : states.contains(WidgetState.focused)
            ? colors.secondary
            : colors.onSurfaceVariant,
      ),
    ),
    filled: true,
    fillColor: FoodLabelColors.of(context).tile,
    constraints: const BoxConstraints(minHeight: AppShopping.fieldHeight),
    contentPadding: const EdgeInsets.symmetric(
      horizontal: AppShopping.fieldSidePadding,
      vertical: AppSpacing.xs,
    ),
    border: frame(colors.outlineVariant),
    enabledBorder: frame(colors.outlineVariant),
    focusedBorder: frame(colors.secondary, strong),
    errorBorder: frame(colors.error, strong),
    focusedErrorBorder: frame(colors.error, strong),
  );
}

/// A frame all round that leaves the label inside the field instead of
/// setting it on the line.
class _FrameBorder extends OutlineInputBorder {
  const new({super.borderRadius, super.borderSide});

  @override
  bool get isOutline => false;

  // The field still asks for a gap where the label would sit on the line.
  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0,
    double gapPercentage = 0,
    TextDirection? textDirection,
  }) => super.paint(canvas, rect, textDirection: textDirection);

  // The frame stays of this kind while it changes to the one for typing.
  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is _FrameBorder
      ? _FrameBorder(
          borderRadius: BorderRadius.lerp(a.borderRadius, borderRadius, t)!,
          borderSide: BorderSide.lerp(a.borderSide, borderSide, t),
        )
      : super.lerpFrom(a, t);
}
