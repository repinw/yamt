import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/provider/item_icon_sweep.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/utils/product_image_url.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_controller.dart';

part 'shopping_item_icons_controller.g.dart';

/// Gives the entries on the list that have no image their drawn icon (#967)
/// while the list page watches it, and stores it on the entry. Storing it is
/// no change of the user: it writes only that entry's icon and shows no
/// message. The name of a private entry never goes to the server, nor that of
/// an entry from a Vorrat item, which takes its item's icon.
@riverpod
class ShoppingItemIconsController extends _$ShoppingItemIconsController {
  @override
  void build() {
    sweepItemIcons(
      ref,
      items: shoppingListControllerProvider,
      candidates: () => [
        for (final item in _entries())
          (
            id: item.id,
            name: item.name,
            icon: item.icon,
            mayAsk: !item.isPrivate && item.stock == null,
          ),
      ],
      taken: () {
        final icons = ref.read(itemIconsProvider.notifier);
        return {
          for (final item in _entries())
            if (item.stock case final stock?)
              item.id: ?icons.ofItem(stock.itemId),
        };
      },
      // Not through the writer: that saves the whole list, and in its queue.
      store: (icons) => ref
          .read(shoppingListRepositoryProvider)
          .updateIcons(
            icons,
            privateIds: {
              for (final item in _entries())
                if (item.isPrivate) item.id,
            },
          ),
    );
  }

  /// The entries on the list that show no image.
  Iterable<ShoppingListItem> _entries() =>
      (ref.read(shoppingListControllerProvider).value ??
              const <ShoppingListItem>[])
          .where(
            (item) =>
                !item.isArchived &&
                normalizeProductImageUrl(item.stock?.imageUrl) == null,
          );
}
