import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_ingredient_lines.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_line_add_field.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_line_list.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_question.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Page 3 of the guided new recipe: the field that adds steps, the steps so
/// far, and a note that saving brings the nutrition estimate.
class RecipeGuidedStepsStep extends StatelessWidget {
  /// Creates the page.
  const new({
    required this.addController,
    required this.steps,
    required this.onAdd,
    required this.onChanged,
    required this.onRemove,
    super.key,
  });

  /// Key of the field that adds a step.
  static const addKey = ValueKey<String>('recipe-guided-add-step');

  /// Holds the typed step that is not added yet.
  final TextEditingController addController;

  /// The steps so far, in order.
  final List<RecipeEditorLine> steps;

  /// Adds a typed step.
  final ValueChanged<String> onAdd;

  /// Called with the index and new text of a step the cook changed.
  final void Function(int index, String text) onChanged;

  /// Removes the step at an index.
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final listKey = GlobalObjectKey(addController);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        RecipeQuestion(
          text: l10n.cookbookGuidedStepsQuestion,
          lead: l10n.cookbookGuidedStepsLead,
        ),
        RecipeLineAddField(
          fieldKey: addKey,
          controller: addController,
          hint: steps.isEmpty
              ? l10n.cookbookGuidedStepHint
              : l10n.cookbookStepHintNext,
          addTooltip: l10n.cookbookGuidedAddStep,
          onAdd: onAdd,
          autofocus: true,
          maxLines: RecipeLineAddField.stepMaxLines,
          listBelowKey: listKey,
        ),
        RecipeLineList(
          key: listKey,
          numbered: true,
          section: 'step',
          lines: steps,
          onChanged: onChanged,
          onRemove: onRemove,
        ),
        Text(
          l10n.cookbookGuidedNutritionNote,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: FoodLabelColors.of(context).muted),
        ),
      ],
    );
  }
}
