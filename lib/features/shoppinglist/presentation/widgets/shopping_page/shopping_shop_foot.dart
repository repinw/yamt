import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_shopping_constants.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/core/widgets/app_snack_bar_floor.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_flights.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_picture.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_picture_spot.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_syllable_name.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The foot "Im Laden": what was ticked last, to take it back, and the way to
/// add something.
class ShoppingShopFoot extends StatelessWidget {
  /// Creates the foot.
  const new({
    required this.last,
    required this.onTakeBack,
    required this.onAdd,
    this.imageUrl,
    super.key,
  });

  /// The entry ticked last while the page is open, or null.
  final ShoppingListItem? last;

  /// Address of the product image of [last].
  final String? imageUrl;

  /// Puts [last] back in its place on the list.
  final VoidCallback onTakeBack;

  /// Goes to "Zuhause", where products are added.
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return AppSnackBarFloor(
      surface: colors.surfaceContainerLow,
      child: Material(
        key: ShoppingListPageKeys.shopFoot,
        color: colors.surfaceContainerLow,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(
            AppSpacing.xxl,
            AppSpacing.md,
            AppSpacing.xxl,
            AppSpacing.xl,
          ),
          child: LayoutBuilder(
            builder: (context, room) => _arranged(
              beside: _fitsBeside(context, room.maxWidth),
              main: _main(context),
              add: FilledButton.tonal(
                key: ShoppingListPageKeys.shopAdd,
                onPressed: onAdd,
                child: Text(l10n.shoppingShopAdd),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Whether the button fits beside the rest in [room] without a word of either
  /// breaking inside.
  bool _fitsBeside(BuildContext context, double room) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final buttonStyle = FilledButtonTheme.of(context).style;
    final padding =
        buttonStyle?.padding
            ?.resolve(const {})
            ?.resolve(Directionality.of(context))
            .horizontal ??
        AppSpacing.xxxl * 2;
    final label = lineMeasure(
      context,
      buttonStyle?.textStyle?.resolve(const {}) ?? theme.textTheme.labelLarge,
    );
    final button = label.width(l10n.shoppingShopAdd) + padding;
    label.dispose();
    final words = lineMeasure(context, theme.textTheme.bodyMedium);
    final least = last == null
        ? l10n.shoppingShopHint.split(' ').map(words.width).reduce(max)
        : AppShopping.footPicture +
              AppSpacing.md +
              words.width(l10n.shoppingShopTakeBack);
    words.dispose();
    return least + AppSpacing.md + button <= room;
  }

  Widget _arranged({
    required bool beside,
    required Widget main,
    required Widget add,
  }) => beside
      ? Row(
          spacing: AppSpacing.md,
          children: [
            Expanded(child: main),
            add,
          ],
        )
      : Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: AppSpacing.xs,
          children: [
            SizedBox(width: double.infinity, child: main),
            add,
          ],
        );

  Widget _main(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: colors.onSurfaceVariant,
    );
    return switch (last) {
      null => Text(l10n.shoppingShopHint, style: muted),
      final item => AppInkWell(
        key: ShoppingListPageKeys.shopTakeBack,
        onTap: onTakeBack,
        child: Row(
          spacing: AppSpacing.md,
          children: [
            SizedBox.square(
              dimension: AppShopping.footPicture,
              child: ShoppingPictureSpot(
                key: ValueKey(item.id),
                moveKey: item.normalizedName,
                zone: ShoppingPictureZone.last,
                child: ShoppingPicture(item: item, imageUrl: imageUrl),
              ),
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LayoutBuilder(
                    builder: (context, room) => ShoppingOneLineText(
                      text: item.name,
                      width: room.maxWidth,
                      textAlign: TextAlign.start,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  Text(
                    l10n.shoppingShopTakeBack,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.secondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    };
  }
}
