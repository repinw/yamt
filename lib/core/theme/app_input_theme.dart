import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/app_field_border.dart';
import 'package:yamt/core/theme/food_label_colors.dart';

/// Lines an error or helper text under a field may take.
const _supportingTextLines = 4;

/// The one look of every input field: filled, with a line all round that
/// turns green with focus and red with an error, and the label small inside
/// at the top (criteria F1 to F3 in `lib/core/theme/CRITERIA.md`).
///
/// A field with a look of its own turns off what it does not take, such as
/// [appBareFieldDecoration].
InputDecorationThemeData appInputDecorationTheme(
  ColorScheme colorScheme,
  FoodLabelColors colors,
) {
  final isDark = colorScheme.brightness == Brightness.dark;
  AppFieldBorder line(Color color, [double width = AppSizes.hairline]) =>
      AppFieldBorder(
        borderSide: BorderSide(color: color, width: width),
      );
  final rest = line(colors.rule);
  // Never changes with focus or error; only the line does.
  final label = TextStyle(color: isDark ? colors.muted : colors.ink);
  final muted = TextStyle(color: colors.muted);

  return InputDecorationThemeData(
    filled: true,
    fillColor: isDark ? colors.tile : colors.track,
    labelStyle: label,
    floatingLabelStyle: label,
    floatingLabelBehavior: FloatingLabelBehavior.always,
    hintStyle: muted,
    prefixStyle: muted,
    suffixStyle: muted,
    // Icons in a field never take the colour of its state.
    prefixIconColor: colors.muted,
    suffixIconColor: colors.muted,
    errorMaxLines: _supportingTextLines,
    helperMaxLines: _supportingTextLines,
    border: rest,
    enabledBorder: rest,
    disabledBorder: rest,
    focusedBorder: line(
      appFieldFocusColor(colors, colorScheme.brightness),
      AppSizes.selectedBorder,
    ),
    errorBorder: line(colorScheme.error),
    focusedErrorBorder: line(colorScheme.error, AppSizes.selectedBorder),
  );
}

/// The line of a required field that is still empty, in place of the rest
/// line of the theme.
AppFieldBorder appMissingFieldBorder(FoodLabelColors colors) => AppFieldBorder(
  borderSide: BorderSide(color: colors.accent, width: AppSizes.selectedBorder),
);

/// The green of a field that has the focus, its line and its cursor. The
/// light accent itself hardly shows on the fill.
Color appFieldFocusColor(FoodLabelColors colors, Brightness brightness) =>
    brightness == Brightness.dark ? colors.accent : colors.accentText;

/// A field without a box of its own, part of the row it stands in (F10).
const appBareFieldDecoration = InputDecoration(
  filled: false,
  border: InputBorder.none,
  enabledBorder: InputBorder.none,
  disabledBorder: InputBorder.none,
  focusedBorder: InputBorder.none,
  errorBorder: InputBorder.none,
  focusedErrorBorder: InputBorder.none,
);
