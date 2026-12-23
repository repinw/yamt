import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';

/// Thumbnail of a product candidate: its image, else, also when that fails to
/// load, the drawn icon already known for it, else its initial. An own choice
/// for the name goes before [iconName], and that before the icon known for the
/// name. A candidate is never asked about.
class ProductCandidateThumbnail extends ConsumerWidget {
  /// Creates a [ProductCandidateThumbnail].
  const new({
    required this.name,
    this.imageUrl,
    this.iconName,
    this.size = 36,
    this.borderRadius = 6,
    super.key,
  });

  /// Name of the product.
  final String name;

  /// Image URL of the product.
  final String? imageUrl;

  /// Name of the drawn icon that the product brings, as a plain food does.
  final String? iconName;

  /// Width and height of the thumbnail square.
  final double size;

  /// Corner radius of the thumbnail.
  final double borderRadius;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final own = switch (iconName) {
      final iconName? => ItemIcon.given(iconName),
      null => null,
    };
    final drawn = SizedBox.square(
      dimension: size,
      child: AppItemPicture(
        name: name,
        icon: ref.watch(
          itemIconsProvider.select((known) => known.shownIcon(name, own)),
        ),
      ),
    );
    final imageUrl = this.imageUrl;
    if (imageUrl == null || imageUrl.isEmpty) return drawn;
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: AppCachedNetworkImage(
        imageUrl: imageUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => drawn,
      ),
    );
  }
}
