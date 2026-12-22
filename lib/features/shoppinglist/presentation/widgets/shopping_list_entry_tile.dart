import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_shopping_constants.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf_placement.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shelf/shopping_item_disc.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shelf/shopping_unassigned_outline.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_entry_picture.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_planned_meal_text.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_tile_flight.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// One entry as a tile: a tap ticks it off, a long press opens its details.
/// An entry without a shelf has a dashed outline instead of a surface. In the
/// tabs "Vorschläge" and "Favoriten" the entry is not on the list: a tap puts
/// it there, and the tile flies small into the tab "Liste".
class ShoppingListEntryTile extends ConsumerWidget {
  /// Creates the tile.
  const new({
    required this.item,
    required this.placement,
    required this.onTap,
    required this.onLongPress,
    this.markPrivate = false,
    this.imageUrl,
    this.reason,
    this.onPushBack,
    this.flyTo,
    this.onDetails,
    this.favoritesTab,
    super.key,
  });

  /// The entry. A done entry shows ticked until it moves to the cart.
  final ShoppingListItem item;

  /// Shelf of the entry.
  final ShoppingShelfPlacement placement;

  /// Ticks the entry off, or takes the tick back.
  final VoidCallback onTap;

  /// Opens the details of the entry.
  final VoidCallback onLongPress;

  /// Whether a private entry shows a lock, as it does among household
  /// entries.
  final bool markPrivate;

  /// Address of the product image that stands in place of the drawn icon, or
  /// null.
  final String? imageUrl;

  /// Why the entry is suggested; stands in place of its note.
  final String? reason;

  /// Pushes a suggestion behind the others; shows a cross when given.
  final VoidCallback? onPushBack;

  /// The tab the tile flies into when it is tapped, or null.
  final GlobalKey? flyTo;

  /// Opens the details in place of [onLongPress]; completes, once they are
  /// closed, with whether the entry was saved as a favorite there.
  final Future<bool> Function()? onDetails;

  /// The tab "Favoriten", which the tile flies into when [onDetails] says
  /// the entry became a favorite.
  final GlobalKey? favoritesTab;

  VoidCallback _longPress(BuildContext context) {
    final open = onDetails;
    final target = favoritesTab;
    if (open == null || target == null) return onLongPress;
    return () async {
      final savedAsFavorite = await open();
      if (savedAsFavorite && context.mounted) {
        flyShoppingTile(context, target);
      }
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final brand = item.brand ?? '';
    final note = shoppingEntryNoteText(
      context,
      item,
      now: ref.watch(clockProvider)(),
    );
    final noteStyle = theme.textTheme.labelSmall?.copyWith(
      color: colors.onSurfaceVariant,
    );
    final noteLine = reason ?? note;
    final outlined = !placement.isAssigned && !item.isDone;
    return Semantics(
      button: true,
      selected: item.isDone,
      onTapHint: flyTo != null
          ? l10n.shoppingListSuggestionAddHint
          : item.isDone
          ? l10n.shoppingListPutBackHint
          : l10n.shoppingListTickOffHint,
      onLongPressHint: l10n.shoppingListDetailsHint,
      child: Material(
        color: item.isDone
            ? colors.primaryContainer
            : outlined
            ? Colors.transparent
            : colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.md),
        clipBehavior: Clip.antiAlias,
        child: ShoppingUnassignedOutline(
          visible: outlined,
          child: AppInkWell(
            onTap: () {
              if (flyTo case final target?) flyShoppingTile(context, target);
              onTap();
            },
            onLongPress: _longPress(context),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppShopping.tileMinHeight,
              ),
              child: Stack(
                children: [
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: AppSpacing.xs,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (item.isDone)
                            ShoppingItemDisc(
                              icon: placement.icon,
                              size: AppShopping.itemDisc,
                              ticked: true,
                            )
                          else
                            ShoppingEntryPicture(
                              item: item,
                              size: AppShopping.itemDisc,
                              imageUrl: imageUrl,
                            ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            item.name,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelLarge,
                          ),
                          if (brand.isNotEmpty)
                            Text(
                              brand,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: noteStyle,
                            ),
                          if (noteLine.isNotEmpty)
                            Text(
                              noteLine,
                              textAlign: TextAlign.center,
                              style: noteStyle,
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (markPrivate && item.isPrivate)
                    PositionedDirectional(
                      top: AppSpacing.xs,
                      start: AppSpacing.xs,
                      child: Icon(
                        Icons.lock_outline_rounded,
                        size: AppShopping.privateLockSize,
                        semanticLabel: l10n.shoppingListScopePrivate,
                      ),
                    ),
                  if (item.quantity > 1)
                    PositionedDirectional(
                      top: AppSpacing.xs,
                      end: AppSpacing.xs,
                      child: _QuantityBadge(item: item),
                    ),
                  if (onPushBack != null)
                    PositionedDirectional(
                      top: 0,
                      end: 0,
                      child: IconButton(
                        tooltip: l10n.shoppingListSuggestionPushBackAction(
                          item.name,
                        ),
                        style: IconButton.styleFrom(
                          tapTargetSize: MaterialTapTargetSize.padded,
                          minimumSize: const Size.square(
                            AppShopping.tileDismissSize,
                          ),
                        ),
                        iconSize: AppShopping.tileDismissIcon,
                        onPressed: onPushBack,
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuantityBadge extends StatelessWidget {
  const new({required this.item});

  final ShoppingListItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      constraints: const BoxConstraints(
        minWidth: AppShopping.quantityBadge,
        minHeight: AppShopping.quantityBadge,
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.inverseSurface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        '${item.quantity}',
        key: ShoppingListPageKeys.tileQuantity(item.id),
        style: context
            .graphitRegularNumberOn(theme.textTheme.labelMedium)
            ?.copyWith(color: colors.onInverseSurface),
      ),
    );
  }
}
