import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_shopping_constants.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The input of the tray, and beside it the import of a whole list, or, once
/// something is typed, the send button.
class ShoppingTrayInput extends StatelessWidget {
  /// Creates the input.
  const new({
    required this.controller,
    required this.focusNode,
    required this.isTyping,
    required this.onChanged,
    required this.onSubmit,
    required this.onImport,
    super.key,
  });

  /// Holds the typed text.
  final TextEditingController controller;

  /// Focus of the input.
  final FocusNode focusNode;

  /// Whether something is typed.
  final bool isTyping;

  /// Called when the text changes.
  final ValueChanged<String> onChanged;

  /// Adds what is typed.
  final VoidCallback onSubmit;

  /// Opens the import.
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppShopping.trayFieldHeight / 2),
      borderSide: BorderSide(color: colors.outlineVariant),
    );
    return Row(
      spacing: AppSpacing.xs,
      children: [
        Expanded(
          child: TextField(
            key: ShoppingListPageKeys.trayInput,
            controller: controller,
            focusNode: focusNode,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            style: theme.textTheme.bodyLarge,
            decoration: InputDecoration(
              hintText: l10n.shoppingTrayInputHint,
              filled: true,
              fillColor: colors.surface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xxl,
                vertical: AppSpacing.md,
              ),
              border: border,
              enabledBorder: border,
              focusedBorder: border.copyWith(
                borderSide: BorderSide(color: colors.onSurface),
              ),
            ),
            onChanged: onChanged,
            // Keeps the keyboard open for the next product.
            onEditingComplete: onSubmit,
          ),
        ),
        SizedBox.square(
          dimension: AppShopping.trayFieldHeight,
          child: isTyping
              ? IconButton.filled(
                  key: ShoppingListPageKeys.traySend,
                  tooltip: l10n.shoppingListAddAction,
                  onPressed: onSubmit,
                  icon: const Icon(Icons.arrow_upward_rounded),
                )
              : IconButton.filledTonal(
                  key: ShoppingListPageKeys.importButton,
                  tooltip: l10n.shoppingAddLineImportAction,
                  onPressed: onImport,
                  icon: const Icon(Icons.playlist_add_rounded),
                ),
        ),
      ],
    );
  }
}
