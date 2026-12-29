import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';
import 'package:yamt/core/widgets/app_food_picture.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'cooked_meal_controller.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_photo_origin.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Saves the "Gekocht" step and closes its page.
abstract final class CookedMealSaveFlow {
  const new _();

  /// Key of the message that the meal is in the Vorrat but not in the
  /// cookbook.
  static const cookbookFailedKey = ValueKey<String>('cooked-cookbook-failed');

  /// Marks [meal] as cooked, renamed to [name] unless it is `null`, with
  /// [portions], counted in pieces when [servedInPieces], and with the
  /// pot's [tareWeight] and the food's [netWeight] when known. With
  /// [toCookbook] the cooked meal also becomes a cookbook template. A failed
  /// cooking stays on the page and says so; a failed template only says so,
  /// because the meal is in the Vorrat.
  ///
  /// A new recipe without an own photo leaves the page open and returns the
  /// cooked meal and the recipe's id, so that the page asks for the photo.
  static Future<({PreparedMeal meal, String recipeId})?> save({
    required BuildContext context,
    required WidgetRef ref,
    required PreparedMeal meal,
    required int portions,
    required bool servedInPieces,
    required bool toCookbook,
    required int? tareWeight,
    required int? netWeight,
    required String? name,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(cookedMealControllerProvider(meal.id).notifier);
    final cooked = await controller.save(
      totalPortions: portions,
      servedInPieces: servedInPieces,
      potTareWeight: tareWeight,
      netWeight: netWeight,
      name: name,
    );
    if (!context.mounted) {
      return null;
    }
    if (cooked == null) {
      messenger.showAppSnackBar(
        l10n.cookingSaveFailed,
        tone: AppSnackBarTone.error,
      );
      return null;
    }
    final recipeId = const Uuid().v4();
    final inCookbook =
        toCookbook &&
        await controller.addToCookbook(cooked, recipeId: recipeId);
    // The new recipe is the meal as it is: a Vorlage without lines, or with
    // the meal's photo, has nothing to ask.
    if (context.mounted &&
        inCookbook &&
        cooked.recipeIngredients.isNotEmpty &&
        !cooked.hasOwnPhoto) {
      return (meal: cooked, recipeId: recipeId);
    }
    // The cooked meal may close the page meanwhile; the result still shows.
    if (context.mounted) {
      context.pop();
    }
    if (toCookbook && !inCookbook) {
      messenger.showAppSnackBar(
        l10n.cookedCookbookFailed,
        tone: AppSnackBarTone.error,
        key: cookbookFailedKey,
      );
    } else {
      messenger.showAppSnackBar(
        inCookbook
            ? l10n.cookedSavedWithCookbook(cooked.name)
            : l10n.cookedSaved(cooked.name),
        picture: AppFoodPicture(
          name: cooked.name,
          imageUrl: cooked.imageUrl,
          imageAssetId: cooked.imageAssetId,
        ),
      );
    }
    return null;
  }
}
