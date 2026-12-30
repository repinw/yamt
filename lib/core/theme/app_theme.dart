import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/app_accent.dart';
import 'package:yamt/core/theme/app_custom_colors.dart';
import 'package:yamt/core/theme/app_custom_theme_colors.dart';
import 'package:yamt/core/theme/app_fonts.dart';
import 'package:yamt/core/theme/app_input_theme.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';

/// Centralized app themes for light and dark modes.
///
/// The themes follow the Graphit design language: one font (Geist) where the
/// weight separates titles and names from labels and text, one main
/// button in the user's accent (lime by default), and rounded controls on
/// soft surfaces without frames.
abstract final class AppTheme {
  /// Builds standard light Material 3 theme with Graphit colors and
  /// [accent].
  static ThemeData light({AppAccent accent = AppAccent.lime}) {
    final tones = accent.light;
    final labelColors = FoodLabelColors.light.copyWith(
      accent: tones.fill,
      onAccent: readableOn(tones.fill, FoodLabelColors.light.onAccent),
      accentText: tones.text,
    );
    final colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: labelColors.accent,
      onPrimary: labelColors.onAccent,
      primaryContainer: tones.container,
      onPrimaryContainer: labelColors.ink,
      secondary: labelColors.accentText,
      onSecondary: _white,
      // A step below the white card, so tonal buttons show on cards, sheets
      // and the paper page alike.
      secondaryContainer: const Color(0xFFDCDCD7),
      onSecondaryContainer: labelColors.ink,
      tertiary: const Color(0xFF3B82F6),
      onTertiary: _white,
      error: const Color(0xFFBA1A1A),
      onError: _white,
      errorContainer: const Color(0xFFFFDAD6),
      onErrorContainer: const Color(0xFF410002),
      surface: labelColors.paper,
      onSurface: labelColors.ink,
      onSurfaceVariant: labelColors.muted,
      surfaceContainerLowest: labelColors.tile,
      surfaceContainerLow: labelColors.card,
      surfaceContainer: const Color(0xFFF4F4F1),
      surfaceContainerHigh: const Color(0xFFEEEEEC),
      surfaceContainerHighest: const Color(0xFFE5E5E1),
      outline: const Color(0xFF757571),
      outlineVariant: labelColors.rule,
      shadow: labelColors.ink,
    );

    return _theme(colorScheme, labelColors);
  }

  /// Builds standard dark Material 3 theme with Graphit colors and
  /// [accent].
  static ThemeData dark({AppAccent accent = AppAccent.lime}) {
    final tones = accent.dark;
    final labelColors = FoodLabelColors.dark.copyWith(
      accent: tones.fill,
      onAccent: readableOn(tones.fill, FoodLabelColors.dark.onAccent),
      accentText: tones.text,
      onTile: tones.fill,
    );
    final colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: labelColors.accent,
      onPrimary: labelColors.onAccent,
      primaryContainer: tones.container,
      onPrimaryContainer: labelColors.accentText,
      secondary: labelColors.accentText,
      onSecondary: labelColors.onAccent,
      secondaryContainer: labelColors.tile,
      onSecondaryContainer: labelColors.ink,
      tertiary: const Color(0xFF60A5FA),
      onTertiary: const Color(0xFF003258),
      error: const Color(0xFFFFB4AB),
      onError: const Color(0xFF690005),
      errorContainer: const Color(0xFF93000A),
      onErrorContainer: const Color(0xFFFFDAD6),
      surface: labelColors.paper,
      onSurface: labelColors.ink,
      onSurfaceVariant: labelColors.muted,
      surfaceContainerLowest: const Color(0xFF0C0C0C),
      surfaceContainerLow: labelColors.card,
      surfaceContainer: const Color(0xFF212222),
      surfaceContainerHigh: const Color(0xFF272828),
      surfaceContainerHighest: const Color(0xFF333434),
      outline: const Color(0xFF8A8A85),
      outlineVariant: labelColors.rule,
      shadow: _black,
    );

    return _theme(colorScheme, labelColors);
  }

  /// Builds the design "Eigenes" from the user's [colors].
  static ThemeData custom(AppCustomColors colors) {
    final labelColors = colors.labelColors;
    final colorScheme = colors.colorSchemeWith(labelColors);
    return _theme(
      colorScheme,
      labelColors,
      metrics: colors.metricColorsWith(colorScheme),
    );
  }
}

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);

