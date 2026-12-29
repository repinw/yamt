import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/data/local_image_asset_ref.dart';
import 'package:yamt/core/data/local_image_store_provider.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';

/// The picture of a food or meal that fills a frame, such as the ring of a
/// snack bar: its photo, else its drawn icon, else its initial.
class AppFoodPicture extends ConsumerWidget {
  /// Creates the picture of the food called [name].
  const new({
    required this.name,
    this.icon,
    this.imageUrl,
    this.imageAssetId,
    super.key,
  });

  /// Name of the food.
  final String name;

  /// The drawn icon the food stores, if any.
  final ItemIcon? icon;

  /// Address of its photo.
  final String? imageUrl;

  /// Id of its photo on this device, which goes before [imageUrl].
  final String? imageAssetId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imageRef = maybeLocalImageAssetRef(imageAssetId);
    return AppItemPicture(
      name: name,
      icon: ref.watch(
        itemIconsProvider.select((known) => known.shownIcon(name, icon)),
      ),
      imageUrl: imageUrl,
      imageBytes: imageRef == null
          ? null
          : ref.watch(localImageBytesProvider(imageRef)).asData?.value,
      fillsFrame: true,
    );
  }
}
