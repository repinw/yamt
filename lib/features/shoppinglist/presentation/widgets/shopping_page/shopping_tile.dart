import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_shopping_constants.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_flights.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_picture.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_picture_spot.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_syllable_name.dart';

/// What the line under the name of a small tile is.
enum ShoppingTileLine {
  /// How much to buy.
  amount,

  /// Words about an offered product, such as its brand.
  words,

  /// Why a product is offered, or that it is new.
  accent,

  /// That the stock is used up.
  warning,
}

/// What one small tile shows and does.
class ShoppingTileData {
  /// Creates the data of a tile.
  const new({
    required this.id,
    required this.testKey,
    required this.item,
    required this.hint,
    required this.onTap,
    this.onLongPress,
    this.imageUrl,
    this.line = '',
    this.lineKind = ShoppingTileLine.words,
    this.isOffer = false,
    this.isOnList = false,
    this.isMarked = false,
    this.isPrivate = false,
  });

  /// Tells tiles of the same name apart.
  final String id;

  /// The key of the tile's content.
  final Key testKey;

  /// The entry or the product on offer.
  final ShoppingListItem item;

  /// What a tap does, for screen readers.
  final String hint;

  /// Called on a tap.
  final VoidCallback onTap;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// Address of the product image.
  final String? imageUrl;

  /// The line under the name.
  final String line;

  /// What kind of line it is.
  final ShoppingTileLine lineKind;

  /// Whether the tile stands in the tray.
  final bool isOffer;

  /// Whether an offered product is on the list already, so it has a check.
  final bool isOnList;

  /// Whether the "OK" key of the keyboard takes this tile.
  final bool isMarked;

  /// Whether the tile shows a lock.
  final bool isPrivate;
}

/// A small tile: the picture, the name, one line.
class ShoppingTile extends StatelessWidget {
  /// Creates the tile.
  const new({required this.data, required this.width, super.key});

  /// What the tile shows and does.
  final ShoppingTileData data;

  /// Width of the tile.
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    // Only the name of a product on offer steps back, never its picture.
    final isPale = data.isOffer && !data.isOnList;
    return Semantics(
      button: true,
      selected: data.isOnList,
      onTapHint: data.hint,
      child: AppInkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: data.onTap,
        onLongPress: data.onLongPress,
        child: Column(
          key: data.testKey,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _picture(context),
            const SizedBox(height: AppSpacing.tight),
            ShoppingSyllableName(
              name: data.item.name,
              width: width,
              style: theme.textTheme.labelLarge?.copyWith(
                height: AppShopping.nameLineHeight,
                color: isPale ? colors.onSurfaceVariant : colors.onSurface,
              ),
            ),
            if (data.line.isNotEmpty) _line(context),
          ],
        ),
      ),
    );
  }

  /// The line under the name. A brand keeps to one line.
  Widget _line(BuildContext context) {
    final style = _lineStyle(context)
        ?.copyWith(height: AppShopping.tileLineHeight);
    return data.lineKind == ShoppingTileLine.words
        ? ShoppingOneLineText(text: data.line, width: width, style: style)
        : Text(data.line, textAlign: TextAlign.center, style: style);
  }

  TextStyle? _lineStyle(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final offer = theme.textTheme.bodyMedium?.copyWith(
      fontSize: AppShopping.offerLineSize,
    );
    return switch (data.lineKind) {
      ShoppingTileLine.amount => context.graphitRegularNumberOn(
        theme.textTheme.labelLarge?.copyWith(color: colors.secondary),
      ),
      ShoppingTileLine.words => offer?.copyWith(color: colors.onSurfaceVariant),
      ShoppingTileLine.accent => offer?.copyWith(color: colors.secondary),
      ShoppingTileLine.warning => offer?.copyWith(color: colors.error),
    };
  }

  Widget _picture(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final picture = Stack(
      fit: StackFit.expand,
      children: [
        ShoppingPictureSpot(
          moveKey: data.item.normalizedName,
          zone: data.isOffer
              ? ShoppingPictureZone.tray
              : ShoppingPictureZone.home,
          child: ShoppingPicture(item: data.item, imageUrl: data.imageUrl),
        ),
        if (data.isOnList)
          PositionedDirectional(
            end: AppSpacing.tight,
            bottom: AppSpacing.tight,
            child: CircleAvatar(
              key: ShoppingListPageKeys.trayCheck(data.item.name),
              radius: AppShopping.tileBadge / 2,
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              child: const Icon(
                Icons.check_rounded,
                size: AppShopping.tileBadgeIcon,
              ),
            ),
          ),
        if (data.isPrivate)
          const PositionedDirectional(
            start: AppSpacing.tight,
            top: AppSpacing.tight,
            child: Icon(
              Icons.lock_outline_rounded,
              size: AppShopping.privateLockSize,
            ),
          ),
      ],
    );
    return SizedBox(
      height: AppShopping.tilePictureHeight,
      child: data.isMarked
          ? DecoratedBox(
              key: ShoppingListPageKeys.trayMarked,
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: Border.all(
                  color: colors.primary,
                  width: AppShopping.strongLine,
                ),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: picture,
            )
          : picture,
    );
  }
}
