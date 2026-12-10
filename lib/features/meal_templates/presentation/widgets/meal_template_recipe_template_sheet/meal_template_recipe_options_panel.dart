import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// An elegant expandable panel for advanced template configuration.
class MealTemplateRecipeOptionsPanel extends StatelessWidget {
  /// Creates the panel.
  const new({
    required this.isExpanded,
    required this.nameController,
    required this.portionsController,
    required this.portionsErrorText,
    required this.onToggle,
    super.key,
  });

  /// Whether the name and portions fields show.
  final bool isExpanded;

  /// The controller of the name field.
  final TextEditingController nameController;

  /// The controller of the portions field.
  final TextEditingController portionsController;

  /// The error below the portions field, if any.
  final String? portionsErrorText;

  /// Called when the panel title is tapped.
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppInkWell(
          onTap: onToggle,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Row(
              children: [
                Icon(
                  Icons.tune_rounded,
                  color: isExpanded ? colors.primary : colors.onSurfaceVariant,
                  size: AppSizes.iconSmall,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    l10n.preparedMealTemplateAdvancedOptionsTitle,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: isExpanded
                          ? colors.primary
                          : colors.onSurfaceVariant,
                    ),
                  ),
                ),
                AnimatedRotation(
                  turns: isExpanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          child: !isExpanded
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Column(
                    children: [
                      TextField(
                        controller: nameController,
                        style: theme.textTheme.bodyMedium,
                        decoration: InputDecoration(
                          labelText: l10n.preparedMealTemplateNameLabel,
                          helperText: l10n.preparedMealTemplateNameHelper,
                          prefixIcon: const Icon(
                            Icons.drive_file_rename_outline_rounded,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextField(
                        controller: portionsController,
                        keyboardType: TextInputType.number,
                        style: theme.textTheme.bodyMedium,
                        decoration: InputDecoration(
                          labelText: l10n.preparedMealTemplatePortionsLabel,
                          helperText: l10n.preparedMealTemplatePortionsHelper,
                          errorText: portionsErrorText,
                          prefixIcon: const Icon(Icons.restaurant_rounded),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}
