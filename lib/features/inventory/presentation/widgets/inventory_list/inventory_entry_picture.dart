import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/hero_tags.dart';
import 'package:yamt/core/data/local_image_asset_ref.dart';
import 'package:yamt/core/data/local_image_store_provider.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'inventory_list_entry.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_image_tile.dart';

/// Tilted, framed picture of a Vorrat entry: its photo, the photos of a
/// meal's ingredients, its drawn icon, or the first letter of its name.
class InventoryEntryPicture extends ConsumerWidget {
  /// Creates the picture.
  const new({
    required this.entry,
    required this.size,
    required this.tiltLeft,
    this.icon,
    super.key,
  });

  /// The food or meal.
  final InventoryListEntry entry;

  /// Edge length.
  final double size;

  /// Whether the frame tilts to the left.
  final bool tiltLeft;

  /// Name of the drawn icon that a list knows for the entry; without one a
  /// food shows the icon it stores. The own choice for the name goes before
  /// both.
  final String? icon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final letter = inventoryPictureLetter(entry.name);
    final choice = ref.watch(
      itemIconsProvider.select((known) => known.choiceFor(entry.name)),
    );
    final angle = tiltLeft ? -AppGraphit.pictureTilt : AppGraphit.pictureTilt;
    final tile = switch (entry) {
      InventoryFoodEntry(:final item) => EatImageTile(
        imageUrl: item.imageUrl,
        size: size,
        angle: angle,
        fallbackLetter: letter,
        icon: choice ?? icon ?? item.icon?.name,
      ),
      InventoryMealEntry(:final meal) => EatImageTile(
        imageUrl: meal.imageUrl,
        imageBytes: switch (maybeLocalImageAssetRef(meal.imageAssetId)) {
          final imageRef? =>
            ref.watch(localImageBytesProvider(imageRef)).asData?.value,
          null => null,
        },
        collageImageUrls: [
          for (final component in meal.components) component.imageUrl,
        ],
        size: size,
        angle: angle,
        fallbackLetter: letter,
        icon: choice ?? icon,
      ),
    };
    return Hero(
      tag: switch (entry) {
        InventoryFoodEntry(:final item) => HeroTags.stockItemImage(item.id),
        InventoryMealEntry(:final meal) => HeroTags.preparedMealImage(meal.id),
      },
      child: tile,
    );
  }
}
