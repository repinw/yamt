import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/hero_tags.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/widgets/nutrition_facts_rows.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_icon.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_sheet_state.dart';
import 'package:yamt/features/inventory/presentation/formatters/inventory_nutrition_format.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_list_entry.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_label_table.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_page_header.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_l10n.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The header of the eat page of [item]: its name, brand, stock and picture.
/// [brand], [caption] and [imageBytes] stand in place of the item's own.
/// With a [topRow] the picture stands in the corner of the page, and a given
/// [brand] stays above the name.
EatPageHeader inventoryItemEatHeader({
  required AppLocalizations l10n,
  required InventoryItemEatSheetState state,
  required InventoryItem item,
  required String? icon,
  required String? brand,
  required String? caption,
  required Uint8List? imageBytes,
  required bool canChangeIcon,
  EatPageTopRow? topRow,
}) => EatPageHeader(
  topRow: topRow,
  overline: topRow == null ? null : brand,
  canChangeIcon: canChangeIcon,
  title: item.name,
  // In the corner layout the given [brand] is the overline instead.
  brand: brand == null ? item.brand : (topRow == null ? brand : null),
  caption:
      caption ??
      (state.calculator.hasOpenStock
          ? null
          : l10n.eatPageInStock(state.stockLabel(l10n))),
  imageUrl: item.imageUrl,
  imageBytes: imageBytes,
  fallbackKey: const Key('inventory_item_eat_sheet_hero_fallback'),
  heroTag: HeroTags.stockItemImage(item.id),
  fallbackLetter: inventoryPictureLetter(item.name),
  icon: icon,
);

/// Head of the item eat page: the item header and its nutrition label.
class InventoryItemEatLabelSection extends ConsumerWidget {
  /// Creates the section for [item] in [state].
  const new({
    required this.item,
    required this.state,
    this.brand,
    this.caption,
    this.imageBytes,
    this.belowHeader,
    this.canChangeIcon = false,
    this.showsHeader = true,
    super.key,
  });

  /// Whether the item header stands above the label; off where the page has
  /// it as its head.
  final bool showsHeader;

  /// Whether a tap on the picture opens "Icon ändern", as on the Vorrat page.
  final bool canChangeIcon;

  /// The eaten item.
  final InventoryItem item;

  /// The eat page state.
  final InventoryItemEatSheetState state;

  /// Line above the name in place of the item's brand.
  final String? brand;

  /// Line under the name in place of the stock.
  final String? caption;

  /// Local image in place of the item's image.
  final Uint8List? imageBytes;

  /// Content between the header and the nutrition label.
  final Widget? belowHeader;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final nutrition = state.nutrition;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xxl,
      children: [
        if (showsHeader)
          inventoryItemEatHeader(
            l10n: l10n,
            state: state,
            item: item,
            icon: ref.watch(
              itemIconsProvider.select(
                (known) => inventoryItemIcon(item, known),
              ),
            ),
            brand: brand,
            caption: caption,
            imageBytes: imageBytes,
            canChangeIcon: canChangeIcon,
          ),
        ?belowHeader,
        if (nutrition != null)
          EatLabelTable(
            key: const Key('inventory_item_nutrition_table'),
            rows: nutritionFactsRows(
              context,
              eaten: nutrition.eaten,
              per100: nutrition.per100,
              unknownEaten: l10n.eatPageAmountUnknown,
            ),
            per100Header: l10n.caloriesEntryPer100Label(
              state.nutritionUnit(l10n),
            ),
            eatenHeader: switch (nutrition.amount) {
              final amount? => formatNutritionHeaderAmount(
                l10n,
                amount,
                state.nutritionUnit(l10n),
              ),
              null => l10n.eatPageAmountUnknown,
            },
          ),
      ],
    );
  }
}
