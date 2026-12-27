import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/data/item_icon_repository.dart';
import 'package:yamt/core/utils/product_image_url.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/core/widgets/app_image_placeholder.dart';

/// The picture of an item: its photo, else its drawn [icon], else the initial
/// of [name]. A photo that fails to load falls back the same way.
///
/// It fills the space its parent gives it and only draws: it never asks the
/// server for an icon. It adds nothing to the semantics, because the name
/// stands beside it. Without [surface], the drawing or the letter stands on
/// the surface its parent draws, as in a picture of several items.
class AppItemPicture extends StatelessWidget {
  /// Creates the picture of the item called [name].
  const new({
    required this.name,
    this.icon,
    this.imageUrl,
    this.imageBytes,
    this.iconRadius = AppRadius.md,
    this.fillsFrame = false,
    this.surface = true,
    super.key,
  });

  /// The name of the item.
  final String name;

  /// The name of the drawn icon, or null if the item has none.
  final String? icon;

  /// Address of the product photo, or null if the item has none.
  final String? imageUrl;

  /// Locally stored photo, which goes before [imageUrl].
  final Uint8List? imageBytes;

  /// Corner radius of the surface behind the drawn icon. A small picture
  /// needs a smaller one, or the surface turns into a circle.
  final double iconRadius;

  /// Whether the picture stands in a frame that already has the corners, such
  /// as AppKcalPicture: then the photo, the icon and the letter have no round
  /// corners of their own and no hairline.
  final bool fillsFrame;

  /// Whether the drawing or the letter has its own surface.
  final bool surface;

  /// The key of the drawing of [icon], which is there once it shows.
  static Key iconKey(String icon) => ValueKey('item-icon-$icon');

  @override
  Widget build(BuildContext context) {
    final fallback = _Drawing(
      name: name,
      icon: icon,
      radius: iconRadius,
      fillsFrame: fillsFrame,
      surface: surface,
    );
    final url = normalizeProductImageUrl(imageUrl);
    return ExcludeSemantics(
      child: imageBytes == null && url == null
          ? fallback
          : _Photo(
              url: url,
              bytes: imageBytes,
              fallback: fallback,
              fillsFrame: fillsFrame,
            ),
    );
  }
}

/// The photo, cropped to fill the space, decoded at the size it shows.
class _Photo extends StatelessWidget {
  const new({
    required this.url,
    required this.bytes,
    required this.fallback,
    required this.fillsFrame,
  });

  final String? url;
  final Uint8List? bytes;
  final Widget fallback;
  final bool fillsFrame;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Only the width is given, so the photo keeps its shape also in a
        // space that is not square.
        final pixels =
            (math.max(constraints.maxWidth, constraints.maxHeight) *
                    MediaQuery.devicePixelRatioOf(context))
                .round();
        final photo = bytes;
        return ClipRRect(
          borderRadius: BorderRadius.circular(fillsFrame ? 0 : AppRadius.md),
          child: SizedBox.expand(
            child: photo != null
                ? Image.memory(
                    photo,
                    fit: BoxFit.cover,
                    cacheWidth: pixels,
                    gaplessPlayback: true,
                    errorBuilder: (_, _, _) => fallback,
                  )
                : AppCachedNetworkImage(
                    imageUrl: url!,
                    fit: BoxFit.cover,
                    cacheWidth: pixels,
                    filterQuality: FilterQuality.low,
                    gaplessPlayback: true,
                    errorBuilder: (_, _, _) => fallback,
                  ),
          ),
        );
      },
    );
  }
}

/// The drawing of [icon] on the calm surface, else the letter: also while the
/// drawings load, and for a drawing that is missing or cannot be drawn.
class _Drawing extends ConsumerWidget {
  const new({
    required this.name,
    required this.icon,
    required this.radius,
    required this.fillsFrame,
    required this.surface,
  });

  /// A drawing of 34 in a space of 44, as in the mock.
  static const double _share = 34 / 44;

  final String name;
  final String? icon;
  final double radius;
  final bool fillsFrame;
  final bool surface;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final letter = AppImagePlaceholder(
      name: name,
      surface: surface,
      fillsFrame: fillsFrame,
    );
    final icon = this.icon;
    if (icon == null) return letter;
    final svg = ref.watch(itemIconDrawingsProvider).value?[icon];
    if (svg == null) return letter;
    return SvgPicture.string(
      svg,
      excludeFromSemantics: true,
      placeholderBuilder: (_) => letter,
      errorBuilder: (_, _, _) => letter,
      imageBuilder: (_, drawing) {
        final shown = FractionallySizedBox(
          widthFactor: _share,
          heightFactor: _share,
          child: Center(
            child: AspectRatio(
              key: AppItemPicture.iconKey(icon),
              aspectRatio: 1,
              child: drawing,
            ),
          ),
        );
        return surface
            ? AppImageSurface(
                radius: radius,
                fillsFrame: fillsFrame,
                child: shown,
              )
            : shown;
      },
    );
  }
}
