import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/core/widgets/app_unit_field.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The small sheet of "Bearbeiten" with one field: a new amount or another
/// food. It returns the typed text, or `null` when it is closed.
class RecipeEditInputSheet extends StatefulWidget {
  /// Creates the sheet [title] with the field that holds [initial].
  const new({
    required this.title,
    required this.fieldKey,
    this.initial = '',
    this.unit,
    this.isNumber = false,
    super.key,
  });

  /// The title of the sheet.
  final String title;

  /// Key of the field.
  final Key fieldKey;

  /// What the field holds at first, selected.
  final String initial;

  /// The unit after a number.
  final String? unit;

  /// Whether the field takes a number.
  final bool isNumber;

  @override
  State<RecipeEditInputSheet> createState() => _RecipeEditInputSheetState();
}

class _RecipeEditInputSheetState extends State<RecipeEditInputSheet> {
  late final _controller = TextEditingController.fromValue(
    TextEditingValue(
      text: widget.initial,
      selection: TextSelection(
        baseOffset: 0,
        extentOffset: widget.initial.length,
      ),
    ),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _apply() => Navigator.of(context).pop(_controller.text);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppSheet(
      title: widget.title,
      footer: FilledButton(
        onPressed: _apply,
        child: Text(l10n.cookPickerApply),
      ),
      child: TextField(
        key: widget.fieldKey,
        controller: _controller,
        autofocus: true,
        keyboardType: widget.isNumber
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        textInputAction: TextInputAction.done,
        textCapitalization: TextCapitalization.sentences,
        onSubmitted: (_) => _apply(),
        decoration: switch (widget.unit) {
          null => const InputDecoration(),
          final unit => appUnitFieldDecoration(
            controller: _controller,
            unit: unit,
          ),
        },
      ),
    );
  }
}
