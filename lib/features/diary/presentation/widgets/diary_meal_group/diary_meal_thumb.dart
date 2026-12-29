import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_meal_view_constants.dart';
import 'package:yamt/core/constants/hero_tags.dart';
import 'package:yamt/core/data/local_image_asset_ref.dart';
import 'package:yamt/core/data/local_image_store_provider.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';

/// Entry image, else the food's drawn icon, else its initial.
class MealThumb extends ConsumerWidget {
  /// Creates a meal picture for [entry]; it fills the frame it gets.
  ///
  /// With [heroEnabled] the image flies into the entry details page on
  /// open. Only rows that open one entry enable it: a merged row stands for
  /// several entries and must not share a tag with its children. A
  /// [compact] thumbnail is the small one of the image row.
  new({
    required DiaryMealEntry entry,
    bool heroEnabled = false,
    this.compact = false,
    super.key,
  }) : name = entry.name,
       imageUrl = entry.imageUrl,
       imageAssetId = entry.imageAssetId,
       icon = entry.icon,
       heroEntryId = heroEnabled ? entry.id : null;

  /// Creates a thumbnail for one food of a combined entry.
  new food({required CalorieEntryBundleComponent food, super.key})
    : compact = false,
      name = food.name,
      imageUrl = food.imageUrl,
      imageAssetId = null,
      icon = food.icon,
      heroEntryId = null;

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

  /// Entry whose image flies into its details page, or null.
  final String? heroEntryId;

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
    final thumb = compact
        ? ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: SizedBox.square(
              dimension: AppMealView.thumbSize,
              child: picture,
            ),
          )
        : picture;
    final hasImage = storedImageBytes != null || imageUrl != null;

    final heroEntryId = this.heroEntryId;
    if (heroEntryId == null || !hasImage) {
      return thumb;
    }
    return Hero(tag: HeroTags.loggedEntryImage(heroEntryId), child: thumb);
  }
}
