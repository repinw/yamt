import 'package:material_ui/material_ui.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Dialog to edit the store name of a receipt.
class ReceiptStoreNameDialog extends StatefulWidget {
  /// Creates a [ReceiptStoreNameDialog].
  const new({required this.initialName, super.key});

  /// The current store name.
  final String initialName;

  /// Shows the dialog and returns the trimmed name or null if cancelled.
  static Future<String?> show(BuildContext context, String? currentName) {
    return showDialog<String>(
      context: context,
      builder: (context) =>
          ReceiptStoreNameDialog(initialName: currentName ?? ''),
    );
  }

  @override
  State<ReceiptStoreNameDialog> createState() => _ReceiptStoreNameDialogState();
}

class _ReceiptStoreNameDialogState extends State<ReceiptStoreNameDialog> {
  // Owned by the dialog: it must outlive the close animation.
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n?.receiptReviewStoreEdit ?? 'Händler anpassen'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(
          labelText: l10n?.receiptReviewStoreLabel ?? 'Händlername',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n?.inventoryReceiptReviewCancelAction ?? 'Abbrechen'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: Text(l10n?.inventoryReceiptReviewSaveAction ?? 'Speichern'),
        ),
      ],
    );
  }
}
