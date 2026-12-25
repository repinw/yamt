import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/cookbook_new/application/recipe_versions.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_controller.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_version_controller.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/shown_recipe.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_difference_text.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_save_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// "Als Fassung merken" of "Wie letztes Mal": asks for the name and saves the
/// Fassung, which the page shows then.
abstract final class RecipeKeepFlow {
  const new _();

  /// Keeps what [shown] shows as "Wie letztes Mal".
  static Future<void> open(
    BuildContext context, {
    required ShownRecipe shown,
  }) async {
    final lastTime = shown.lastTime;
    final last = shown.lastCook;
    if (lastTime == null || last == null) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    final recipeId = shown.saved.id;
    final versions = container.read(recipeVersionsProvider(recipeId)).value;
    final choice = await showAppSheet<RecipeSaveChoice>(
      context,
      builder: (_) => RecipeSaveSheet(
        difference: recipeDifferenceText(lastTime.difference, l10n),
        names: [...?versions?.map((version) => version.name)],
        ownName: null,
        offerNew: true,
      ),
    );
    if (choice == null || !context.mounted) return;
    // Read ahead: the page may be gone after the save.
    final page = container.read(recipeControllerProvider(recipeId).notifier);
    final saved = await container
        .read(recipeVersionControllerProvider(recipeId).notifier)
        .keepLastTime(lastTime: lastTime, last: last, name: choice.name);
    if (!messenger.mounted) return;
    if (saved == null) {
      messenger.showAppSnackBar(
        l10n.recipeVersionSaveFailed,
        tone: AppSnackBarTone.error,
      );
      return;
    }
    if (context.mounted) page.showVersion(saved.id);
    messenger.showAppSnackBar(l10n.recipeVersionSaved(saved.name));
  }
}
