import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shelf/shopping_item_disc.dart';

/// The picture of an ingredient line: the product photo of the Vorrat item
/// the cook chose for it, turned slightly, else the [symbol] the AI gave the
/// line. A food the cook did not choose never shows its photo. The recipe
/// page and the Kochmodus show their lines with it.
class RecipeLinePicture extends StatelessWidget {
  /// Creates the picture of a line with [symbol], and the photo at
  /// [imageUrl] of the item the cook chose for it.
  const new({required this.symbol, this.imageUrl, super.key});

  /// The symbol the AI gave the line.
  final ShoppingItemIcon symbol;

  /// The product photo of the item the cook chose; `null` for none.
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    if (url == null || url.isEmpty) {
      // A picture, not text: large text does not make it larger.
      return MediaQuery.withNoTextScaling(
        child: ShoppingItemDisc(icon: symbol, size: AppGraphit.rowTile),
      );
    }
    return Transform.rotate(
      angle: AppFoodLabel.imageTilt,
      child: SizedBox.square(
        dimension: AppGraphit.rowTile,
        child: ColoredBox(
          color: FoodLabelColors.of(context).tile,
          child: AppCachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const Icon(Icons.broken_image_rounded),
          ),
        ),
      ),
    );
  }
}
