import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/utils/product_image_url.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shelf/shopping_item_disc.dart';

/// The picture of an entry on its tile and in its details sheet: the product
/// image where there is one, else the [ShoppingItemDisc] with the icon of its
/// shelf. A ticked entry and an image that fails to load show the disc too.
class ShoppingItemPicture extends StatelessWidget {
  /// Creates the picture.
  const new({
    required this.icon,
    required this.size,
    this.imageUrl,
    this.ticked = false,
    super.key,
  });

  /// The shelf icon of the entry, for the disc.
  final ShoppingItemIcon icon;

  /// Edge length at text scale one, the same as the disc has.
  final double size;

  /// Address of the product image, or null if the entry has none.
  final String? imageUrl;

  /// Whether the entry is ticked, which shows the tick of the disc.
  final bool ticked;

  @override
  Widget build(BuildContext context) {
    final disc = ShoppingItemDisc(icon: icon, size: size, ticked: ticked);
    final url = normalizeProductImageUrl(imageUrl);
    if (ticked || url == null) return disc;
    final scaled = MediaQuery.textScalerOf(context).scale(size);
    final pixels = (scaled * MediaQuery.devicePixelRatioOf(context)).round();
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: SizedBox.square(
          dimension: scaled,
          child: AppCachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.cover,
            cacheWidth: pixels,
            cacheHeight: pixels,
            filterQuality: FilterQuality.low,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => disc,
          ),
        ),
      ),
    );
  }
}
