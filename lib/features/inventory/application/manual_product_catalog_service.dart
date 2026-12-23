import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/inventory/data/'
    'global_barcode_candidate_repository.dart';
import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/global_food_item_patch.dart';

part 'manual_product_catalog_service.g.dart';

/// The manual product catalog service provider.
@riverpod
ManualProductCatalogService manualProductCatalogService(Ref ref) =>
    ManualProductCatalogService(
      globalFoods: ref.watch(globalFoodItemRepositoryProvider),
      barcodeCandidates: ref.watch(globalBarcodeCandidateRepositoryProvider),
    );

/// The catalog products that "Erstellen" wrote in this app run (#940).
@Riverpod(keepAlive: true)
CreatedCatalogProducts createdCatalogProducts(Ref ref) =>
    CreatedCatalogProducts();

/// What "Erstellen" wrote to the shared catalog, so that entering such a food
/// writes no second entry (#940). A food is known by its barcode, name and
/// brand.
class CreatedCatalogProducts {
  final _byFood =
      <
        (String?, String, String),
        ({GlobalFoodItem product, Future<bool> written})
      >{};

  /// Remembers [product]; [written] says whether the catalog took it.
  void remember(GlobalFoodItem product, Future<bool> written) =>
      _byFood[_foodOf(product)] = (product: product, written: written);

  /// The id under which "Erstellen" wrote the food of [product], or null.
  String? idOf(GlobalFoodItem product) => _byFood[_foodOf(product)]?.product.id;

  /// Whether the catalog holds all of [product] from "Erstellen", so writing
  /// it again would change nothing: the catalog only fills missing values.
  Future<bool> holds(GlobalFoodItem product) async {
    final created = _byFood[_foodOf(product)];
    if (created == null || created.product.id != product.id) return false;
    GlobalFoodItem filledWith(GlobalFoodItem patch) => mergeGlobalFoodItemPatch(
      currentItem: created.product,
      patchItem: patch,
      updatedAt: created.product.updatedAt,
    );
    // Merged with itself too, as the merge turns an empty brand into none.
    return filledWith(product) == filledWith(created.product) &&
        await created.written;
  }

  static (String?, String, String) _foodOf(GlobalFoodItem product) => (
    product.normalizedBarcode,
    normalizeGlobalFoodText(product.name),
    normalizeGlobalFoodText(product.brand ?? ''),
  );
}

/// Shares a manually saved product with other users.
class ManualProductCatalogService {
  /// Creates the service.
  const new({required this._globalFoods, required this._barcodeCandidates});

  final GlobalFoodItemRepository _globalFoods;
  final GlobalBarcodeCandidateRepository _barcodeCandidates;

  /// Writes [product] to the shared catalog when [append] is set, then
  /// records [barcode] for it.
  ///
  /// Throws when either write fails. The caller then keeps the product
  /// private: without a catalog document it gets no catalog id (#806).
  Future<void> share({
    required GlobalFoodItem product,
    required bool append,
    required String? barcode,
    required DateTime selectedAt,
  }) async {
    if (append && !await _globalFoods.appendAll([product])) {
      throw StateError('The catalog did not save ${product.id}.');
    }
    if (barcode != null) {
      await _barcodeCandidates.recordSelection(
        barcode: barcode,
        globalFoodItem: product,
        selectedAt: selectedAt,
      );
    }
  }
}
