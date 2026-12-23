import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_stock_images.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/shopping_list_entry_flow.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_note_field.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_planned_meal_text.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_schedule_text.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_sheet_header.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Opens the details of the entry with [itemId]: quantity, note, schedule,
/// favorite, and the way off the list. Everything applies at once; the cross
/// at the top, "Fertig" and a tap beside the sheet close it. Completes when
/// the sheet is closed. An entry tied to a Vorrat item shows its image from
/// [stockImages] (by item id) in place of its drawn icon, as its tile does,
/// also when the images change while the sheet is open.
Future<void> showShoppingListEntrySheet(
  BuildContext context,
  String itemId, {
  required ValueListenable<Map<String, String>> stockImages,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _EntrySheet(itemId: itemId, stockImages: stockImages),
);

class _EntrySheet extends ConsumerWidget {
  const new({required this.itemId, required this.stockImages});

  final String itemId;

  final ValueListenable<Map<String, String>> stockImages;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = ref.watch(
      shoppingListControllerProvider.select(
        (state) => state.asData?.value.where(_isShown).firstOrNull,
      ),
    );
    ref.listen(
      shoppingListControllerProvider.select(
        (state) => state.asData?.value.any(_isShown) ?? true,
      ),
      (_, onList) {
        // Gone from another device: nothing is left to show.
        if (!onList && (ModalRoute.of(context)?.isCurrent ?? false)) {
          Navigator.of(context).pop();
        }
      },
    );
    if (item == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final schedule = shoppingScheduleSummary(context, item);
    final plan = item.plannedFor;
    final now = ref.watch(clockProvider)();
    // "Fertig" stands below the scrolled part and on the keyboard, so the
    // keyboard never cuts it.
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xxl,
                AppSpacing.md,
                AppSpacing.xxl,
                AppSpacing.xs,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ValueListenableBuilder(
                    valueListenable: stockImages,
                    builder: (_, images, _) => ShoppingSheetHeader(
                      item: item,
                      // The note stands in its field.
                      note: plan == null
                          ? ''
                          : shoppingPlannedForText(context, plan, now: now),
                      imageUrl: shoppingItemImage(item, images),
                      canChangeIcon: true,
                      quantity: item.quantity,
                      onDecrease: item.quantity > 1
                          ? () => ShoppingListEntryFlow.run(
                              context,
                              ref,
                              (controller) =>
                                  controller.decrementQuantity(item.id),
                            )
                          : null,
                      onIncrease: () => ShoppingListEntryFlow.run(
                        context,
                        ref,
                        (controller) => controller.incrementQuantity(item.id),
                      ),
                    ),
                  ),
                  ShoppingNoteField(
                    key: ValueKey('shopping_note_${item.id}'),
                    note: item.note ?? '',
                    onSave: (note) => ShoppingListEntryFlow.run(
                      context,
                      ref,
                      (controller) => controller.setNote(item.id, note),
                    ),
                  ),
                  ListTile(
                    key: ShoppingListPageKeys.sheetSchedule,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.event_repeat_rounded),
                    title: Text(l10n.shoppingListSchedule),
                    subtitle: schedule == null ? null : Text(schedule),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => ShoppingListEntryFlow.editSchedule(
                      context,
                      ref,
                      item,
                      imageUrl: shoppingItemImage(item, stockImages.value),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton.tonalIcon(
                    key: ShoppingListPageKeys.sheetFavorite,
                    onPressed: () => ShoppingListEntryFlow.toggleFavorite(
                      context,
                      ref,
                      item,
                    ),
                    icon: Icon(
                      item.isFavorite
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                    ),
                    label: Text(
                      item.isFavorite
                          ? l10n.shoppingListRemoveFavorite
                          : l10n.shoppingListAddFavorite,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  TextButton(
                    key: ShoppingListPageKeys.sheetRemoveButton,
                    onPressed: () => unawaited(
                      ShoppingListEntryFlow.confirmRemove(context, ref, item),
                    ),
                    child: Text(l10n.shoppingListRemoveFromListAction),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xxl,
              0,
              AppSpacing.xxl,
              AppSpacing.xxl,
            ),
            child: FilledButton(
              key: ShoppingListPageKeys.sheetDone,
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.shoppingSheetDone),
            ),
          ),
        ],
      ),
    );
  }

  bool _isShown(ShoppingListItem item) => item.id == itemId && !item.isArchived;
}
