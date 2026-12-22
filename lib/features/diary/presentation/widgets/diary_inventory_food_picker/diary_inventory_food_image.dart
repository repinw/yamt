import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/utils/product_image_url.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';

/// An inventory or prepared-meal image, else its drawn icon, else its initial.
class DiaryInventoryFoodImage extends StatelessWidget {
  /// Creates an inventory food image.
  const new({
    required this.name,
    this.icon,
    this.imageUrl,
    this.imageBytes,
    super.key,
  });

  static const double _size = 44;

  /// Name whose initial shows without an image and an icon.
  final String name;

  /// Name of the drawn icon of the food.
  final String? icon;

  /// Optional remote image URL.
  final String? imageUrl;

  /// Optional locally stored image bytes.
  final Uint8List? imageBytes;

  @override
  Widget build(BuildContext context) {
    final fallback = AppItemPicture(name: name, icon: icon);
    final normalizedImageUrl = normalizeProductImageUrl(imageUrl);
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: SizedBox.square(
        dimension: _size,
        child: imageBytes != null
            ? Image.memory(
                imageBytes!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
              )
            : normalizedImageUrl == null
            ? fallback
            : AppCachedNetworkImage(
                imageUrl: normalizedImageUrl,
                fit: BoxFit.cover,
                cacheWidth: (_size * pixelRatio).round(),
                cacheHeight: (_size * pixelRatio).round(),
                filterQuality: FilterQuality.low,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );
  }
}
