import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/product_image_url.dart';
import 'package:yamt/core/widgets/app_item_icon_button.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_head.dart';

/// Most pictures of foods the piece shows.
const _maxTiles = 4;

/// The piece on the left of an eat page head: the picture with the kcal strip
/// under it. Without [kcal] the picture takes the room of the strip too.
class EatHeadPicture extends StatelessWidget {
  /// Creates the piece of [head].
  const new({required this.head, required this.kcal, super.key});

  /// The head.
  final EatHead head;

  /// The kcal with their unit, or null where no strip shows.
  final String? kcal;

  @override
  Widget build(BuildContext context) {
    final piece = AppKcalPicture(
      picture: KeyedSubtree(
        key: const Key('eat_head_image'),
        child: _interactive(context),
      ),
      width: AppFoodLabel.headPicture,
      pictureHeight: AppFoodLabel.headPictureHeight,
      barHeight: AppFoodLabel.headKcalBar,
      radius: AppRadius.lg,
      kcal: kcal,
    );
    return KeyedSubtree(
      key: const Key('eat_head_picture'),
      // The room of a missing strip does not grow with the text.
      child: kcal == null ? MediaQuery.withNoTextScaling(child: piece) : piece,
    );
  }

  /// The picture with the hero flight and "Icon ändern".
  Widget _interactive(BuildContext context) {
    var picture = _picture(context);
    if (head.heroTag case final tag?) picture = Hero(tag: tag, child: picture);
    if (head.canChangeIcon && head.imageBytes == null) {
      picture = AppItemIconButton(
        name: head.name,
        icon: head.icon,
        imageUrl: head.imageUrl,
        child: picture,
      );
    }
    return picture;
  }

  Widget _picture(BuildContext context) {
    final own = (
      name: head.name,
      imageUrl: head.imageUrl,
      imageBytes: head.imageBytes,
      icon: head.icon,
    );
    final foods = head.foods;
    // An own photo of a meal wins over the pictures of its foods.
    if (_hasPhoto(own) || foods.isEmpty) return _FoodPicture(food: own);
    final tiles = [
      for (final (index, food) in foods.take(_maxTiles).indexed)
        Expanded(
          key: Key('eat_head_picture_tile_$index'),
          child: _FoodPicture(food: food),
        ),
    ];
    Widget line(List<Widget> tiles) => Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xxs,
      children: tiles,
    );
    return ColoredBox(
      color: FoodLabelColors.of(context).paper,
      child: tiles.length <= 2
          ? line(tiles)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.xxs,
              children: [
                Expanded(child: line(tiles.sublist(0, 2))),
                if (tiles.length == 3)
                  tiles.last
                else
                  Expanded(child: line(tiles.sublist(2))),
              ],
            ),
    );
  }
}

bool _hasPhoto(EatFoodPicture food) =>
    food.imageBytes != null || normalizeProductImageUrl(food.imageUrl) != null;

/// The picture of one food, marked with what it shows.
class _FoodPicture extends StatelessWidget {
  const new({required this.food});

  final EatFoodPicture food;

  @override
  Widget build(BuildContext context) {
    final kind = _hasPhoto(food)
        ? 'photo'
        : food.icon != null
        ? 'icon'
        : 'letter';
    return KeyedSubtree(
      key: Key('eat_picture_kind_$kind'),
      child: AppItemPicture(
        name: food.name,
        icon: food.icon,
        imageUrl: food.imageUrl,
        imageBytes: food.imageBytes,
        fillsFrame: true,
      ),
    );
  }
}
