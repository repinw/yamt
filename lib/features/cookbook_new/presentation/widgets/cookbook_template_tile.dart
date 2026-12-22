import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_card.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/core/widgets/app_macro_line.dart';
import 'package:yamt/features/cookbook_new/domain/cookbook_overview.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_entry_ink_well.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_stock_line.dart';

/// Most letter tiles on a Vorlage tile.
const int _maxLetterTiles = 3;

/// Most lines of the name; a longer name ends with "…" (B9).
const int _maxNameLines = 3;

/// Card of a Vorlage: a drawn icon or letter tile per food, its name, the
/// energy and macros of one portion, and the stock line.
class CookbookTemplateTile extends StatelessWidget {
  /// Creates the tile for [entry].
  const new({
    required this.entry,
    required this.onOpen,
    required this.onRemove,
    required this.onPlan,
    super.key,
  });

  /// Key of the tile of the Vorlage [id].
  static ValueKey<String> tileKey(String id) =>
      ValueKey<String>('cookbook-template-$id');

  /// The Vorlage with its stock flags.
  final CookbookEntry entry;

  /// Opens the Vorlage.
  final VoidCallback onOpen;

  /// Removes the Vorlage.
  final VoidCallback onRemove;

  /// Plans one portion of the Vorlage for a day.
  final VoidCallback onPlan;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final meal = entry.meal;
    final portions = meal.totalPortions < 1 ? 1 : meal.totalPortions;

    return SizedBox(
      width: AppGraphit.stripTileWidth,
      child: CookbookEntryInkWell(
        onOpen: onOpen,
        onRemove: onRemove,
        onPlan: onPlan,
        child: AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              _LetterTiles(
                names: [
                  for (final component in meal.components.take(_maxLetterTiles))
                    component.name,
                ],
              ),
              Text(
                meal.name,
                maxLines: _maxNameLines,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(color: colors.ink),
              ),
              AppMacroLine(
                kcal: meal.totalKcal / portions,
                protein: meal.totalProtein / portions,
                carbs: meal.totalCarbs / portions,
                fat: meal.totalFat / portions,
              ),
              if (entry.inStock.isNotEmpty) CookbookStockLine(entry: entry),
            ],
          ),
        ),
      ),
    );
  }
}

class _LetterTiles extends StatelessWidget {
  const new({required this.names});

  final List<String> names;

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpacing.xs,
    children: [
      for (final name in names)
        SizedBox.square(
          dimension: AppGraphit.letterTile,
          child: Consumer(
            builder: (context, ref, _) => AppItemPicture(
              name: name,
              icon: ref.watch(
                itemIconsProvider.select(
                  (known) => known.shownIcon(name, null),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}
