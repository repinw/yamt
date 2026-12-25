import 'dart:async';
import 'dart:developer' show log;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/provider/network_connectivity.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/data/generic_food_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/cook_line_food.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_generic_rows.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_hit_order.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_rows.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_service.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_rules.dart';

part 'kochmodus_pick_search_controller.g.dart';

/// What the search of "Welches nimmst du?" found for the typed `query`: the
/// rows of the `plain` foods and of the `brands`, and the `hits` of the
/// latter; `failed` when it could not be asked.
typedef KochmodusPickSearch = ({
  String query,
  bool isSearching,
  bool failed,
  List<ProductSearchRow> plain,
  List<ProductSearchRow> brands,
  List<OffProductSearchResult> hits,
});

const _resultLimit = 20;
const _minQueryLength = 2;
const _debounce = Duration(milliseconds: 300);

// Only the type: the error can quote a food's name (GF14).
void _log(String what, Object error) =>
    log('$what: ${error.runtimeType}', name: 'KochmodusPickSearch');

KochmodusPickSearch _nothing(
  String query, {
  bool isSearching = false,
  bool failed = false,
}) => (
  query: query,
  isSearching: isSearching,
  failed: failed,
  plain: const [],
  brands: const [],
  hits: const [],
);

/// The search of "Welches nimmst du?" while the cook types, and whether a
/// tapped Vorrat food is still there.
@riverpod
class KochmodusPickSearchController extends _$KochmodusPickSearchController {
  Timer? _timer;
  int _request = 0;

  @override
  KochmodusPickSearch build() {
    ref.onDispose(() => _timer?.cancel());
    return _nothing('');
  }

  /// Searches [text] once the cook stops typing.
  void type(String text) {
    _timer?.cancel();
    final request = ++_request;
    final query = text.trim();
    if (query.length < _minQueryLength) {
      state = _nothing(query);
      return;
    }
    state = _nothing(query, isSearching: true);
    _timer = Timer(_debounce, () => unawaited(_search(query, request)));
  }

  /// Searches [text] at once, as after a scan, and returns the brand hits.
  Future<List<OffProductSearchResult>> searchNow(String text) async {
    _timer?.cancel();
    final query = text.trim();
    state = _nothing(query, isSearching: true);
    await _search(query, ++_request);
    return ref.mounted ? state.hits : const [];
  }

  Future<void> _search(String query, int request) async {
    final result = await ref
        .read(productSearchServiceProvider)
        .search(
          query: query,
          limit: _resultLimit,
          genericFoods: GenericFoodOrder.raw,
        );
    if (!ref.mounted || request != _request) return;
    if (result.hasFailed) {
      state = _nothing(query, failed: true);
      return;
    }
    final items = ref.read(inventoryItemsProvider).value ?? const [];
    final milliliterFoods = productSearchMilliliterFoods(items);
    final hits = productSearchOrderHits(
      result.results,
      query: query,
      milliliterFoods: milliliterFoods,
      generic: productSearchOrderFood(result.genericFoods),
    );
    state = (
      query: query,
      isSearching: false,
      failed: false,
      plain: productSearchGenericRows(result.genericFoods),
      brands: productSearchBrandRows(
        hits,
        query: query,
        milliliterFoods: milliliterFoods,
        genericFoods: result.genericFoods,
      ),
      hits: hits,
    );
  }

  /// Whether the Vorrat still holds the item [itemId] with something in it,
  /// read anew: the sheet may not have heard yet that it is gone. True when
  /// the Vorrat cannot be read, so that the page's own state decides.
  Future<bool> isStocked(String itemId) async {
    try {
      final items = await ref
          .read(inventoryItemRepositoryProvider)
          .readAllForChange();
      return items.any((item) => item.id == itemId && !item.isFullyConsumed);
    } on Object catch (error) {
      _log('Checking a picked food failed', error);
      return true;
    }
  }
}

/// The row of the plain food the list of the server knows for the line [text]
/// that asks for [noun] (`cookLineFoodReadings`), with its form in the name
/// ("Reis, roh"); `null` when it knows none, offline, or when it does not
/// answer: the sheet then shows no card.
@riverpod
Future<ProductSearchRow?> kochmodusPickPlainFood(
  Ref ref,
  String text,
  String noun,
) async {
  if (ref.watch(deviceOfflineProvider).value ?? false) return null;
  try {
    final food = await ref
        .watch(genericFoodRepositoryProvider)
        .loadFood(cookLineFoodReadings(text, noun: noun));
    if (food == null) return null;
    final note = food.note;
    final name = note == null ? food.name : '${food.name}, $note';
    return ProductSearchRow(
      id: 'generic_${food.id}',
      foodKey: productSearchGenericFoodKey(food.id, name),
      source: ProductSearchGenericSource(food),
      name: name,
      nutrition: food.nutrition,
      per100Ml: food.unit == InventoryAmountUnit.milliliter,
    );
  } on Object catch (error) {
    _log('Plain food lookup failed', error);
    return null;
  }
}
