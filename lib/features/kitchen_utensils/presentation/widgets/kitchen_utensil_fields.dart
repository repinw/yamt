import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_unit_field.dart';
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
          // In the accent's text colour in both designs (U27).
          cursorColor: FoodLabelColors.of(context).accentText,
          decoration: _sized(
            context,
            InputDecoration(labelText: l10n.kitchenUtensilNameLabel),
          ),
        ),
        TextFormField(
          controller: weightController,
          keyboardType: TextInputType.number,
          style: _valueStyle(context),
          // In the accent's text colour in both designs (U27).
          cursorColor: FoodLabelColors.of(context).accentText,
          decoration: _sized(
            context,
            appUnitFieldDecoration(
              controller: weightController,
              unit: l10n.inventoryUnitGram,
              style: _valueStyle(context),
            ).copyWith(
              labelText: l10n.kitchenUtensilWeightLabel,
              errorMaxLines: 4,
            ),
          ),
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

  /// [decoration], 60 high, with a semi-bold error text.
  InputDecoration _sized(BuildContext context, InputDecoration decoration) {
    final theme = Theme.of(context);
    return decoration.copyWith(
      errorStyle: theme.textTheme.labelLarge?.copyWith(
        fontSize: AppFontSizes.bodySmall,
        color: theme.colorScheme.error,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs + AppSpacing.xxs,
      ),
    );
  }
}
