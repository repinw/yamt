import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'cookbook_controller.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The heart "Favorit" of a recipe, on its Kochbuch row and on its page.
abstract final class CookbookFavoriteFlow {
  /// Makes [recipe] a favorite, or ends it being one. A failure says so.
  static Future<void> toggle(
    BuildContext context,
    WidgetRef ref,
    PreparedMeal recipe,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final saved = await ref
        .read(cookbookControllerProvider.notifier)
        .setPinned(recipe, pinned: !recipe.isPinned);
    if (!saved && messenger.mounted) {
      messenger.showAppSnackBar(
        l10n.cookbookPinFailed,
        tone: AppSnackBarTone.error,
      );
    }
  }
}
