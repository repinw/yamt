import 'package:collection/collection.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_edit_draft.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_edit_controller.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_difference_text.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_save_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// "Weiter" of "Bearbeiten": name and photo are saved at once, changed lines,
/// steps, and portions ask for the Fassung they become.
abstract final class RecipeEditSaveFlow {
  const new _();

  /// Saves [draft] and closes the page; says so when saving failed.
  static Future<void> save(
    BuildContext context,
    RecipeEditDraft draft,
    RecipeEditController controller,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    void done(bool saved, [String? message]) {
      if (!saved) {
        messenger.showAppSnackBar(
          l10n.recipeVersionSaveFailed,
          tone: AppSnackBarTone.error,
        );
        return;
      }
      if (context.mounted) context.pop();
      if (message != null) messenger.showAppSnackBar(message);
    }

    // Only name and photo, or nothing on the Original.
    if (!draft.hasContentChanges &&
        (draft.hasRecipeChanges || draft.version == null)) {
      return done(await controller.saveNameAndPhoto());
    }
    final versions = await controller.versions();
    if (versions == null) return done(false);
    if (!context.mounted) return;
    final own = versions.firstWhereOrNull((v) => v.id == draft.version?.id);
    // Nothing changed and the Fassung is gone: nothing to save.
    if (!draft.hasContentChanges && own == null) return context.pop();
    final choice = await showAppSheet<RecipeSaveChoice>(
      context,
      builder: (context) => RecipeSaveSheet(
        difference: recipeDifferenceText(draft.difference, l10n),
        names: [for (final version in versions) version.name],
        ownName: own?.name,
        offerNew: draft.hasContentChanges,
      ),
    );
    if (choice == null) return;
    final saved = await controller.saveVersion(
      name: choice.name,
      onto: choice.asNew ? null : own,
    );
    done(
      saved,
      choice.asNew
          ? l10n.recipeVersionSaved(choice.name)
          : l10n.recipeVersionChangedSaved(choice.name),
    );
  }
}
