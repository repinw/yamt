import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/features/cookbook_new/domain/ingredient_input_split.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_editor_draft.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'recipe_editor_controller.dart';
import 'package:yamt/features/cookbook_new/presentation/models/'
    'recipe_editor_route_args.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_editor_flow.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_editor_actions.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_editor_header.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_editor_scan_progress.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_line_add_field.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_line_list.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_link_failed_card.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_photo_button.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_question.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_split_note.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The loaded recipe editor on one page, for a saved recipe and for a new
/// one that a scan, a pasted text, or an unreadable link starts: the
/// questions with their fields in view, the lines and steps added so far,
/// and the scan, paste, and save actions.
class RecipeEditorForm extends ConsumerStatefulWidget {
  /// Creates the form for the editor [editorId] of [recipeId], which starts
  /// as [args] say.
  const new({
    required this.editorId,
    required this.recipeId,
    required this.args,
    required this.onPendingChanged,
    super.key,
  });

  /// Key of the field that adds an ingredient line.
  static const addIngredientKey = ValueKey<String>('recipe-editor-add-line');

  /// Key of the field that adds a step.
  static const addStepKey = ValueKey<String>('recipe-editor-add-step');

  /// The id of the open editor (see [RecipeEditorController]).
  final String editorId;

  /// The saved recipe to change; `null` for a new one.
  final String? recipeId;

  /// How a new recipe's editor starts. With the link of a page that could
  /// not be read, a card offers to read it again.
  final RecipeEditorRouteArgs args;

  /// Called with whether a typed line waits in a field that adds lines.
  final ValueChanged<bool> onPendingChanged;

  @override
  ConsumerState<RecipeEditorForm> createState() => _RecipeEditorFormState();
}

class _RecipeEditorFormState extends ConsumerState<RecipeEditorForm> {
  late final TextEditingController _name;
  final _ingredient = TextEditingController();
  final _step = TextEditingController();

  RecipeEditorController get _controller => ref.read(
    recipeEditorControllerProvider(widget.editorId, widget.recipeId).notifier,
  );

  @override
  void initState() {
    super.initState();
    final editor = ref.read(
      recipeEditorControllerProvider(widget.editorId, widget.recipeId),
    );
    _name = TextEditingController(text: editor.value?.draft.name ?? '');
    _ingredient.addListener(_reportPending);
    _step.addListener(_reportPending);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final args = widget.args;
      if (args.recipeUrl case final url?) _controller.setRecipeUrl(url);
      if (args.portions case final portions?) _controller.setPortions(portions);
      if (args.name.isNotEmpty) {
        _controller.setName(args.name);
      }
      if (args.sharedText case final text?) {
        unawaited(RecipeEditorFlow.pasteText(context, _controller, text));
      }
      switch (args.start) {
        case RecipeEditorStart.blank:
          break;
        case RecipeEditorStart.scan:
          unawaited(RecipeEditorFlow.scan(context, _controller));
        case RecipeEditorStart.paste:
          unawaited(RecipeEditorFlow.paste(context, _controller));
      }
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _ingredient.dispose();
    _step.dispose();
    super.dispose();
  }

  void _reportPending() => widget.onPendingChanged(
    _ingredient.text.trim().isNotEmpty || _step.text.trim().isNotEmpty,
  );

  /// [draft] with the typed lines that are not added yet.
  RecipeEditorDraft _withPending(RecipeEditorDraft draft) => draft
      .withAddedLines(.ingredients, splitIngredientInput(_ingredient.text))
      .withAddedLines(.steps, [_step.text]);

