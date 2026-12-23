import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_item_icon.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

/// The picture of an entry or a product on offer: the product image, else the
/// drawn icon of its food, else its initial. It fills the space it is given.
class ShoppingPicture extends ConsumerWidget {
  /// Creates the picture of [item].
  const new({required this.item, this.imageUrl, super.key});

  /// The entry, on the list or offered for it.
  final ShoppingListItem item;

  /// Address of the product image, or null if the entry has none.
  final String? imageUrl;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppItemPicture(
    name: item.name,
    icon: ref.watch(
      itemIconsProvider.select((known) => shoppingItemIcon(item, known)),
    ),
    imageUrl: imageUrl,
  );
}
