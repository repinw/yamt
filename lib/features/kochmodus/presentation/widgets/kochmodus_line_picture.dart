import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shelf/shopping_item_disc.dart';

/// The picture of a line: the image of the Vorrat item the cook chose for it,
/// turned slightly, else the symbol the AI gave the line (the general symbol
/// without one). A food the cook did not choose never shows its photo.
class KochmodusLinePicture extends StatelessWidget {
  /// Creates the picture of [line].
  const new({required this.line, super.key});

  /// The line.
  final KochmodusLineView line;

  @override
  Widget build(BuildContext context) {
    // A picture, not text: large text does not make it larger.
    final symbol = MediaQuery.withNoTextScaling(
      child: ShoppingItemDisc(icon: line.symbol, size: AppGraphit.rowTile),
    );
    final imageUrl = line.pictureItem?.imageUrl;
    if (imageUrl == null) return symbol;
    return Transform.rotate(
      angle: AppFoodLabel.imageTilt,
      child: SizedBox.square(
        dimension: AppGraphit.rowTile,
        child: ColoredBox(
          color: FoodLabelColors.of(context).tile,
          child: AppCachedNetworkImage(
            imageUrl: imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined),
          ),
        ),
      ),
    );
  }
}
