import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/widgets/app_item_icon_button.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_item_icon.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

/// The picture of an entry on its tile and in its details sheet: the product
/// image, else the drawn icon of its food, else its initial.
class ShoppingEntryPicture extends ConsumerWidget {
  /// Creates the picture of [item].
  const new({
    required this.item,
    required this.size,
    this.imageUrl,
    this.canChangeIcon = false,
    super.key,
  });

  /// Whether a tap on a picture without a photo opens "Icon ändern".
  final bool canChangeIcon;

  /// The entry, on the list or offered for it.
  final ShoppingListItem item;

  /// Edge length at text scale one.
  final double size;

  /// Address of the product image, or null if the entry has none.
  final String? imageUrl;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A tight box: the rows of tiles measure intrinsic heights, which the
    // photo of an AppItemPicture cannot answer.
    final icon = ref.watch(
      itemIconsProvider.select((known) => shoppingItemIcon(item, known)),
    );
    final picture = SizedBox.square(
      dimension: MediaQuery.textScalerOf(context).scale(size),
      child: AppItemPicture(name: item.name, icon: icon, imageUrl: imageUrl),
    );
    if (!canChangeIcon) return picture;
    return AppItemIconButton(
      name: item.name,
      icon: icon,
      imageUrl: imageUrl,
      isPrivate: item.isPrivate,
      child: picture,
    );
  }
}
