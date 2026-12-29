import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/hero_tags.dart';
import 'package:yamt/core/data/local_image_asset_ref.dart';
import 'package:yamt/core/data/local_image_store_provider.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/utils/product_image_url.dart';
import 'package:yamt/core/widgets/app_image_placeholder.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/core/widgets/product_image_collage.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'inventory_list_entry.dart';

/// Picture of a Vorrat entry: its photo, the photos of a meal's ingredients,
/// its drawn icon, or the first letter of its name. It fills the frame it
/// gets.
class InventoryEntryPicture extends ConsumerWidget {
  /// Creates the picture.
  const new({required this.entry, this.icon, super.key});

  /// The food or meal.
  final InventoryListEntry entry;

  /// Name of the drawn icon that a list knows for the entry; without one a
  /// food shows the icon it stores. The own choice for the name goes before
  /// both.
  final String? icon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final choice = ref.watch(
      itemIconsProvider.select((known) => known.choiceFor(entry.name)),
    );
    return switch (entry) {
      InventoryFoodEntry(:final item) => Hero(
        tag: HeroTags.stockItemImage(item.id),
        child: _orCutlery(
          name: item.name,
          imageUrl: item.imageUrl,
          icon: choice ?? icon ?? item.icon?.name,
        ),
      ),
      InventoryMealEntry(:final meal) => Hero(
        tag: HeroTags.preparedMealImage(meal.id),
        child: _meal(ref, meal, choice ?? icon),
      ),
    };
  }

  Widget _meal(WidgetRef ref, PreparedMeal meal, String? icon) {
    final imageRef = maybeLocalImageAssetRef(meal.imageAssetId);
    final bytes = imageRef == null
        ? null
        : ref.watch(localImageBytesProvider(imageRef)).asData?.value;
    final hasPhoto =
        bytes != null || normalizeProductImageUrl(meal.imageUrl) != null;
    final collage = productCollageImageUrls([
      for (final component in meal.components) component.imageUrl,
    ]);
    return !hasPhoto && collage.isNotEmpty
        ? SizedBox.expand(child: ProductImageCollage(imageUrls: collage))
        : _orCutlery(
            name: meal.name,
            imageUrl: meal.imageUrl,
            imageBytes: bytes,
            icon: icon,
          );
  }

  // The picture of an item; the cutlery where it has neither a picture nor a
  // name whose letter could stand for it.
  static Widget _orCutlery({
    required String name,
    required String? imageUrl,
    required String? icon,
    Uint8List? imageBytes,
  }) =>
      icon == null &&
          imageBytes == null &&
          normalizeProductImageUrl(imageUrl) == null &&
          inventoryPictureLetter(name) == null
      ? const AppImageSurface(
          fillsFrame: true,
          child: Icon(Icons.restaurant_rounded),
        )
      : AppItemPicture(
          name: name,
          imageUrl: imageUrl,
          imageBytes: imageBytes,
          icon: icon,
          fillsFrame: true,
        );
}
