import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_product_search_constants.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_icon.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The picture at the left of a food row. The one place that chooses how a
/// food looks there.
class ProductSearchRowPicture extends ConsumerWidget {
  /// Creates the picture of the food called [name].
  const new({
    required this.name,
    this.iconName,
    this.imageUrl,
    this.item,
    this.icon,
    this.plainIcon,
    this.fillsFrame = false,
    super.key,
  });

  /// The name of the food; without a photo and an icon its first letter shows.
  final String name;

  /// The name that the household's icon goes by, where that is not [name].
  final String? iconName;

  /// The product image, if the food has one.
  final String? imageUrl;

  /// The item of the food, which decides its drawn icon.
  final InventoryItem? item;

  /// The drawn icon that a food without an [item] brings.
  final ItemIcon? icon;

  /// The drawn icon of the plain food of this name, for a food without an
  /// [item]: it shows only where the household knows no icon (K17).
  final ItemIcon? plainIcon;

  /// Passed on to [AppItemPicture.fillsFrame].
  final bool fillsFrame;

  // The box is fixed, so whatever draws the food fills it and never asks for
  // an intrinsic size.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Only reads what is known: a search never asks the server for icons.
    final shown = ref.watch(
      itemIconsProvider.select(
        (known) => switch (item) {
          final item? => inventoryItemIcon(item, known),
          null => known.shownIcon(iconName ?? name, icon) ?? plainIcon?.name,
        },
      ),
    );
    return SizedBox.square(
      dimension: AppProductSearch.pictureSize,
      child: AppItemPicture(
        name: name,
        icon: shown,
        imageUrl: imageUrl,
        fillsFrame: fillsFrame,
      ),
    );
  }
}

/// The picture of the food of [row]: an own pack or recent food shows that of
/// its item, a plain food its drawn icon, a brand hit its photo, else the icon
/// that the household knows for its product name, else that of the plain food
/// of this name.
class ProductSearchFoodPicture extends StatelessWidget {
  /// Creates the picture of the food of [row].
  const new({required this.row, this.fillsFrame = false, super.key});

  /// The food.
  final ProductSearchRow row;

  /// Passed on to [AppItemPicture.fillsFrame].
  final bool fillsFrame;

  @override
  Widget build(BuildContext context) => ProductSearchRowPicture(
    // The letter is that of the title the row shows.
    name: row.name ?? AppLocalizations.of(context)!.productSearchNoBrand,
    // A brand row may be titled with the brand; the icon goes by the product.
    iconName: switch (row.source) {
      ProductSearchHitSource(:final hit) => hit.name,
      _ => null,
    },
    imageUrl: row.imageUrl,
    fillsFrame: fillsFrame,
    item: switch (row.source) {
      ProductSearchOwnPackSource(:final packs) => packs.first,
      ProductSearchRecentSource(:final item) => item,
      ProductSearchHitSource() || ProductSearchGenericSource() => null,
    },
    icon: switch (row.source) {
      ProductSearchGenericSource(:final food) => ItemIcon.given(food.icon),
      _ => null,
    },
    plainIcon: switch (row.source) {
      ProductSearchHitSource(:final plainIcon) => plainIcon,
      _ => null,
    },
  );
}
