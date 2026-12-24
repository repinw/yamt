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
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_head.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_label_table.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_l10n.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The rows of the nutrition table of the amount in [state]; none for a food
/// without values.
List<NutritionFactsRow> inventoryItemEatFacts(
  BuildContext context,
  InventoryItemEatSheetState state,
) {
  final nutrition = state.nutrition;
  return nutrition == null
      ? const <NutritionFactsRow>[]
      : nutritionFactsRows(
          context,
          eaten: nutrition.eaten,
          per100: nutrition.per100,
          unknownEaten: AppLocalizations.of(context)!.eatPageAmountUnknown,
        );
}

/// The head of the eat page of [item]: its name, brand, stock and picture.
/// [caption] and [imageBytes] stand in place of the item's own, and an
/// [overline] in place of the brand.
EatHead inventoryItemEatHead(
  BuildContext context,
  WidgetRef ref, {
  required InventoryItemEatSheetState state,
  required InventoryItem item,
  required String? overline,
  required String? caption,
  required Uint8List? imageBytes,
  required bool canChangeIcon,
}) {
  final l10n = AppLocalizations.of(context)!;
  return EatHead(
    name: item.name,
    facts: inventoryItemEatFacts(context, state),
    overline: overline,
    brand: overline == null ? item.brand : null,
    caption:
        caption ??
        (state.calculator.hasOpenStock ? null : state.stockLine(l10n)),
    imageUrl: item.imageUrl,
    imageBytes: imageBytes,
    icon: ref.watch(
      itemIconsProvider.select((known) => inventoryItemIcon(item, known)),
    ),
    heroTag: HeroTags.stockItemImage(item.id),
    canChangeIcon: canChangeIcon,
  );
}

/// The nutrition label of the item eat page.
class InventoryItemEatLabelSection extends StatelessWidget {
  /// Creates the label of the amount in [state].
  const new({required this.state, this.above, super.key});

  /// The eat page state.
  final InventoryItemEatSheetState state;

  /// Content above the label, such as the preparation chips of an AI food.
  final Widget? above;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final nutrition = state.nutrition;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xxl,
      children: [
        ?above,
        if (nutrition != null)
          EatLabelTable(
            key: const Key('inventory_item_nutrition_table'),
            rows: inventoryItemEatFacts(context, state),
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