  Future<void> _save() async {
    // A typed line counts without its own plus.
    if (_ingredient.text.trim().isNotEmpty) {
      _controller.addIngredients(_ingredient.text);
      _ingredient.clear();
    }
    if (_step.text.trim().isNotEmpty) {
      _controller.addLine(.steps, _step.text);
      _step.clear();
    }
    await RecipeEditorFlow.save(
      context,
      _controller,
      isNew: widget.recipeId == null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = recipeEditorControllerProvider(
      widget.editorId,
      widget.recipeId,
    );
    // A scan or paste names the recipe while it has no name; the field shows
    // it.
    ref.listen(provider.select((editor) => editor.value?.draft.name), (
      _,
      name,
    ) {
      if (name != null && _name.text != name) _name.text = name;
    });
    final editor = ref.watch(provider).requireValue!;
    final draft = editor.draft;
    final failedLink = widget.args.recipeUrl;
    final pending = Listenable.merge([_ingredient, _step]);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (editor.isScanning) const RecipeEditorScanProgress(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.md,
                children: [
                  RecipeEditorHeader(
                    nameController: _name,
                    onNameChanged: _controller.setName,
                    portions: draft.portions,
                    onPortionsChanged: _controller.setPortions,
                    namePhoto: RecipePhotoButton(
                      photo: draft.photo,
                      original: draft.original,
                      onPressed: () => unawaited(
                        RecipeEditorFlow.pickPhoto(context, _controller),
                      ),
                    ),
                  ),
                  // Until the cook has lines, say why the link gave none. A
                  // photo or a typed line would not survive reading the page
                  // again, so they take the offer away.
                  if (failedLink != null && draft.photo == null)
                    ListenableBuilder(
                      listenable: pending,
                      builder: (context, _) => _withPending(draft).isEmpty
                          ? RecipeLinkFailedCard(
                              recipeUrl: failedLink,
                              name: draft.name,
                              portions: draft.portionsSetFrom(
                                widget.args.portions,
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  const SizedBox(height: AppSpacing.xs),
                  RecipeQuestion(text: l10n.cookbookGuidedIngredientsQuestion),
                  RecipeLineList(
                    lines: draft.ingredients,
                    onChanged: (index, text) => RecipeEditorFlow.editLine(
                      context,
                      _controller,
                      draft,
                      .ingredients,
                      index,
                      text,
                    ),
                    onRemove: (index) => RecipeEditorFlow.removeLine(
                      context,
                      _controller,
                      draft,
                      .ingredients,
                      index,
                    ),
                  ),
                  if (editor.split case final split?)
                    RecipeSplitNote(
                      count: split.count,
                      onMerge: _controller.mergeSplit,
                    ),
                  RecipeLineAddField(
                    fieldKey: RecipeEditorForm.addIngredientKey,
                    controller: _ingredient,
                    hint: l10n.cookbookEditIngredientHint,
                    addTooltip: l10n.cookbookGuidedAddIngredient,
                    onAdd: _controller.addIngredients,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  RecipeQuestion(
                    text: l10n.cookbookGuidedStepsQuestion,
                    note: l10n.cookbookEditStepsOptional,
                  ),
                  RecipeLineList(
                    numbered: true,
                    section: 'step',
                    lines: draft.steps,
                    onChanged: (index, text) => RecipeEditorFlow.editLine(
                      context,
                      _controller,
                      draft,
                      .steps,
                      index,
                      text,
                    ),
                    onRemove: (index) => RecipeEditorFlow.removeLine(
                      context,
                      _controller,
                      draft,
                      .steps,
                      index,
                    ),
                  ),
                  RecipeLineAddField(
                    fieldKey: RecipeEditorForm.addStepKey,
                    controller: _step,
                    hint: draft.steps.isEmpty
                        ? l10n.cookbookGuidedStepHint
                        : l10n.cookbookStepHintNext,
                    addTooltip: l10n.cookbookGuidedAddStep,
                    onAdd: (text) => _controller.addLine(.steps, text),
                  ),
                ],
              ),
            ],
          ),
        ),
        ListenableBuilder(
          listenable: pending,
          builder: (context, _) => RecipeEditorActions(
            draft: _withPending(draft),
            isSaving: editor.isSaving,
            onScan: editor.isBusy
                ? null
                : () => unawaited(RecipeEditorFlow.scan(context, _controller)),
            onPaste: editor.isBusy
                ? null
                : () => unawaited(RecipeEditorFlow.paste(context, _controller)),
            onSave: !editor.isBusy && _withPending(draft).canSave
                ? () => unawaited(_save())
                : null,
          ),
        ),
      ],
    );
  }
}
