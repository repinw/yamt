import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The input of the add line: a plus, the text field and a cross that closes
/// the line.
class ShoppingAddInputRow extends StatelessWidget {
  /// Creates the row.
  const new({
    required this.controller,
    required this.focusNode,
    required this.helperText,
    required this.errorText,
    required this.formatter,
    required this.onChanged,
    required this.onSubmit,
    required this.onClose,
    super.key,
  });

  /// Holds the typed text.
  final TextEditingController controller;

  /// The focus of the field.
  final FocusNode focusNode;

  /// What the field says under the text, such as the quantity it reads.
  final String? helperText;

  /// What went wrong with the last change, or null.
  final String? errorText;

  /// Reads the text as it is typed.
  final TextInputFormatter formatter;

  /// Called when the text changes.
  final VoidCallback onChanged;

  /// Called when the keyboard ends the input.
  final VoidCallback onSubmit;

  /// Closes the line.
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: AppSpacing.md),
      child: Row(
        children: [
          const Icon(Icons.add_rounded),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: TextField(
              key: ShoppingListPageKeys.addSheetField,
              controller: controller,
              focusNode: focusNode,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: l10n.shoppingAddFieldHint,
                helperText: helperText,
                errorText: errorText,
              ),
              inputFormatters: [formatter],
              onChanged: (_) => onChanged(),
              onEditingComplete: onSubmit,
            ),
          ),
          IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: onClose,
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
  }
}
