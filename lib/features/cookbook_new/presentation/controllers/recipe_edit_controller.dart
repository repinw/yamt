import 'dart:developer' show log;

import 'package:collection/collection.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/cookbook_new/application/recipe_draft_service.dart';
import 'package:yamt/features/cookbook_new/application/recipe_version_service.dart';
import 'package:yamt/features/cookbook_new/data/recipe_version_repository.dart';
import 'package:yamt/features/cookbook_new/domain/ingredient_input_split.dart';
import 'package:yamt/features/cookbook_new/domain/last_time_kept.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_edit_draft.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_ingredient_lines.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_controller.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_editor_state.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/shown_recipe.dart';
import 'package:yamt/features/inventory/data/prepared_meal_image_picker.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_template_repository.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

part 'recipe_edit_controller.g.dart';

/// The open "Bearbeiten": the draft and the last split of a typed line.
typedef RecipeEditState = ({
  RecipeEditDraft draft,
  IngredientSplit? split,
  bool isSaving,
});

/// Holds "Bearbeiten" of the saved recipe [recipeId], starting from its
/// Fassung [versionId] or from the Original. The state is `null` when the
/// recipe is gone.
@riverpod
class RecipeEditController extends _$RecipeEditController {
  @override
  Future<RecipeEditState?> build(String recipeId, String? versionId) async {
    // Read once, ahead of any await: a later change must not reset the cook's
    // edits. "Wie letztes Mal" is what the page shows, without the lines left
    // out.
    final lastTime = versionId == lastCookVersionId
        ? ref
              .read(shownRecipeProvider(recipeId))
              .value
              ?.lastTime
              ?.withoutOmitted
        : null;
    final templates = ref.watch(preparedMealTemplateRepositoryProvider);
    final versions = ref.watch(recipeVersionRepositoryProvider);
    final saved = (await templates.readAll()).firstWhereOrNull(
      (t) => t.id == recipeId,
    );
    if (saved == null) return null;
    final version = switch (versionId) {
      null => null,
      // Never the Original in its place.
      lastCookVersionId =>
        lastTime ?? (throw StateError('"Wie letztes Mal" is not shown.')),
      final id => await versions.load(id),
    };
    return (
      draft: RecipeEditDraft.from(saved, version),
      split: null,
      isSaving: false,
    );
  }

  /// Whether the device can take the photo with its camera.
  bool canUseCamera() =>
      ref.read(preparedMealImagePickerProvider).supportsCamera;

  /// Takes the photo with the camera, or picks it from the files without
  /// [camera]. Returns `false` when that failed.
  Future<bool> pickPhoto({required bool camera}) async {
    final picker = ref.read(preparedMealImagePickerProvider);
    try {
      final bytes = await (camera
          ? picker.pickFromCamera()
          : picker.pickFromFile());
      if (bytes != null && ref.mounted) {
        change((draft) => draft.withPhoto(bytes));
      }
      return true;
    } on Object catch (error, stackTrace) {
      log(
        'Picking the recipe photo failed.',
        name: 'RecipeEditController',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  /// Applies [apply] to the draft.
  void change(RecipeEditDraft Function(RecipeEditDraft draft) apply) {
    final edit = state.value;
    if (edit != null) {
      state = AsyncData((
        draft: apply(edit.draft),
        split: null,
        isSaving: edit.isSaving,
      ));
    }
  }

  /// Adds the typed [text] to the lines; a comma or semicolon splits it into
  /// several, which [mergeSplit] takes back.
  void addIngredients(String text) {
    final lines = splitIngredientInput(text);
    if (lines.isEmpty) return;
    change((draft) => draft.withAddedRows(lines));
    final edit = state.value;
    if (edit != null && lines.length > 1) {
      state = AsyncData((
        draft: edit.draft,
        split: (text: text.trim(), count: lines.length),
        isSaving: edit.isSaving,
      ));
    }
  }

  /// Puts the lines of the last split back as the one line that was typed.
  void mergeSplit() {
    if (state.value?.split case final split?) {
      change((draft) => draft.withMergedRows(split.count, split.text));
    }
  }

  /// Adds the step [text].
  void addStep(String text) {
    if (text.trim().isEmpty) return;
    change(
      (draft) => draft.withSteps([
        ...draft.steps,
        RecipeEditorLine(text: text.trim()),
      ]),
    );
  }

  /// Sets the step at [index] to [text]; an empty one removes it.
  void setStep(int index, String text) => change(
    (draft) => draft.withSteps(
      text.trim().isEmpty
          ? ([...draft.steps]..removeAt(index))
          : ([...draft.steps]..[index] = RecipeEditorLine(text: text)),
    ),
  );

  /// Removes the step at [index].
  void removeStep(int index) =>
      change((draft) => draft.withSteps([...draft.steps]..removeAt(index)));

  /// The stored versions of the recipe, the oldest first; `null` when they
  /// cannot be read.
  Future<List<RecipeVersion>?> versions() async {
    try {
      return await ref.read(recipeVersionServiceProvider).ofRecipe(recipeId);
    } on Object catch (error, stackTrace) {
      log(
        'Reading the Fassungen failed.',
        name: 'RecipeEditController',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// Stores the name and photo when they changed. Returns `false` when that
  /// failed.
  Future<bool> saveNameAndPhoto() => _saving(_writeNameAndPhoto);

  /// Stores the name and photo, then the draft as the Fassung [name]: onto
  /// [onto], else as a new one. A draft that changes no lines, steps, or
  /// portions only renames [onto]. The recipe page shows it then. Returns
  /// whether that worked.
  Future<bool> saveVersion({required String name, RecipeVersion? onto}) =>
      _saving((draft) async {
        // Read ahead: the page may be gone after an await.
        final service = ref.read(recipeVersionServiceProvider);
        final shown = ref.read(recipeControllerProvider(recipeId).notifier);
        await _writeNameAndPhoto(draft);
        final saved = onto == null
            ? await service.saveNew(
                recipe: draft.saved,
                content: draft.content,
                name: name,
              )
            : draft.hasContentChanges
            ? await service.saveOnto(onto, content: draft.content, name: name)
            : await service.rename(onto, name);
        shown.showVersion(saved.id);
      });

  Future<void> _writeNameAndPhoto(RecipeEditDraft draft) async {
    if (!draft.hasRecipeChanges) return;
    await ref
        .read(recipeDraftServiceProvider)
        .saveNameAndPhoto(recipeId, name: draft.savedName, photo: draft.photo);
  }

  // Keeps the editor alive and locked while [save] runs.
  Future<bool> _saving(
    Future<void> Function(RecipeEditDraft draft) save,
  ) async {
    final draft = state.value?.draft;
    if (draft == null) return false;
    final link = ref.keepAlive();
    _setSaving(isSaving: true);
    try {
      await save(draft);
      return true;
    } on Object catch (error, stackTrace) {
      log(
        'Saving the recipe failed.',
        name: 'RecipeEditController',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    } finally {
      if (ref.mounted) _setSaving(isSaving: false);
      link.close();
    }
  }

  void _setSaving({required bool isSaving}) {
    final edit = state.value;
    if (edit != null) {
      state = AsyncData((
        draft: edit.draft,
        split: edit.split,
        isSaving: isSaving,
      ));
    }
  }
}
