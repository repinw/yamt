import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_leave_guard.dart';
import 'package:yamt/core/widgets/app_snack_bar_floor.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_edit_controller.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_edit_save_flow.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_editor_flow.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_editor_page.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_edit_lines.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_edit_portions.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_flow_top_bar.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_line_add_field.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_line_list.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_photo_button.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_question.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The fields of "Bearbeiten": photo and name, portions, the ingredient lines,
/// the steps, and "Weiter". Leaving with changes asks.
class RecipeEditForm extends ConsumerStatefulWidget {
  /// Creates the form.
  const new({required this.recipeId, required this.versionId, super.key});

  /// Key of the name field.
  static const nameKey = ValueKey<String>('recipe-editor-name');

  /// Key of "Zutat hinzufügen" and of the field it opens.
  static const addLineKey = ValueKey<String>('recipe-editor-add-line');

  /// Key of the field that adds a step.
  static const addStepKey = ValueKey<String>('recipe-editor-add-step');

  /// Key of the step at [index].
  static ValueKey<String> stepKey(int index) =>
      ValueKey<String>('recipe-editor-step-$index');

  /// The saved recipe.
  final String recipeId;

  /// The Fassung the edit starts from; `null` for the Original.
  final String? versionId;

  @override
  ConsumerState<RecipeEditForm> createState() => _RecipeEditFormState();
}

class _RecipeEditFormState extends ConsumerState<RecipeEditForm> {
  late final TextEditingController _name;
  final _ingredient = TextEditingController();
  final _step = TextEditingController();
  bool _isAdding = false;
  // "Weiter" runs: a second tap would open a second sheet.
  bool _isContinuing = false;

  RecipeEditControllerProvider get _provider =>
      recipeEditControllerProvider(widget.recipeId, widget.versionId);

  RecipeEditController get _controller => ref.read(_provider.notifier);

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(
      text: ref.read(_provider).requireValue!.draft.name,
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _ingredient.dispose();
    _step.dispose();
    super.dispose();
  }

  // A typed line counts without its own plus.
  void _commitTyped() {
    if (_ingredient.text.trim().isNotEmpty) {
      _controller.addIngredients(_ingredient.text);
      _ingredient.clear();
    }
    if (_step.text.trim().isNotEmpty) {
      _controller.addStep(_step.text);
      _step.clear();
    }
  }

  Future<void> _continue() async {
    if (_isContinuing) return;
    _commitTyped();
    // Leaving a field keeps its text.
    FocusManager.instance.primaryFocus?.unfocus();
    FocusManager.instance.applyFocusChangesIfNeeded();
    final draft = ref.read(_provider).value?.draft;
    if (draft == null) return;
    _isContinuing = true;
    try {
      await RecipeEditSaveFlow.save(context, draft, _controller);
    } finally {
      _isContinuing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final edit = ref.watch(_provider).requireValue!;
    final draft = edit.draft;
    final muted = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: colors.muted);
    final pending = Listenable.merge([_ingredient, _step]);
    return ListenableBuilder(
      listenable: pending,
      builder: (context, child) => AppLeaveGuard(
        isDirty:
            draft.hasChanges ||
            _ingredient.text.trim().isNotEmpty ||
            _step.text.trim().isNotEmpty,
        title: l10n.commonDiscardChangesQuestion,
        consequence: l10n.recipeEditorDiscardBody,
        child: child!,
      ),
      child: Scaffold(
        backgroundColor: colors.paper,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RecipeFlowTopBar(
                closeKey: RecipeEditorPage.closeKey,
                onClose: edit.isSaving
                    ? null
                    : () => Navigator.of(context).maybePop(),
                caption: l10n.recipeEditorEdit,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.md,
                    children: [
                      Row(
                        spacing: AppSpacing.md,
                        children: [
                          RecipePhotoButton(
                            photo: draft.photo,
                            original: draft.saved,
                            onPressed: () => unawaited(
                              RecipeEditorFlow.choosePhoto(
                                context,
                                canUseCamera: _controller.canUseCamera(),
                                pick: _controller.pickPhoto,
                              ),
                            ),
                          ),
                          Expanded(
                            child: TextField(
                              key: RecipeEditForm.nameKey,
                              controller: _name,
                              onChanged: (name) => _controller.change(
                                (draft) => draft.withName(name),
                              ),
                              minLines: 1,
                              maxLines: 3,
                              keyboardType: TextInputType.text,
                              textInputAction: TextInputAction.done,
                              textCapitalization: TextCapitalization.sentences,
                              decoration: InputDecoration(
                                labelText: l10n.recipeEditNameLabel,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(l10n.recipeEditNameShared, style: muted),
                      RecipeEditPortions(
                        portions: draft.portions,
                        originalPortions: draft.originalPortions,
                        onChanged: (portions) => _controller.change(
                          (draft) => draft.withPortions(portions),
                        ),
                      ),
                      RecipeEditLines(
                        recipeId: widget.recipeId,
                        versionId: widget.versionId,
                      ),
                      if (_isAdding)
                        RecipeLineAddField(
                          fieldKey: RecipeEditForm.addLineKey,
                          controller: _ingredient,
                          hint: l10n.cookbookEditIngredientHint,
                          addTooltip: l10n.cookbookGuidedAddIngredient,
                          onAdd: _controller.addIngredients,
                          autofocus: true,
                        )
                      else
                        TextButton.icon(
                          key: RecipeEditForm.addLineKey,
                          onPressed: () => setState(() => _isAdding = true),
                          icon: const Icon(Icons.add_rounded),
                          label: Text(l10n.cookbookGuidedAddIngredient),
                        ),
                      RecipeQuestion(
                        text: l10n.cookbookGuidedStepsQuestion,
                        note: l10n.cookbookEditStepsOptional,
                      ),
                      RecipeLineList(
                        numbered: true,
                        section: 'step',
                        rowKey: RecipeEditForm.stepKey,
                        lines: draft.steps,
                        onChanged: _controller.setStep,
                        onRemove: _controller.removeStep,
                      ),
                      RecipeLineAddField(
                        fieldKey: RecipeEditForm.addStepKey,
                        controller: _step,
                        hint: draft.steps.isEmpty
                            ? l10n.cookbookGuidedStepHint
                            : l10n.cookbookStepHintNext,
                        addTooltip: l10n.cookbookGuidedAddStep,
                        onAdd: _controller.addStep,
                        maxLines: RecipeLineAddField.stepMaxLines,
                      ),
                    ],
                  ),
                ),
              ),
              AppSnackBarFloor(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: FilledButton(
                    onPressed: edit.isSaving
                        ? null
                        : () => unawaited(_continue()),
                    child: Text(l10n.cookbookContinueAction),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
