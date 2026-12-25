import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/utils/product_image_url.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';

const _heroImageThumbSize = 64.0;

/// Shared hero image for inventory eat flows.
class EatSheetHeroImage extends StatelessWidget {
  /// Creates shared hero image.
  const new({
    required this.fallback,
    super.key,
    this.imageUrl,
    this.imageBytes,
    this.decodeSize = _heroImageThumbSize,
  });

  /// Optional image URL.
  final String? imageUrl;

  /// Optional local image bytes.
  final Uint8List? imageBytes;

  /// Fallback widget.
  final Widget fallback;

  /// Edge length the image is decoded for.
  final double decodeSize;

  @override
  Widget build(BuildContext context) {
    if (imageBytes != null) {
      return Image.memory(
        imageBytes!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      );
    }

    final normalizedImageUrl = normalizeProductImageUrl(imageUrl);
    if (normalizedImageUrl == null) {
      return fallback;
    }

    return AppCachedNetworkImage(
      imageUrl: normalizedImageUrl,
      fit: BoxFit.cover,
      cacheWidth: (decodeSize * MediaQuery.devicePixelRatioOf(context)).round(),
      cacheHeight: (decodeSize * MediaQuery.devicePixelRatioOf(context))
          .round(),
      filterQuality: FilterQuality.low,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}
