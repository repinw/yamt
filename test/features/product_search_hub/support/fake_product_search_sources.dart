import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';

/// Open Food Facts search that answers every query with [results] after a
/// real async gap, or throws while [fails] is set.
class FakeOffProductSearchRepository implements OffProductSearchRepository {
  /// Creates the fake.
  new({
    this.results = const <OffProductSearchResult>[],
    this.barcodeResults = const <OffProductSearchResult>[],
    this.fails = false,
    this.barcodeFails = false,
    this.genericFoods = const <GenericFoodOrder, List<GenericFood>>{},
    this.genericPerWord = false,
  });

  /// Whether the plain foods are filtered by the typed word: only foods whose
  /// name contains the query come back ("Brot" gives Brot and Toastbrot). Off,
  /// every query gets the whole list.
  final bool genericPerWord;

  /// The plain foods the server answers, per order asked for (#967). An
  /// order without an entry answers none.
  final Map<GenericFoodOrder, List<GenericFood>> genericFoods;

  /// The order of every search that asked for plain foods, in order.
  final askedOrders = <GenericFoodOrder>[];

  /// Whether the barcode endpoint throws, like a server that answers with an
  /// error.
  final bool barcodeFails;

  /// The answer to every search.
  final List<OffProductSearchResult> results;

  /// The answer of the barcode endpoint, which answers even while [fails]
  /// is set.
  final List<OffProductSearchResult> barcodeResults;

  /// Whether every search throws, like a server that cannot be reached.
  bool fails;

  /// The queries of the searches, in order.
  final searchedQueries = <String>[];

  @override
  Future<List<OffProductSearchResult>> search({
    required String query,
    String? store,
    String? brand,
    String? weight,
    int limit = 15,
    bool isReceiptLine = false,
    String? readableName,
  }) async {
    searchedQueries.add(query);
    await Future<void>.delayed(Duration.zero);
    if (fails) throw StateError('off search failed');
    return results;
  }

  @override
  Future<
    ({List<OffProductSearchResult> products, List<GenericFood> genericFoods})
  >
  searchWithGenericFoods({
    required String query,
    required GenericFoodOrder order,
    String? store,
    String? brand,
    String? weight,
    int limit = 15,
  }) async {
    askedOrders.add(order);
    final products = await search(
      query: query,
      store: store,
      brand: brand,
      weight: weight,
      limit: limit,
    );
    return (
      products: products,
      genericFoods: [
        for (final food in genericFoods[order] ?? const <GenericFood>[])
          if (!genericPerWord ||
              food.name.toLowerCase().contains(query.trim().toLowerCase()))
            food,
      ],
    );
  }

  @override
  Future<List<OffProductSearchResult>> lookupCandidatesByBarcode({
    required String barcode,
  }) async {
    await Future<void>.delayed(Duration.zero);
    if (barcodeFails) throw StateError('off barcode lookup failed');
    return barcodeResults;
  }
}

/// Shared catalog that answers every search with [results], in the order
/// Firestore would return them, after a real async gap, or throws while
/// [fails] is set. It records the items written to it.
class FakeGlobalFoodItemRepository implements GlobalFoodItemRepository {
  /// Creates the fake.
  new({this.results = const <GlobalFoodItem>[], this.fails = false});

  /// The answer to every search.
  final List<GlobalFoodItem> results;

  /// Whether every search throws, like a Firestore that cannot be reached.
  bool fails;

  /// How many searches ran.
  int searchCount = 0;

  /// The items written with [appendAll].
  final appendedItems = <GlobalFoodItem>[];

  @override
  Future<List<GlobalFoodItem>> searchCandidates({
    String? normalizedName,
    String? normalizedStoreName,
    String? barcode,
    String? foodFingerprint,
    List<String> searchTokens = const <String>[],
    int limit = 20,
  }) async {
    searchCount++;
    await Future<void>.delayed(Duration.zero);
    if (fails) throw StateError('catalog search failed');
    return results;
  }

  @override
  Future<bool> appendAll(List<GlobalFoodItem> items) async {
    await Future<void>.delayed(Duration.zero);
    appendedItems.addAll(items);
    return true;
  }
}

/// A catalog item as Firestore stores it, created by [createdBy].
GlobalFoodItem catalogFood({
  required String id,
  required String name,
  String? barcode,
  String? createdBy,
}) {
  return GlobalFoodItem.fromJson(<String, dynamic>{
    ...GlobalFoodItem.create(
      id: id,
      name: name,
      barcode: barcode,
      now: DateTime.utc(2026, 10),
    ).toJson(),
    'created_by_uid': ?createdBy,
  });
}
