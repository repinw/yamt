import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/app_sheet.dart';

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
class AppInputSheet extends StatefulWidget {
  /// Creates the field with the button labelled [actionLabel].
  const new({
    required this.actionLabel,
    this.initialValue = '',
    super.key,
  });

  /// Key of the text field.
  static const fieldKey = Key('app_input_sheet_field');

  /// Key of the main button.
  static const submitKey = Key('app_input_sheet_submit');

  /// The label of the main button.
  final String actionLabel;

  /// The text the field starts with.
  final String initialValue;

  @override
  State<AppInputSheet> createState() => _AppInputSheetState();
}

class _AppInputSheetState extends State<AppInputSheet> {
  late final _controller = TextEditingController(text: widget.initialValue);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => Navigator.of(context).pop(_controller.text);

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
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
          ),
        ),
        FilledButton(
          key: AppInputSheet.submitKey,
          onPressed: _submit,
          child: Text(widget.actionLabel),
        ),
      ],
    );
  }
}
