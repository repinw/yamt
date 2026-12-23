import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_confirm_question.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_favorites.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_planned_meal.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_scope_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_page_view.dart';
import 'package:yamt/features/shoppinglist/presentation/shopping_list_entry_flow.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Opens a sheet or a dialog with [open] without the page moving under it.
typedef ShoppingOverPage = Future<void> Function(Future<void> Function() open);

/// The changes to the list that a tap in the tray starts.
abstract final class ShoppingTrayFlow {
  /// Puts a product on the list the view adds to and shows all recipes again,
  /// so the new entry is in sight.
  static void add(
    BuildContext context,
    WidgetRef ref, {
    required String name,
    String? brand,
    String? note,
    ShoppingPlannedMeal? plannedFor,
    String? recipe,
    ShoppingStockLink? stock,
    int quantity = 1,
  }) {
    final isPrivate = ref.read(shoppingListScopeControllerProvider).addsPrivate;
    showAll(ref);
    unawaited(
      ShoppingListEntryFlow.run(context, ref, (controller) async {
        final revert = await controller.addItemWithRevert(
          name: name,
          brand: brand,
          note: note,
          plannedFor: plannedFor,
          recipe: recipe,
          stock: stock,
          quantity: quantity,
          isPrivate: isPrivate,
        );
        return revert != null;
      }),
    );
  }

  /// Brings the stored entry [item] back onto its own list, fresh.
  static void putBack(
    BuildContext context,
    WidgetRef ref,
    ShoppingListItem item,
  ) {
    showAll(ref);
    unawaited(
      ShoppingListEntryFlow.run(
        context,
        ref,
        (controller) => controller.addSavedItem(item),
      ),
    );
  }

  /// Takes [listed], the entry of a favorite, off the list; asks first when
  /// that loses something the user put in.
  static Future<void> removeFavorite(
    BuildContext context,
    WidgetRef ref,
    ShoppingListItem listed,
    ShoppingOverPage overPage,
  ) async {
    if (shoppingRemovalLosesSomething(listed)) {
      final l10n = AppLocalizations.of(context)!;
      var confirmed = false;
      await overPage(() async {
        confirmed = await askConfirmation(
          context,
          title: l10n.shoppingListRemoveQuestion(listed.name),
          deed: l10n.shoppingListRemoveFromListAction,
          consequence: l10n.shoppingListRemoveConsequence,
        );
      });
      if (!confirmed || !context.mounted) return;
    }
    await ShoppingListEntryFlow.run(
      context,
      ref,
      (controller) => controller.removeItem(listed.id),
    );
  }

  /// Picks "Alles" on the recipe chips, as every add from the tray does.
  static void showAll(WidgetRef ref) =>
      ref.read(shoppingRecipePickControllerProvider.notifier).pick(null);
}
