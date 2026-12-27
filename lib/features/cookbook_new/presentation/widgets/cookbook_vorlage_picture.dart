import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/widgets/app_image_placeholder.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

/// Most foods that show on the picture of a Vorlage.
const int _maxFoods = 3;

/// The picture of a Vorlage on its card: a drawn icon or letter tile per
/// food, else the first letter of its name.
class CookbookVorlagePicture extends ConsumerWidget {
  /// Creates the picture of the Vorlage [meal].
  const new({required this.meal, super.key});

  /// The saved Vorlage.
  final PreparedMeal meal;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppImageSurface(
    fillsFrame: true,
    child: meal.components.isEmpty
        ? AppImagePlaceholder(name: meal.name, surface: false)
        : Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: AppSpacing.tight,
              runSpacing: AppSpacing.tight,
              children: [
                for (final component in meal.components.take(_maxFoods))
                  SizedBox.square(
                    dimension: AppGraphit.letterTile,
                    child: AppItemPicture(
                      name: component.name,
                      icon: ref.watch(
                        itemIconsProvider.select(
                          (known) => known.shownIcon(component.name, null),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
  );
}
