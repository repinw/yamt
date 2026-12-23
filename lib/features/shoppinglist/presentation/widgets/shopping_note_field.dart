import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_field_decoration.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The note of an entry in its sheet, with a few amounts to pick. It saves on
/// "done", on a pick, when the field is left and when the sheet closes.
class ShoppingNoteField extends StatefulWidget {
  /// Creates the field holding [note].
  const new({required this.note, required this.onSave, super.key});

  /// The stored note; empty for none.
  final String note;

  /// Called with the text to store; returns whether that worked.
  final Future<bool> Function(String note) onSave;

  @override
  State<ShoppingNoteField> createState() => _ShoppingNoteFieldState();
}

class _ShoppingNoteFieldState extends State<ShoppingNoteField> {
  // Reads [_stored] on the first build, so that it starts as the first note.
  late final _controller = TextEditingController(text: _stored);
  late final _focus = FocusNode()..addListener(_onFocus);

  /// The note the field last took from the store or handed to it; other text
  /// is still to save. Null after a failed save, so that it is tried again.
  late String? _stored = widget.note;

  @override
  void didUpdateWidget(ShoppingNoteField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.note == oldWidget.note) return;
    // A field without own text follows the note another member sets.
    if (_controller.text.trim() == _stored) _controller.text = widget.note;
    _stored = widget.note;
  }

  void _onFocus() {
    if (!_focus.hasFocus) unawaited(_save());
  }

  Future<void> _save() async {
    final text = _controller.text.trim();
    if (text == _stored) return;
    // At once: a change back while this save still runs is a change, too.
    _stored = text;
    if (!await widget.onSave(text) && _stored == text) _stored = null;
  }

  void _pick(String note) {
    _controller.text = note;
    unawaited(_save());
  }

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PopScope<void>(
      // Closing the sheet with the keyboard open keeps what was typed.
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) unawaited(_save());
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.xs,
          children: [
            TextField(
              key: ShoppingListPageKeys.sheetNoteField,
              controller: _controller,
              focusNode: _focus,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => unawaited(_save()),
              decoration: shoppingFieldDecoration(
                context,
                labelText: l10n.shoppingNoteLabel,
              ),
            ),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                for (final note in [
                  l10n.shoppingNotePick250g,
                  l10n.shoppingNotePick500g,
                  l10n.shoppingNotePick1kg,
                ])
                  ActionChip(
                    key: ShoppingListPageKeys.sheetNotePick(note),
                    label: Text(note),
                    onPressed: () => _pick(note),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
