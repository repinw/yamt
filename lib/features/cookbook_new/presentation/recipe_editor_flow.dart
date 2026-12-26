import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_editor_draft.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'recipe_editor_controller.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Where the recipe photo comes from.
enum RecipePhotoSource {
  /// Taken with the camera.
  camera,

  /// Picked from the files.
  files,
}

/// What the cook does in the recipe editor with a controller call and a
/// message: scan, paste, photo, removing a line with its undo, and saving.
/// The guided pages of a new recipe and the page that edits a recipe share
/// them.
abstract final class RecipeEditorFlow {
  const new _();

  /// Key of the snack bar after a line was removed.
  static const removedKey = ValueKey<String>('recipe-editor-line-removed');

  /// Takes pages and reads them; says so when that failed.
  static Future<void> scan(
    BuildContext context,
    RecipeEditorController controller,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    if (!await controller.scan()) {
      messenger.showAppSnackBar(
        l10n.recipeFromListScanFailed,
        tone: AppSnackBarTone.error,
      );
    }
  }

  /// Reads the text on the clipboard into the draft.
  static Future<void> paste(
    BuildContext context,
    RecipeEditorController controller,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final clipboard = await Clipboard.getData(Clipboard.kTextPlain);
    if (!context.mounted) return;
    if (await pasteText(context, controller, clipboard?.text ?? '') ==
        RecipePasteResult.empty) {
      messenger.showAppSnackBar(
        l10n.recipeEditorPasteEmpty,
        tone: AppSnackBarTone.info,
      );
    }
  }

  /// Reads [text], such as a shared one, into the draft; says so when it is
  /// too long.
  static Future<RecipePasteResult> pasteText(
    BuildContext context,
    RecipeEditorController controller,
    String text,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final result = await controller.paste(text);
    if (result == RecipePasteResult.tooLong) {
      messenger.showAppSnackBar(
        l10n.recipeEditorPasteTooLong,
        tone: AppSnackBarTone.error,
      );
    }
    return result;
  }

  /// Asks where the photo of a new recipe comes from and takes it.
  static Future<void> pickPhoto(
    BuildContext context,
    RecipeEditorController controller,
  ) => choosePhoto(
    context,
    canUseCamera: controller.canUseCamera(),
    pick: controller.pickPhoto,
  );

  /// Asks where the photo comes from and has [pick] take it, which answers
  /// `false` when that failed.
  static Future<void> choosePhoto(
    BuildContext context, {
    required bool canUseCamera,
    required Future<bool> Function({required bool camera}) pick,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final source = await _choosePhotoSource(
      context,
      canUseCamera: canUseCamera,
    );
    if (source == null || !context.mounted) return;
    final picked = await pick(camera: source == RecipePhotoSource.camera);
    if (picked) return;
    messenger.showAppSnackBar(
      l10n.preparedMealImagePickFailed,
      tone: AppSnackBarTone.error,
    );
  }

  /// Sets the line [index] of [section] to the changed [text]; an empty text
  /// removes the line like its button.
  static void editLine(
    BuildContext context,
    RecipeEditorController controller,
    RecipeEditorDraft draft,
    RecipeEditorSection section,
    int index,
    String text,
  ) => text.isEmpty
      ? removeLine(context, controller, draft, section, index)
      : controller.setLine(section, index, text);

  /// Removes the line [index] of [section] and offers to bring it back.
  static void removeLine(
    BuildContext context,
    RecipeEditorController controller,
    RecipeEditorDraft draft,
    RecipeEditorSection section,
    int index,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final line = draft.linesOf(section)[index];
    controller.removeLine(section, index);
    ScaffoldMessenger.of(context).showAppSnackBar(
      switch (section) {
        .ingredients => l10n.recipeEditorLineRemoved,
        .steps => l10n.recipeEditorStepRemoved,
      },
      key: removedKey,
      onUndo: () async {
        if (!context.mounted) return false;
        controller.restoreLine(section, index, line);
        return true;
      },
    );
  }

  /// Saves the new recipe and leaves for its page; says so when saving
  /// failed.
  static Future<void> save(
    BuildContext context,
    RecipeEditorController controller,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    // Leaving a field keeps its text before the draft is saved.
    FocusManager.instance.primaryFocus?.unfocus();
    FocusManager.instance.applyFocusChangesIfNeeded();
    final recipeId = await controller.save();
    if (!context.mounted) return;
    if (recipeId == null) {
      messenger.showAppSnackBar(
        l10n.recipeFromListSaveFailed,
        tone: AppSnackBarTone.error,
      );
    } else {
      context.pushReplacement(AppRoutes.homeRecipePath(recipeId));
    }
  }

  static Future<RecipePhotoSource?> _choosePhotoSource(
    BuildContext context, {
    required bool canUseCamera,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return showModalBottomSheet<RecipePhotoSource>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (canUseCamera)
              ListTile(
                leading: const Icon(Icons.photo_camera_rounded),
                title: Text(l10n.preparedMealImageCameraAction),
                onTap: () =>
                    Navigator.of(context).pop(RecipePhotoSource.camera),
              ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: Text(l10n.preparedMealAddImageAction),
              onTap: () => Navigator.of(context).pop(RecipePhotoSource.files),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
        ),
      ),
    );
  }
}
