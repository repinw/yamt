import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Name and empty weight of a utensil, one above the other.
class KitchenUtensilFields extends StatelessWidget {
  /// Creates the fields.
  const new({
    required this.nameController,
    required this.weightController,
    required this.onNameChanged,
    super.key,
  });

  /// The name.
  final TextEditingController nameController;

  /// The empty weight in grams; the form refuses anything but more than 0.
  final TextEditingController weightController;

  /// Called when the cook changes the name.
  final VoidCallback onNameChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      // Two fields and this gap are as high as the photo beside them.
      spacing: AppSpacing.md + AppSpacing.xxs,
      children: [
        TextFormField(
          controller: nameController,
          textInputAction: TextInputAction.next,
          onChanged: (_) => onNameChanged(),
          style: _valueStyle(context),
          // The accent itself hardly shows on a white field.
          cursorColor: FoodLabelColors.of(context).accentText,
          decoration: _decoration(context, l10n.kitchenUtensilNameLabel),
        ),
        TextFormField(
          controller: weightController,
          keyboardType: TextInputType.number,
          style: _valueStyle(context),
          // The accent itself hardly shows on a white field.
          cursorColor: FoodLabelColors.of(context).accentText,
          decoration: _decoration(
            context,
            l10n.kitchenUtensilWeightLabel,
          ).copyWith(suffixText: l10n.inventoryUnitGram, errorMaxLines: 4),
          validator: (value) {
            final grams = int.tryParse(value?.trim() ?? '');
            return grams == null || grams <= 0
                ? l10n.kitchenUtensilInvalidWeight
                : null;
          },
        ),
      ],
    );
  }

  TextStyle? _valueStyle(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return textTheme.labelMedium?.copyWith(
      fontSize: AppFontSizes.titleMedium,
      height: textTheme.bodyLarge?.height,
    );
  }

  /// The filled field of the app with a frame all around and its label inside
  /// at the top, 60 high.
  InputDecoration _decoration(BuildContext context, String label) {
    final theme = Theme.of(context);
    final colors = FoodLabelColors.of(context);
    const rest = AppSizes.hairline;
    const marked = AppSizes.selectedBorder;
    _FieldFrame frame(Color color, double width) => _FieldFrame(
      borderSide: BorderSide(color: color, width: width),
    );
    return InputDecoration(
      labelText: label,
      floatingLabelStyle: WidgetStateTextStyle.resolveWith((states) {
        final color = states.contains(WidgetState.error)
            ? colors.low
            : states.contains(WidgetState.focused)
            ? colors.accentText
            : theme.colorScheme.onSurfaceVariant;
        return theme.textTheme.bodyLarge!.copyWith(color: color);
      }),
      floatingLabelBehavior: FloatingLabelBehavior.always,
      errorStyle: theme.textTheme.labelLarge?.copyWith(
        fontSize: AppFontSizes.bodySmall,
        color: colors.low,
      ),
      filled: true,
      fillColor: colors.tile,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs + AppSpacing.xxs,
      ),
      border: frame(colors.rule, rest),
      enabledBorder: frame(colors.rule, rest),
      focusedBorder: frame(colors.accentText, marked),
      errorBorder: frame(colors.low, marked),
      focusedErrorBorder: frame(colors.low, marked),
    );
  }
}

/// A frame all around a field whose label stays inside, where an
/// [OutlineInputBorder] puts it on the line and leaves a gap for it.
class _FieldFrame extends OutlineInputBorder {
  const new({required super.borderSide})
    : super(
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.md)),
      );

  @override
  bool get isOutline => false;

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0,
    double gapPercentage = 0,
    TextDirection? textDirection,
  }) => super.paint(canvas, rect, textDirection: textDirection);

  // No blending between two states: it would fall back to the outline border.
  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => null;

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) => null;
}
