import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_icon.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_list_entry.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_image_tile.dart';

/// Head of a meal on the item hub: the foods' pictures side by side, tilted
/// and overlapping, and the meal name.
class EatMealHeader extends StatelessWidget {
  /// Creates the header.
  const new({required this.title, required this.foods, super.key});

  /// Meal name, such as "Gouda + Bread".
  final String title;

  /// The foods, in meal order.
  final List<InventoryItem> foods;

  @override
  Widget build(BuildContext context) {
    const size = AppFoodLabel.mealImageTile;
    const step = size - AppFoodLabel.mealImageOverlap;
    final shown = foods
        .take(AppFoodLabel.mealHeaderImages)
        .toList(growable: false);

    return Row(
      spacing: AppSpacing.md,
      children: [
        SizedBox(
          width: size + step * (shown.length - 1),
          height: size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (final (index, food) in shown.indexed)
                Positioned(
                  left: step * index,
                  child: Consumer(
                    builder: (context, ref, _) => EatImageTile(
                      imageUrl: food.imageUrl,
                      fallbackLetter: inventoryPictureLetter(food.name),
                      icon: ref.watch(
                        itemIconsProvider.select(
                          (known) => inventoryItemIcon(food, known),
                        ),
                      ),
                      size: size,
                      angle: index.isEven
                          ? AppFoodLabel.imageTilt
                          : -AppFoodLabel.imageTilt,
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: Text(
            title,
            maxLines: AppFoodLabel.mealTitleLines,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: FoodLabelColors.of(context).ink,
              height: AppFoodLabel.mealTitleLineHeight,
            ),
          ),
        ),
      ],
    );
  }
}
