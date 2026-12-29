import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_meal_view_constants.dart';
import 'package:yamt/core/data/local_image_asset_ref.dart';
import 'package:yamt/core/data/local_image_store_provider.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';

/// Entry image, else the food's drawn icon, else its initial.
class MealThumb extends ConsumerWidget {
  /// Creates a meal picture for [entry]; it fills the frame it gets. A
  /// [compact] thumbnail is the small one of the image row.
  new({required DiaryMealEntry entry, this.compact = false, super.key})
    : name = entry.name,
      imageUrl = entry.imageUrl,
      imageAssetId = entry.imageAssetId,
      icon = entry.icon;

  /// Creates a thumbnail for one food of a combined entry.
  new food({required CalorieEntryBundleComponent food, super.key})
    : compact = false,
      name = food.name,
      imageUrl = food.imageUrl,
      imageAssetId = null,
      icon = food.icon;

  /// Whether the thumbnail is the small one of the image row.
  final bool compact;

  /// Name of the food; its initial shows without an image and an icon.
  final String name;

  /// The drawn icon of the entry or food.
  final ItemIcon? icon;

  /// Image address.
  final String? imageUrl;

  /// Local image asset id.
  final String? imageAssetId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imageRef = maybeLocalImageAssetRef(imageAssetId);
    final storedImageBytes = imageRef == null
        ? null
        : ref.watch(localImageBytesProvider(imageRef)).asData?.value;
    final imageUrl = this.imageUrl;
    final fallback = AppItemPicture(
      name: name,
      icon: icon?.name,
      fillsFrame: !compact,
    );
    final picture = SizedBox.expand(
      child: storedImageBytes != null
          ? Image.memory(storedImageBytes, fit: BoxFit.cover)
          : imageUrl == null
          ? fallback
          : AppCachedNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => fallback,
            ),
    );
    return compact
        ? ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: SizedBox.square(
              dimension: AppMealView.thumbSize,
              child: picture,
            ),
          )
        : picture;
  }
}
