import 'package:collection/collection.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/inventory/application/inventory_search_service.dart';
import 'package:yamt/features/inventory/domain/cook_line_food.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_controller.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_pick_search_controller.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_pick_sort_controller.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_picker_offers.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_picker_row.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_rows.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_rules.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

part 'kochmodus_pick_list.g.dart';

/// A Vorrat food of "Welches nimmst du?": its row as the search shows it,
/// what it has for the line (`offer`), what the pick still needs of it
/// (`needed`, in the item's unit), and the other cooking that holds it.
typedef KochmodusPickRow = ({
  KochmodusOffer offer,
  ProductSearchRow row,
  int? needed,
  String? holder,
});

/// What "Welches nimmst du?" lists for its `line`, `null` when the line is
/// gone. Before typing: the Vorrat foods that resemble the line
/// (`suggested`), the card with the line's plain food (`plain`), and every
/// other food (`all`). While typing a `query`: the Vorrat foods that hold the
/// words (`found`), the card with `plain` foods, and the `brands`.
typedef KochmodusPickContent = ({
  KochmodusLineView? line,
  String query,
  List<KochmodusPickRow> suggested,
  List<KochmodusPickRow> found,
  List<ProductSearchRow> plain,
  List<KochmodusPickRow> all,
  List<ProductSearchRow> brands,
});

/// What the pick for [line] is about: its need, or what its items still lack
/// when it [keep]s them ("Zweite Packung").
TemplateIngredientRequirement? kochmodusPickNeed(
  KochmodusLineView line, {
  required bool keep,
}) {
  final (need, missing) = (line.need, line.shortBy);
  if (!keep || need == null || missing == null) return need;
  return TemplateIngredientRequirement(
    amount: missing,
    unit: need.unit,
    name: need.name,
    countMeasureLabel: need.countMeasureLabel,
  );
}

/// The list of the sheet of the line [lineId] of the cooking of [target], in
/// the language [localeCode]; with [keep] without the foods the line takes
/// already.
@riverpod
KochmodusPickContent kochmodusPickList(
  Ref ref,
  KochmodusTarget target,
  String lineId, {
  required bool keep,
  required String localeCode,
}) {
  ref.watch(kochmodusControllerProvider(target));
  final view = ref
      .watch(kochmodusControllerProvider(target).notifier)
      .viewWithoutRest(lineId);
  final search = ref.watch(kochmodusPickSearchControllerProvider);
  final byName = ref.watch(kochmodusPickSortControllerProvider);
  final line = view?.lines.firstWhereOrNull((line) => line.id == lineId);
  if (view == null || line == null) {
    return (
      line: null,
      query: search.query,
      suggested: const [],
      found: const [],
      plain: const [],
      all: const [],
      brands: const [],
    );
  }
  final kept = {
    if (keep)
      for (final take in line.takes) take.itemId,
  };
  final (whole, wanted) = (
    line.need?.amount,
    kochmodusPickNeed(line, keep: keep)?.amount,
  );
  int? neededOf(KochmodusOffer offer) => switch (offer.needed) {
    final needed? when whole != null && wanted != null && whole > 0 =>
      needed * wanted ~/ whole,
    final needed => needed,
  };
  final milliliterFoods = productSearchMilliliterFoods([...view.items.values]);
  List<KochmodusPickRow> rows(Iterable<KochmodusOffer> offers) => [
    for (final offer in offers)
      if (!kept.contains(offer.item.id))
        (
          offer: offer,
          row: _row(offer.item, milliliterFoods),
          needed: neededOf(offer),
          holder: view.holders[offer.item.id],
        ),
  ];
  final offers = kochmodusPickerOffers(view, lineId, localeCode: localeCode);
  final found = search.query.isEmpty
      ? const <KochmodusPickRow>[]
      : rows(_found(kochmodusOffers(view, lineId), search.query));
  final card = ref
      .watch(
        kochmodusPickPlainFoodProvider(
          line.namedText,
          cookLineFoodName(line.namedText),
        ),
      )
      .value;
  final fitting = rows(offers.matches);
  bool enough(KochmodusPickRow pick) =>
      !pick.offer.held && pick.offer.available >= (pick.needed ?? 0);
  return (
    line: line,
    query: search.query,
    // Those with enough for the line come first.
    suggested: [...fitting.where(enough), ...fitting.whereNot(enough)],
    found: found,
    plain: search.query.isEmpty ? [?card] : search.plain,
    all: rows(offers.rest.sorted((a, b) => _compare(a, b, byName: byName))),
    brands: productSearchWithoutOwnPacks(search.brands, [
      for (final pick in found) pick.row,
    ]),
  );
}

int _compare(KochmodusOffer a, KochmodusOffer b, {required bool byName}) {
  final newest = byName ? 0 : b.item.entryDate.compareTo(a.item.entryDate);
  return newest != 0
      ? newest
      : a.item.name.toLowerCase().compareTo(b.item.name.toLowerCase());
}

List<KochmodusOffer> _found(List<KochmodusOffer> offers, String query) {
  final ids = {
    for (final item in const InventorySearchService().filterItems(
      items: [for (final offer in offers) offer.item],
      query: query,
    ))
      item.id,
  };
  return [
    for (final offer in offers)
      if (ids.contains(offer.item.id)) offer,
  ];
}

// One row per item, so each shows what it has itself.
ProductSearchRow _row(InventoryItem item, Set<String> milliliterFoods) =>
    ProductSearchRow(
      id: 'own_${item.id}',
      foodKey: productSearchItemKey(item),
      source: ProductSearchOwnPackSource([item]),
      name: item.name,
      nutrition: item.nutrition,
      imageUrl: item.imageUrl,
      per100Ml:
          item.amountUnit == InventoryAmountUnit.milliliter ||
          milliliterFoods.contains(productSearchFoodKey(item.name, item.brand)),
    );
