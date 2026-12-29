import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/app_input_theme.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_ingredient_lines.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_step_list.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The lines the cook added in the recipe editor, each a field that can be
/// typed into at once, with a button that removes it. [numbered] counts the
/// lines like the steps of a recipe.
///
/// A line keeps its text until the cook leaves the field, taps outside it or
/// presses "done"; then [onChanged] gets the text, which may be empty.
class RecipeLineList extends StatelessWidget {
  /// Creates the list of [lines].
  const new({
    required this.lines,
    required this.onChanged,
    required this.onRemove,
    this.numbered = false,
    this.section = 'ingredient',
    this.rowKey,
    super.key,
  });

  /// Key of the field of the line at [index] in the list named [section]
  /// ("ingredient" or "step").
  static ValueKey<String> fieldKey(String section, int index) =>
      ValueKey<String>('recipe-line-field-$section-$index');

  /// Key of the button that removes the line at [index] in the list named
  /// [section] ("ingredient" or "step").
  static ValueKey<String> removeKey(String section, int index) =>
      ValueKey<String>('recipe-line-remove-$section-$index');

  /// The lines in order.
  final List<RecipeEditorLine> lines;

  /// Called with the index and the new text of a line the cook changed.
  final void Function(int index, String text) onChanged;

  /// Removes the line at an index.
  final ValueChanged<int> onRemove;

  /// Whether each line carries its number.
  final bool numbered;

  /// What the lines are, "ingredient" or "step"; part of the keys of the
  /// field and the remove button of each line.
  final String section;

  /// Key of the whole line at an index, if it needs one.
  final Key Function(int index)? rowKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, line) in lines.indexed)
          DecoratedBox(
            // A line is told apart by the object, so a removed line takes
            // its field with it and the ones after it keep theirs.
            key: ObjectKey(line),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.rule)),
            ),
            child: Row(
              key: rowKey?.call(index),
              spacing: AppSpacing.xs,
              children: [
                // Around the text alone: a line of one line of text stays as
                // high as its button, a longer one keeps clear of the rules.
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      spacing: AppSpacing.xs,
                      children: [
                        if (numbered) RecipeStepNumber(number: index + 1),
                        Expanded(
                          child: _LineField(
                            key: fieldKey(section, index),
                            text: line.text,
                            onChanged: (text) => onChanged(index, text),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  key: removeKey(section, index),
                  tooltip: l10n.cookbookRemoveAction,
                  onPressed: () => onRemove(index),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _LineField extends StatefulWidget {
  const new({required this.text, required this.onChanged, super.key});

  final String text;
  final ValueChanged<String> onChanged;

  @override
  State<_LineField> createState() => _LineFieldState();
}

class _LineFieldState extends State<_LineField> {
  late final _controller = TextEditingController(text: widget.text);
  final _focus = FocusNode();

  /// The text the page knows, so that leaving the field after "done" tells
  /// it nothing twice.
  late String _known = widget.text;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_commitOnFocusLoss);
  }

  @override
  void dispose() {
    _focus
      ..removeListener(_commitOnFocusLoss)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  void _commitOnFocusLoss() {
    if (!_focus.hasFocus) _commit();
  }

  void _commit() {
    final text = _controller.text.trim();
    if (text == _known) return;
    _known = text;
    widget.onChanged(text);
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      focusNode: _focus,
      // A long step grows line by line; "done" ends the edit.
      minLines: 1,
      maxLines: null,
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.done,
      textCapitalization: TextCapitalization.sentences,
      onEditingComplete: () {
        _commit();
        _focus.unfocus();
      },
      // The keyboard may be closed while the field keeps the focus; a tap
      // on "Weiter" or "Speichern" then has to find the edited text. An
      // emptied line waits for "done" or the focus loss: removing it here
      // would shift the lines under the very tap that is still running.
      onTapUpOutside: (_) {
        if (_controller.text.trim().isNotEmpty) _commit();
      },
      style: Theme.of(context).textTheme.bodyLarge
          ?.copyWith(color: FoodLabelColors.of(context).ink),
      decoration: appBareFieldDecoration.copyWith(
        isCollapsed: true,
        contentPadding: EdgeInsets.zero,
      ),
    );
  }
}
