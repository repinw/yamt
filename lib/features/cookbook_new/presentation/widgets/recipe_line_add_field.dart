import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/food_label_colors.dart';

/// The field of the recipe editor that adds a line: the typed text of
/// [controller] goes to [onAdd] with the plus button or Enter, and the field
/// empties and keeps the keyboard for the next line. An empty field adds
/// nothing, and Enter then closes the keyboard.
class RecipeLineAddField extends StatefulWidget {
  /// Creates the field that adds the text of [controller] with [onAdd].
  const new({
    required this.controller,
    required this.hint,
    required this.addTooltip,
    required this.onAdd,
    required this.fieldKey,
    this.autofocus = false,
    super.key,
  });

  /// The typed text, which the page may also read while it is not added.
  final TextEditingController controller;

  /// The hint of the empty field, such as "z. B. 1 Zwiebel".
  final String hint;

  /// Name of the plus button.
  final String addTooltip;

  /// Adds a typed line.
  final ValueChanged<String> onAdd;

  /// Key of the text field.
  final Key fieldKey;

  /// Whether the field takes the focus when it shows.
  final bool autofocus;

  @override
  State<RecipeLineAddField> createState() => _RecipeLineAddFieldState();
}

class _RecipeLineAddFieldState extends State<RecipeLineAddField> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _submit() {
    final text = widget.controller.text;
    if (text.trim().isEmpty) {
      _focus.unfocus();
      return;
    }
    widget.onAdd(text);
    widget.controller.clear();
    // The new line pushes the field down; once it is laid out, scroll just
    // enough to show the whole field again.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Scrollable.ensureVisible(
        context,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: widget.fieldKey,
      controller: widget.controller,
      focusNode: _focus,
      autofocus: widget.autofocus,
      onEditingComplete: _submit,
      textInputAction: TextInputAction.done,
      textCapitalization: TextCapitalization.sentences,
      style: Theme.of(context).textTheme.bodyLarge
          ?.copyWith(color: FoodLabelColors.of(context).ink),
      decoration: InputDecoration(
        hintText: widget.hint,
        suffixIcon: IconButton.filled(
          tooltip: widget.addTooltip,
          onPressed: _submit,
          icon: const Icon(Icons.add_rounded),
        ),
      ),
    );
  }
}
