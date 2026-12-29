import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/utils/product_image_url.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/features/inventory/domain/cook_line_food.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_icon.dart';
import 'package:yamt/features/inventory/domain/recipe_line_icon.dart';

/// The picture of an ingredient line: that of the Vorrat item the cook chose
/// for it, its product photo turned slightly or its drawn icon, else the
/// drawn icon of the line's food, also for a chosen item without a picture of
/// its own, else the letter. The user's own choice for that name is its drawn
/// icon. A food the cook did not choose never shows its photo. The recipe page
/// and the Kochmodus show their lines with it, and the recipe picture its
/// ingredients, without their own [surface].
class RecipeLinePicture extends ConsumerWidget {
  /// Creates the picture of the ingredient [line], for whose food the recipe
  /// stores [icon], and the Vorrat item the cook [chosen] for it.
  const new({
    required this.line,
    this.icon,
    this.chosen,
    this.size = AppGraphit.rowTile,
    this.fillsFrame = false,
    this.surface = true,
    super.key,
  });

  /// The whole ingredient line.
  final String line;

  /// The drawn icon the recipe stores for the food.
  final ItemIcon? icon;

  /// The Vorrat item the cook chose; `null` for none.
  final InventoryItem? chosen;

  /// Edge length of the picture.
  final double size;

  /// Passed on to [AppItemPicture.fillsFrame]; a photo in a frame stands
  /// straight.
  final bool fillsFrame;

  /// Whether the drawing or the letter has its own surface.
  final bool surface;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = chosen;
    final food = cookLineShownFood(line);
    final shown = ref.watch(
      itemIconsProvider.select(
        (known) =>
            (item == null ? null : inventoryItemIcon(item, known)) ??
            known.choiceFor(food) ??
            shownRecipeLineIcon(line, icon, known)?.name,
      ),
    );
    final url = normalizeProductImageUrl(item?.imageUrl);
    final picture = SizedBox.square(
      dimension: size,
      child: AppItemPicture(
        name: item?.name ?? food,
        icon: shown,
        imageUrl: url,
        fillsFrame: fillsFrame,
        surface: surface,
      ),
    );
    // A picture, not text: large text does not make it larger.
    return MediaQuery.withNoTextScaling(
      child: url == null || fillsFrame
          ? picture
          : Transform.rotate(angle: AppFoodLabel.imageTilt, child: picture),
    );
  }
}
