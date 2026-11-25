import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_shopping_constants.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_sections.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shelf/shopping_shelf_labels.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_entry_grid.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_tile_actions.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The entry tiles as slivers, each group under the heading of its shelf or
/// its label, or in one group without a heading when sorted by name.
class ShoppingListShelfGrid extends StatelessWidget {
  /// Creates the grid.
  const new({required this.groups, required this.actions, super.key});

  /// The tiles in their groups, in list order.
  final List<ShoppingListTileGroup> groups;

  /// What the tiles do.
  final ShoppingTileActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return SliverMainAxisGroup(
      slivers: [
        for (final group in groups) ...[
          if (_heading(l10n, group) case (:final key, :final text))
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Text(
                  text.toUpperCase(),
                  key: ShoppingListPageKeys.shelfHeading(key),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                    letterSpacing: AppShopping.shelfHeadingLetterSpacing,
                  ),
                ),
              ),
            ),
          ShoppingListEntryGrid(tiles: group.tiles, actions: actions),
        ],
      ],
    );
  }

  ({String key, String text})? _heading(
    AppLocalizations l10n,
    ShoppingListTileGroup group,
  ) {
    if (group.shelf case final shelf?) {
      return (key: shelf.name, text: shoppingShelfLabel(l10n, shelf));
    }
    return switch (group.label) {
      ShoppingGroupLabel.plan => (
        key: 'plan',
        text: l10n.shoppingSuggestionsPlanHeading,
      ),
      ShoppingGroupLabel.more => (
        key: 'more',
        text: l10n.shoppingSuggestionsMoreHeading,
      ),
      null => null,
    };
  }
}
