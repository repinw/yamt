import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Action buttons for confirming or canceling template creation.
class MealTemplateRecipeActionsRow extends StatelessWidget {
  /// Creates the cancel and create buttons.
  const new({required this.onCancel, required this.onSubmit, super.key});

  /// Called when cancel is tapped.
  final VoidCallback onCancel;

  /// Called when create is tapped.
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: onCancel,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              side: BorderSide(color: colors.outlineVariant),
            ),
            child: Text(l10n.inventoryReceiptReviewCancelAction),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: FilledButton(
            onPressed: onSubmit,
            child: Text(l10n.preparedMealTemplateCreateFromRecipeAction),
          ),
        ),
      ],
    );
  }
}