/// Weights of the Graphit type scale: 600 for titles and names, 500 for
/// second lines, labels and chips, and the default 400 for text. Numbers take
/// their weight from the number style, not from here.
const _textWeights = TextTheme(
  displayLarge: TextStyle(fontWeight: FontWeight.w600),
  displayMedium: TextStyle(fontWeight: FontWeight.w600),
  displaySmall: TextStyle(fontWeight: FontWeight.w600),
  headlineLarge: TextStyle(fontWeight: FontWeight.w600),
  headlineMedium: TextStyle(fontWeight: FontWeight.w600),
  headlineSmall: TextStyle(fontWeight: FontWeight.w600),
  titleLarge: TextStyle(fontWeight: FontWeight.w600),
  titleMedium: TextStyle(fontWeight: FontWeight.w600),
  titleSmall: TextStyle(fontWeight: FontWeight.w600),
  labelLarge: TextStyle(fontWeight: FontWeight.w600),
  labelMedium: TextStyle(fontWeight: FontWeight.w500),
  labelSmall: TextStyle(fontWeight: FontWeight.w500),
);

/// Rounded shape of buttons, icon buttons and other controls.
const _controlShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
);

const _controlMinimumSize = Size(AppSizes.minTapTarget, AppSizes.minTapTarget);

const _buttonPadding = EdgeInsets.symmetric(horizontal: AppSpacing.xxl);

ThemeData _theme(
  ColorScheme colorScheme,
  FoodLabelColors labelColors, {
  MetricAccentColors? metrics,
}) {
  final base = ThemeData(
    useMaterial3: true,
    brightness: colorScheme.brightness,
    colorScheme: colorScheme,
    fontFamily: AppFonts.geist,
    textTheme: _textWeights,
    scaffoldBackgroundColor: colorScheme.surface,
    dividerColor: colorScheme.outlineVariant,
    extensions: [
      labelColors,
      metrics ?? MetricAccentColors.fromColorScheme(colorScheme),
    ],
  );
  final buttonLabel = base.textTheme.labelLarge;

  return base.copyWith(
    appBarTheme: AppBarThemeData(
      backgroundColor: colorScheme.surface,
      foregroundColor: colorScheme.onSurface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    // Colors stay with the defaults, so FilledButton is the accent and
    // FilledButton.tonal sits on the soft secondaryContainer surface.
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: _controlMinimumSize,
        padding: _buttonPadding,
        shape: _controlShape,
        textStyle: buttonLabel,
      ),
    ),
    // Outlined buttons look like tonal buttons: no frame around a button.
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: colorScheme.secondaryContainer,
        foregroundColor: colorScheme.onSecondaryContainer,
        disabledBackgroundColor: colorScheme.onSurface.withValues(
          alpha: AppOpacities.disabledContainer,
        ),
        disabledForegroundColor: colorScheme.onSurface.withValues(
          alpha: AppOpacities.disabledContent,
        ),
        side: BorderSide.none,
        minimumSize: _controlMinimumSize,
        padding: _buttonPadding,
        shape: _controlShape,
        textStyle: buttonLabel,
      ),
    ),
    // The quiet action: ink text with an underline instead of accent text.
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colorScheme.onSurface,
        minimumSize: _controlMinimumSize,
        shape: _controlShape,
        textStyle: buttonLabel?.copyWith(decoration: TextDecoration.underline),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(shape: _controlShape),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: colorScheme.secondaryContainer,
      selectedColor: colorScheme.onSurface,
      checkmarkColor: colorScheme.surface,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      labelStyle: buttonLabel?.copyWith(
        color: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colorScheme.surface
              : colorScheme.onSurface,
        ),
      ),
    ),
    // Switches are ink, because the accent marks only one thing per screen.
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => _switchColor(
          states,
          colorScheme,
          selected: colorScheme.surface,
          unselected: colorScheme.onSurfaceVariant,
        ),
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => _switchColor(
          states,
          colorScheme,
          selected: colorScheme.onSurface,
          unselected: colorScheme.outlineVariant,
        ),
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      // The check says "on" without a second switch to compare with.
      thumbIcon: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? Icon(Icons.check_rounded, color: colorScheme.onSurface)
            : null,
      ),
    ),
    // Sheets and dialogs sit on the card color, one step below the tonal
    // button surface.
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colorScheme.surfaceContainerLow,
    ),
    inputDecorationTheme: appInputDecorationTheme(colorScheme, labelColors),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: appFieldFocusColor(labelColors, colorScheme.brightness),
      selectionHandleColor: appFieldFocusColor(
        labelColors,
        colorScheme.brightness,
      ),
    ),
  );
}

Color _switchColor(
  Set<WidgetState> states,
  ColorScheme colorScheme, {
  required Color selected,
  required Color unselected,
}) {
  final color = states.contains(WidgetState.selected) ? selected : unselected;
  if (states.contains(WidgetState.disabled)) {
    return color.withValues(alpha: AppOpacities.disabledContent);
  }
  return color;
}
