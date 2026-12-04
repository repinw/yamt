import 'package:meta/meta.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_editor_draft.dart';

/// A typed ingredient line that `count` lines came from: the `text` as it was
/// typed, so that "Als eine Zeile" can put it back.
typedef IngredientSplit = ({String text, int count});

/// The open recipe editor: the draft and what is running on it.
@immutable
class RecipeEditorState {
  /// Creates the state of an editor that holds [draft].
  const new({
    required this.draft,
    this.isScanning = false,
    this.isSaving = false,
    this.split,
  });

  /// The new recipe, or the changes to a saved one.
  final RecipeEditorDraft draft;

  /// Whether a scan or paste is taking or reading its pages or text.
  final bool isScanning;

  /// Whether the recipe is being saved.
  final bool isSaving;

  /// The last typed line that became several lines, while it is the last
  /// change; `null` after any other change of the draft.
  final IngredientSplit? split;

  /// Whether a scan or a save is running.
  bool get isBusy => isScanning || isSaving;

  /// Whether the draft can be saved and nothing is running.
  bool get canSave => !isBusy && draft.canSave;

  /// Copies the state. A new [draft] ends the [split].
  RecipeEditorState copyWith({
    RecipeEditorDraft? draft,
    bool? isScanning,
    bool? isSaving,
  }) => RecipeEditorState(
    draft: draft ?? this.draft,
    isScanning: isScanning ?? this.isScanning,
    isSaving: isSaving ?? this.isSaving,
    split: draft == null ? split : null,
  );

  /// The state with [draft], where the line typed as [split] became lines.
  RecipeEditorState withSplit(RecipeEditorDraft draft, IngredientSplit split) =>
      RecipeEditorState(
        draft: draft,
        isScanning: isScanning,
        isSaving: isSaving,
        split: split,
      );
}
