import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'recipe_editor_state.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_line_add_field.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_line_list.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_question.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_split_note.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Page 2 of the guided new recipe: the field that adds ingredient lines,
/// the lines so far, and the ways to read a list in.
class RecipeGuidedIngredientsStep extends StatelessWidget {
  /// Creates the page.
  const new({
    required this.addController,
    required this.editor,
    required this.onAdd,
    required this.onChanged,
    required this.onRemove,
    required this.onMerge,
    required this.onScan,
    required this.onPaste,
    super.key,
  });

  /// Key of the field that adds a line.
  static const addKey = ValueKey<String>('recipe-guided-add-line');

  /// Holds the typed line that is not added yet.
  final TextEditingController addController;

  /// The editor, whose draft holds the lines and whose split tells whether
  /// the last line became several.
  final RecipeEditorState editor;

  /// Adds a typed line.
  final ValueChanged<String> onAdd;

  /// Called with the index and new text of a line the cook changed.
  final void Function(int index, String text) onChanged;

  /// Removes the line at an index.
  final ValueChanged<int> onRemove;

  /// Takes the last split back.
  final VoidCallback onMerge;

  /// Scans pages of a recipe; `null` while something runs.
  final VoidCallback? onScan;

  /// Adds the lines on the clipboard; `null` while something runs.
  final VoidCallback? onPaste;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lines = editor.draft.ingredients;
    final listKey = GlobalObjectKey(addController);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        RecipeQuestion(
          text: l10n.cookbookGuidedIngredientsQuestion,
          lead: l10n.cookbookGuidedIngredientsLead,
        ),
        RecipeLineAddField(
          fieldKey: addKey,
          controller: addController,
          hint: l10n.cookbookGuidedIngredientHint,
          addTooltip: l10n.cookbookGuidedAddIngredient,
          onAdd: onAdd,
          autofocus: true,
          listBelowKey: listKey,
        ),
        RecipeLineList(
          key: listKey,
          lines: lines,
          onChanged: onChanged,
          onRemove: onRemove,
        ),
        if (editor.split case final split?)
          RecipeSplitNote(count: split.count, onMerge: onMerge)
        else if (lines.isNotEmpty)
          Text(
            l10n.cookbookGuidedIngredientCount(lines.length),
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: FoodLabelColors.of(context).muted),
          ),
        Wrap(
          spacing: AppSpacing.xl,
          children: [
            TextButton(
              onPressed: onScan,
              child: Text(l10n.cookbookGuidedPhotoList),
            ),
            TextButton(onPressed: onPaste, child: Text(l10n.recipeEditorPaste)),
          ],
        ),
      ],
    );
  }
}
