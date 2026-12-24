import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';

/// The fill of a field in the dock: it stands out from the dock in both
/// modes.
Color eatDockFieldColor(BuildContext context) {
  final colors = FoodLabelColors.of(context);
  return Theme.of(context).brightness == Brightness.dark
      ? colors.tile
      : colors.track;
}

/// The filled look of the fields of the dock, with a line that turns green
/// with focus and red with an error.
InputDecoration eatDockFieldDecoration(
  BuildContext context, {
  String? hintText,
  String? unit,
}) {
  final theme = Theme.of(context);
  final colors = FoodLabelColors.of(context);
  OutlineInputBorder line(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: color, width: width),
      );
  final focus = theme.brightness == Brightness.dark
      ? colors.accent
      : colors.accentText;
  final error = theme.colorScheme.error;

  return InputDecoration(
    isDense: true,
    filled: true,
    fillColor: eatDockFieldColor(context),
    // With one line of the number this makes the fields 52 high.
    contentPadding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.xs,
    ),
    hintText: hintText,
    hintStyle: theme.textTheme.bodyLarge?.copyWith(color: colors.muted),
    // A suffix stands on the baseline of the number, a suffix icon does not.
    // Without "always" it hides while the field is empty and not focused.
    suffixText: unit,
    suffixStyle: theme.textTheme.titleSmall,
    floatingLabelBehavior: FloatingLabelBehavior.always,
    enabledBorder: line(colors.rule),
    focusedBorder: line(focus, AppFoodLabel.outline),
    errorBorder: line(error),
    focusedErrorBorder: line(error, AppFoodLabel.outline),
  );
}
