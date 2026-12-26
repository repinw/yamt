import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_controller.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_version_controller.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/shown_recipe.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_version_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The menu "Fassung" of a recipe page: shows the chosen Fassung, or deletes
/// one and offers an undo.
///
/// The undo may run after the page closed, so the flow reads the controllers
/// from the page's container, never through the page's `context`.
abstract final class RecipeVersionFlow {
  const new _();

  /// Opens the menu of the recipe [recipeId] and does what the cook chose.
  static Future<void> open(
    BuildContext context, {
    required String recipeId,
  }) async {
    final choice = await showAppSheet<RecipeVersionChoice>(
      context,
      builder: (_) => RecipeVersionSheet(recipeId: recipeId),
    );
    if (choice == null || !context.mounted) return;
    if (choice.delete case final version?) {
      return await _delete(context, recipeId: recipeId, version: version);
    }
    final container = ProviderScope.containerOf(context, listen: false);
    final shown = container.read(shownRecipeProvider(recipeId)).value;
    // Choosing the shown one again keeps the chosen portions.
    if (choice.versionId != shown?.versionId) {
      container
          .read(recipeControllerProvider(recipeId).notifier)
          .showVersion(choice.versionId);
    }
  }

  static Future<void> _delete(
    BuildContext context, {
    required String recipeId,
    required RecipeVersion version,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    final wasShown =
        container.read(shownRecipeProvider(recipeId)).value?.versionId ==
        version.id;
    void show(String? versionId) => container
        .read(recipeControllerProvider(recipeId).notifier)
        .showVersion(versionId);
    RecipeVersionController versions() =>
        container.read(recipeVersionControllerProvider(recipeId).notifier);

    // Before the delete, so the page does not take it for another member's.
    if (wasShown) show(null);
    final deleted = await versions().delete(version);
    if (!deleted && wasShown) show(version.id);
    if (!messenger.mounted) return;
    if (!deleted) {
      messenger.showAppSnackBar(
        l10n.cookbookRemoveFailed(version.name),
        tone: AppSnackBarTone.error,
      );
      return;
    }
    messenger.showAppSnackBar(
      l10n.recipeVersionDeleted(version.name),
      onUndo: () async {
        final restored = await versions().restore(version);
        if (restored && wasShown) show(version.id);
        return restored;
      },
    );
  }
}
