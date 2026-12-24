import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_generic_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_amount_text.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_bar_frame.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_cut_line.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_save_button.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The bar of "Produkt ersetzen" while a plain food is picked (K72): what
/// becomes what, the amount and the kcal it will have, and "Ersetzen".
class ProductSearchReplaceBar extends ConsumerWidget {
  /// Creates the bar of the picked [row] with its plain [food].
  const new({
    required this.args,
    required this.replaced,
    required this.row,
    required this.food,
    required this.onReplace,
    super.key,
  });

  /// Key of the bar.
  static const barKey = Key('product_search_replace_bar');

  /// Key of "Ersetzen".
  static const actionKey = Key('product_search_replace_action');

  /// Route args of the search.
  final ProductSearchHubRouteArgs args;

  /// The food of the Vorrat that is replaced.
  final InventoryItem replaced;

  /// The picked row, which names the new food.
  final ProductSearchRow row;

  /// The plain food of [row].
  final GenericFood food;

  /// Replaces the food.
  final VoidCallback onReplace;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final colors = FoodLabelColors.of(context);
    final amount = switch (productSearchReplacementAmount(
      args: args,
      food: food,
      vorrat: ref.watch(inventoryItemsProvider),
    )) {
      CollectedPieces(:final count) => productSearchAmountText(
        l10n,
        count.toDouble(),
        InventoryAmountUnit.piece,
      ),
      CollectedMeasure(:final value, :final unit) => productSearchAmountText(
        l10n,
        value,
        unit,
      ),
      // The cook says it after "Ersetzen" (K73).
      CollectedPacks() || null => null,
    };
    final kcal = switch (food.nutrition.per100Kcal) {
      final kcal? => NumberFormat(
        '#,##0',
        l10n.localeName,
      ).format(kcal.round()),
      null => l10n.productSearchNoValue,
    };
    final per100 = food.unit == InventoryAmountUnit.milliliter
        ? l10n.productSearchLabelKcalPer100ml(kcal)
        : l10n.productSearchLabelKcalPer100g(kcal);
    final line = amount == null
        ? per100
        : l10n.inventoryRowInfo(amount, per100);

    final from = replaced.name;
    final to = row.name!;
    final nameStyle = textTheme.titleSmall?.copyWith(color: colors.ink);
    final lineStyle = context
        .graphitRegularNumberOn(textTheme.bodySmall)
        ?.copyWith(color: colors.muted);
    // The old name is cut down to its first letter before the new one is.
    final leastFrom = measureTextWidth(
      context,
      '${from.characters.take(1)}…',
      nameStyle,
    );
    const arrow = AppSizes.iconSmall + AppSpacing.tight * 2;
    return ProductSearchBarFrame(
      key: barKey,
      buttonLabel: l10n.productSearchReplaceAction,
      summaryWidth:
          AppSpacing.xs +
          math.max(
            leastFrom + arrow + measureTextWidth(context, to, nameStyle),
            measureTextWidth(context, line, lineStyle),
          ),
      summary: Padding(
        padding: const EdgeInsetsDirectional.only(start: AppSpacing.xs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LayoutBuilder(
              builder: (context, constraints) => Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.tight,
                children: [
                  Flexible(
                    child: _Name(name: from, style: nameStyle),
                  ),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: AppSizes.iconSmall,
                    color: colors.muted,
                  ),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: math.max(
                        0,
                        constraints.maxWidth - arrow - leastFrom,
                      ),
                    ),
                    child: _Name(name: to, style: nameStyle),
                  ),
                ],
              ),
            ),
            Text(line, style: lineStyle),
          ],
        ),
      ),
      button: ProductSearchSaveButton(
        key: actionKey,
        label: l10n.productSearchReplaceAction,
        onPressed: onReplace,
      ),
    );
  }
}

/// One of the two names on the first line, cut with "…" when too long. A
/// screen reader reads it whole.
class _Name extends StatelessWidget {
  const new({required this.name, required this.style});

  final String name;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Semantics(
    label: name,
    excludeSemantics: true,
    child: LayoutBuilder(
      builder: (context, constraints) => Text(
        productSearchCutLine(
          context,
          name: name,
          width: constraints.maxWidth,
          style: style,
        ),
        style: style,
        maxLines: 1,
        softWrap: false,
      ),
    ),
  );
}
