import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/widgets/app_confirm_question.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_schedule_sheet/shopping_schedule_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Changes to one shopping entry that start in a widget: each runs the
/// controller action and shows a message when the list could not be saved.
abstract final class ShoppingListEntryFlow {
  /// Saves or drops [item] as a favorite.
  static Future<void> toggleFavorite(
    BuildContext context,
    WidgetRef ref,
    ShoppingListItem item,
  ) => run(context, ref, (controller) => controller.toggleFavorite(item.id));

  /// Opens "Regelmäßig kaufen" for [item], which shows a failed save itself.
  /// A text field gives up its focus first, so no keyboard comes back when the
  /// window closes.
  static Future<void> editSchedule(
    BuildContext context,
    WidgetRef ref,
    ShoppingListItem item, {
    String? imageUrl,
  }) {
    FocusManager.instance.primaryFocus?.unfocus();
    final controller = ref.read(shoppingListControllerProvider.notifier);
    return showShoppingScheduleSheet(
      context,
      item: item,
      today: ref.read(clockProvider)(),
      imageUrl: imageUrl,
      onSave: (input) => controller.setSchedule(
        item.id,
        days: input.days,
        quantity: input.quantity,
        firstDue: input.firstDue,
      ),
    );
  }

  /// Asks whether to take [item] off the list; the row removes it and closes
  /// the details sheet of [context]. Any other way out of the question leaves
  /// the entry and the sheet as they were.
  static Future<void> confirmRemove(
    BuildContext context,
    WidgetRef ref,
    ShoppingListItem item,
  ) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await askConfirmation(
      context,
      title: l10n.shoppingListRemoveQuestion(item.name),
      deed: l10n.shoppingListRemoveFromListAction,
      consequence: l10n.shoppingListRemoveConsequence,
    );
    if (!confirmed || !context.mounted) {
      return;
    }
    unawaited(
      run(context, ref, (controller) => controller.removeItem(item.id)),
    );
    Navigator.of(context).pop();
  }

  /// Runs [action] on the list controller and returns whether it saved. The
  /// message for a failed save still shows when the widget behind [context]
  /// is gone by then.
  static Future<bool> run(
    BuildContext context,
    WidgetRef ref,
    Future<bool> Function(ShoppingListController controller) action,
  ) => _report(
    context,
    action(ref.read(shoppingListControllerProvider.notifier)),
  );

  static Future<bool> _report(BuildContext context, Future<bool> saving) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = AppLocalizations.of(context)!.shoppingListSaveFailed;
    final saved = await saving;
    if (!saved) {
      messenger.showAppSnackBar(message, tone: AppSnackBarTone.error);
    }
    return saved;
  }
}
