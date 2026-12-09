import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf_placement.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_stock_images.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_shelf_choices_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/shopping_list_entry_flow.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shelf/shopping_shelf_labels.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shelf/shopping_shelf_picker.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_schedule_dialog/shopping_list_schedule_dialog.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_planned_meal_text.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_sheet_header.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Opens the details of the entry with [itemId]: quantity, schedule, shelf,
/// favorite, and the way off the list. Plus and minus count at once; the
/// cross at the top, and a tap beside the sheet, close it. Completes when the
/// sheet is closed, with whether the entry was saved as a favorite in it. An
/// entry tied to a Vorrat item shows its image from [stockImages] (by item
/// id) in place of its shelf icon, as its tile does, also when the images
/// change while the sheet is open.
Future<bool> showShoppingListEntrySheet(
  BuildContext context,
  String itemId, {
  required ValueListenable<Map<String, String>> stockImages,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  bool isFavorite() =>
      container
          .read(shoppingListControllerProvider)
          .asData
          ?.value
          .where((item) => item.id == itemId)
          .firstOrNull
          ?.isFavorite ??
      false;
  final wasFavorite = isFavorite();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _EntrySheet(itemId: itemId, stockImages: stockImages),
  );
  return !wasFavorite && isFavorite();
}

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
    final placement = placeShoppingItem(
      item.name,
      ref.watch(shoppingShelfChoicesControllerProvider).value ?? const {},
      brand: item.brand,
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xxl,
        AppSpacing.md,
        AppSpacing.xxl,
        AppSpacing.xxl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ValueListenableBuilder(
            valueListenable: stockImages,
            builder: (_, images, _) => ShoppingSheetHeader(
              name: item.name,
              brand: item.brand,
              note: shoppingEntryNoteText(
                context,
                item,
                now: ref.watch(clockProvider)(),
              ),
              placement: placement,
              imageUrl: shoppingItemImage(item, images),
              quantity: item.quantity,
              onDecrease: item.quantity > 1
                  ? () => ShoppingListEntryFlow.run(
                      context,
                      ref,
                      (controller) => controller.decrementQuantity(item.id),
                    )
                  : null,
              onIncrease: () => ShoppingListEntryFlow.run(
                context,
                ref,
                (controller) => controller.incrementQuantity(item.id),
              ),
            ),
          ),
          ListTile(
            key: ShoppingListPageKeys.sheetShelf,
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              shoppingItemIconData(shoppingShelfIcon(placement.shelf)),
            ),
            title: Text(l10n.shoppingShelfRow),
            subtitle: Text(
              placement.isAssigned
                  ? shoppingShelfLabel(l10n, placement.shelf)
                  : l10n.shoppingShelfUnassigned,
            ),
            // The household keeps the shelf choices, so a private entry
            // does not offer one.
            trailing: item.isPrivate
                ? null
                : const Icon(Icons.chevron_right_rounded),
            onTap: item.isPrivate
                ? null
                : () => showShoppingShelfPicker(
                    context,
                    name: item.name,
                    current: placement.shelf,
                  ),
          ),
          ListTile(
            key: ShoppingListPageKeys.sheetSchedule,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event_repeat_rounded),
            title: Text(l10n.shoppingListSchedule),
            subtitle: schedule == null ? null : Text(schedule),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => ShoppingListEntryFlow.editSchedule(context, ref, item),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.tonalIcon(
            key: ShoppingListPageKeys.sheetFavorite,
            onPressed: () =>
                ShoppingListEntryFlow.toggleFavorite(context, ref, item),
            icon: Icon(
              item.isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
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
            onPressed: () {
              unawaited(
                ShoppingListEntryFlow.run(
                  context,
                  ref,
                  (controller) => controller.removeItem(item.id),
                ),
              );
              Navigator.of(context).pop();
            },
            child: Text(l10n.shoppingListRemoveFromListAction),
          ),
        ],
      ),
    );
  }

  bool _isShown(ShoppingListItem item) => item.id == itemId && !item.isArchived;
}
