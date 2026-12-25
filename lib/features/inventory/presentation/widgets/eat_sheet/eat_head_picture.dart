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

  EatFoodPicture get _own => (
    name: head.name,
    imageUrl: head.imageUrl,
    imageBytes: head.imageBytes,
    icon: head.icon,
  );

  @override
  Widget build(BuildContext context) {
    var picture = _picture(context);
    if (head.heroTag case final tag?) picture = Hero(tag: tag, child: picture);
    final piece = AppKcalPicture(
      picture: KeyedSubtree(key: const Key('eat_head_image'), child: picture),
      width: AppFoodLabel.headPicture,
      pictureHeight: AppFoodLabel.headPictureHeight,
      barHeight: AppFoodLabel.headKcalBar,
      radius: AppRadius.lg,
      kcal: kcal,
    );
    return KeyedSubtree(
      key: const Key('eat_head_picture'),
      child: Stack(
        children: [
          // The room of a missing strip does not grow with the text.
          if (kcal == null)
            MediaQuery.withNoTextScaling(child: piece)
          else
            piece,
          if (head.canChangeIcon && !_hasPhoto(_own)) _changeIconButton(),
        ],
      ),
    );
  }

  /// "Icon ändern" as a layer over the picture area. The piece never reads
  /// out its picture, so a button inside it would be lost to screen readers.
  Widget _changeIconButton() {
    const corner = Radius.circular(AppRadius.lg);
    final fillsPiece = kcal == null;
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      bottom: fillsPiece ? 0 : null,
      height: fillsPiece ? null : AppFoodLabel.headPictureHeight,
      // A material of its own, so the tap ripple shows above the picture.
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.vertical(
          top: corner,
          bottom: fillsPiece ? corner : Radius.zero,
        ),
        clipBehavior: Clip.antiAlias,
        child: AppItemIconButton(
          name: head.name,
          icon: head.icon,
          imageUrl: head.imageUrl,
          child: const SizedBox.expand(),
        ),
      ),
    );
  }

  Widget _picture(BuildContext context) {
    final own = _own;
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
