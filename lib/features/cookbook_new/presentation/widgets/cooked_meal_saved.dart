import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cooked_meal_scaffold.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/widgets/recipe_photo_card.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// What "Gekocht" with "Ins Kochbuch" shows for a new recipe without an own
/// photo: that [meal] is saved, and the photo question. It closes once the
/// question is answered, and every way out says that the meal is saved.
class CookedMealSaved extends StatelessWidget {
  /// Creates the view for the cooked [meal] and its new recipe [recipeId].
  const new({required this.meal, required this.recipeId, super.key});

  /// The cooked meal.
  final PreparedMeal meal;

  /// The recipe saved from the meal.
  final String recipeId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final saved = l10n.cookedSavedWithCookbook(meal.name);
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) messenger.showAppSnackBar(saved);
      },
      child: CookedMealScaffold(
        kicker: l10n.cookedKicker,
        onClose: context.pop,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          children: [
            Text(
              saved,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(color: FoodLabelColors.of(context).ink),
            ),
            RecipePhotoCard(
              recipeId: recipeId,
              padding: const EdgeInsets.only(top: AppSpacing.xxl),
              onDone: () {
                // A page already on its way out, as after the back gesture,
                // is not popped again: that would close the page under it.
                if (ModalRoute.of(context)?.isCurrent ?? false) context.pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
