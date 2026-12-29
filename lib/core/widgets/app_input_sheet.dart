import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/core/widgets/app_unit_field.dart';

/// Asks for one text value in a sheet that sits on the keyboard.
///
/// The field has focus, the main button labelled [actionLabel] stands beside
/// it, and the keyboard's done key does the same as the button. Returns the
/// text as typed, and null on every way out: the X, the scrim, system back and
/// a drag down. The caller trims and decides what an empty text means.
Future<String?> showAppInputSheet(
  BuildContext context, {
  required String title,
  required String actionLabel,
  String initialValue = '',
}) {
  return showAppSheet<String>(
    context,
    builder: (_) => AppSheet(
      title: title,
      child: AppInputSheet(
        actionLabel: actionLabel,
        initialValue: initialValue,
      ),
    ),
  );
}

/// The content of an input sheet: one field with the main button beside it.
///
/// A caller that needs more than the typed text back passes its own
/// [AppInputSheet.controller] and [AppInputSheet.onSubmit].
class AppInputSheet extends StatefulWidget {
  /// Creates the field with the button labelled [actionLabel].
  const new({
    required this.actionLabel,
    this.initialValue = '',
    this.controller,
    this.keyboardType,
    this.suffixText,
    this.canSubmit,
    this.onSubmit,
    super.key,
  });

  /// Key of the text field.
  static const fieldKey = Key('app_input_sheet_field');

  /// Key of the main button.
  static const submitKey = Key('app_input_sheet_submit');

  /// The label of the main button.
  final String actionLabel;

  /// The text the field starts with, without a [controller].
  final String initialValue;

  /// The text of the field, owned by the caller.
  final TextEditingController? controller;

  /// The keyboard of the field.
  final TextInputType? keyboardType;

  /// The unit after the text, such as "g".
  final String? suffixText;

  /// Whether the main button can be tapped for a text; without it, always.
  final bool Function(String text)? canSubmit;

  /// Takes the text instead of the sheet closing with it.
  final ValueChanged<String>? onSubmit;

  @override
  State<AppInputSheet> createState() => _AppInputSheetState();
}

class _AppInputSheetState extends State<AppInputSheet> {
  late final TextEditingController _controller =
      widget.controller ?? TextEditingController(text: widget.initialValue);

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  bool get _canSubmit => widget.canSubmit?.call(_controller.text) ?? true;

  void _submit() {
    if (!_canSubmit) return;
    final onSubmit = widget.onSubmit;
    if (onSubmit != null) return onSubmit(_controller.text);
    Navigator.of(context).pop(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.xs,
      children: [
        Expanded(
          child: TextField(
            key: AppInputSheet.fieldKey,
            controller: _controller,
            autofocus: true,
            keyboardType: widget.keyboardType,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            decoration: switch (widget.suffixText) {
              null => const InputDecoration(),
              final unit => appUnitFieldDecoration(
                controller: _controller,
                unit: unit,
              ),
            },
            onSubmitted: (_) => _submit(),
          ),
        ),
        ValueListenableBuilder(
          valueListenable: _controller,
          builder: (context, _, _) => FilledButton(
            key: AppInputSheet.submitKey,
            onPressed: _canSubmit ? _submit : null,
            child: Text(widget.actionLabel),
          ),
        ),
      ],
    );
  }
}
