import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_section_header.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/application/cook_line_amount.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_pick_list.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_pick_sort.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row_end.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_amount_text.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_hub_search_results/product_search_hub_search_results.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_row_content.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_row_tile.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_section_heading.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The foods of "Welches nimmst du?", which scroll under the search field. A
/// tap only says which food the cook means; nothing is picked by itself. When
/// the line goes while the sheet is open, the foods stay as they were.
class KochmodusPickList extends ConsumerStatefulWidget {
  /// Creates the list of the line [lineId] of the cooking of [target].
  const new({
    required this.controller,
    required this.target,
    required this.lineId,
    required this.keep,
    required this.onStock,
    required this.onFillIn,
    required this.onGeneric,
    required this.onHit,
    super.key,
  });

  /// Scrolls the list, and the sheet with it.
  final ScrollController controller;

  /// The page that cooks.
  final KochmodusTarget target;

  /// The line the foods are for.
  final String lineId;

  /// Whether the line keeps its foods ("Zweite Packung").
  final bool keep;

  /// Called with the Vorrat food the cook tapped, under its row's name.
  final void Function(InventoryItem item, String name) onStock;

  /// Called for the pencil of a Vorrat food that lacks a value.
  final ValueChanged<InventoryItem> onFillIn;

  /// Called with the plain food the cook tapped, under its row's name.
  final void Function(GenericFood food, String name) onGeneric;

  /// Called with the brand hit the cook tapped, under its row's name.
  final void Function(OffProductSearchResult hit, String? name) onHit;

  @override
  ConsumerState<KochmodusPickList> createState() => _KochmodusPickListState();
}

class _KochmodusPickListState extends ConsumerState<KochmodusPickList> {
  // What was listed while the line was there.
  KochmodusPickContent? _listed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final content = ref.watch(
      kochmodusPickListProvider(
        widget.target,
        widget.lineId,
        keep: widget.keep,
        localeCode: Localizations.localeOf(context).languageCode,
      ),
    );
    if (content.line != null) _listed = content;
    final list = _listed ?? content;
    final typed = list.query.isNotEmpty;
    final listed = [
      for (final pick in [...list.suggested, ...list.found, ...list.all])
        pick.row,
      ...list.plain,
      ...list.brands,
    ];

    Widget stockRow(KochmodusPickRow pick) {
      final item = pick.offer.item;
      return ProductSearchRowTile(
        row: pick.row,
        end: null,
        listed: listed,
        note: _note(l10n, colors, pick),
        onTap: () => widget.onStock(item, pick.row.name ?? item.name),
        onFillIn: () => widget.onFillIn(item),
      );
    }

    // A plain food or a brand hit.
    Widget foodRow(ProductSearchRow row) => ProductSearchRowTile(
      row: row,
      end: productSearchRowEnd(
        row,
        isDiary: false,
        offersPlus: false,
        vorrat: const [],
      ),
      listed: listed,
      note: row.source is ProductSearchGenericSource
          ? (text: l10n.kochmodusPickerTypical, color: colors.muted)
          : null,
      onTap: () {
        switch (row.source) {
          case ProductSearchGenericSource(:final food):
            widget.onGeneric(food, row.name ?? food.name);
          case ProductSearchHitSource(:final hit):
            widget.onHit(hit, row.name);
          case ProductSearchOwnPackSource() || ProductSearchRecentSource():
            break;
        }
      },
    );

    // Rows are ruled off from their heading and from each other, as in the
    // search.
    final rule = Divider(height: 1, color: colors.rule);
    final card = list.plain.isEmpty
        ? null
        : Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: ProductSearchTopCard(rows: list.plain, rowBuilder: foodRow),
          );
    final children = <Widget>[
      if (!typed && list.suggested.isNotEmpty) ...[
        ProductSearchSectionHeading(title: l10n.kochmodusPickerSuggested),
        for (final pick in list.suggested) ...[rule, stockRow(pick)],
      ],
      for (final (index, pick) in list.found.indexed) ...[
        if (index > 0) rule,
        stockRow(pick),
      ],
      ?card,
      if (!typed && list.all.isNotEmpty) ...[
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xs),
          child: Row(
            children: [
              Expanded(child: AppSectionHeader(title: l10n.kochmodusPickerAll)),
              const KochmodusPickSort(),
            ],
          ),
        ),
        for (final pick in list.all) ...[rule, stockRow(pick)],
      ],
      if (list.brands.isNotEmpty) ...[
        ProductSearchSectionHeading(title: l10n.productSearchBrandHeading),
        for (final row in list.brands) ...[rule, foodRow(row)],
      ],
    ];
    return CustomScrollView(
      controller: widget.controller,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          sliver: SliverList.builder(
            itemCount: children.length,
            itemBuilder: (context, index) => children[index],
          ),
        ),
      ],
    );
  }

  // What stands at the top right of the row of a Vorrat food: the cooking
  // that holds all of it, else what is free of it, warning when that is too
  // little.
  ProductSearchRowNote _note(
    AppLocalizations l10n,
    FoodLabelColors colors,
    KochmodusPickRow pick,
  ) {
    final (:offer, row: _, :needed, :holder) = pick;
    if (offer.held && offer.reserved > 0) {
      return (
        text: holder == null
            ? l10n.kochmodusPickerHeld
            : l10n.kochmodusPickerHeldFor(holder),
        color: colors.muted,
      );
    }
    // Worded as the search words what the Vorrat holds.
    final item = offer.item;
    final unit = item.amountUnit ?? InventoryAmountUnit.piece;
    final scale = unit == InventoryAmountUnit.piece ? cookAmountScale(item) : 1;
    final free = productSearchStockAmountText(
      l10n,
      offer.available / scale,
      unit,
    );
    return needed != null && offer.available < needed
        ? (text: l10n.kochmodusOnlyAvailable(free), color: colors.low)
        : (text: l10n.productSearchStock(free), color: colors.accentText);
  }
}
