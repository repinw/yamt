import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_manual_product_search_request.dart';
import 'package:yamt/features/inventory/presentation/models/recipe_food_pick.dart';
import 'package:yamt/features/product_search_hub/domain/product_search_hub_mode.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Optional action to start immediately after the search opens.
enum ProductSearchHubInitialIntent {
  /// Open the search without the keyboard.
  launcher,

  /// Open the search, with the keyboard where
  /// [ProductSearchHubRouteArgs.autofocusSearchField] asks for it.
  search,

  /// Open AI product creation.
  ai,

  /// Open barcode scanner.
  barcode,

  /// Open the editor for an own product.
  create,
}

/// Route args for product search hub.
class ProductSearchHubRouteArgs {
  /// Creates route args.
  const new({
    this.mode = ProductSearchHubMode.inventory,
    this.initialIntent = ProductSearchHubInitialIntent.launcher,
    this.item,
    this.initialQuery,
    this.includeStoreInSearch = true,
    this.includeWeightInSearch = true,
    this.preselectedMealType,
    this.preselectedLoggedAt,
    this.autofocusSearchField = false,
    this.offersEatInstead = false,
    this.reestimates = false,
    this.replacesPlainFood = false,
    this.replacesProduct = false,
    this.ingredient,
    this.pieceWeight,
    this.pieceWeightEstimated = false,
    this.ingredientUnit,
    this.ingredientNeed,
    this.takesFromStock = false,
    this.heldItemIds = const {},
    this.mealFoodOrder = GenericFoodOrder.eaten,
  });

  /// Inventory add route args.
  const new inventory({
    ProductSearchHubInitialIntent initialIntent =
        ProductSearchHubInitialIntent.launcher,
    InventoryItem? item,
    String? initialQuery,
    bool includeStoreInSearch = true,
    bool includeWeightInSearch = true,
    bool autofocusSearchField = false,
    bool offersEatInstead = false,
  }) : this(
         mode: ProductSearchHubMode.inventory,
         initialIntent: initialIntent,
         item: item,
         initialQuery: initialQuery,
         includeStoreInSearch: includeStoreInSearch,
         includeWeightInSearch: includeWeightInSearch,
         autofocusSearchField: autofocusSearchField,
         offersEatInstead: offersEatInstead,
       );

  /// Diary eat route args.
  const new diary({
    ProductSearchHubInitialIntent initialIntent =
        ProductSearchHubInitialIntent.launcher,
    InventoryItem? item,
    String? initialQuery,
    bool includeStoreInSearch = true,
    bool includeWeightInSearch = true,
    MealType? preselectedMealType,
    DateTime? preselectedLoggedAt,
    bool autofocusSearchField = false,
  }) : this(
         mode: ProductSearchHubMode.diary,
         initialIntent: initialIntent,
         item: item,
         initialQuery: initialQuery,
         includeStoreInSearch: includeStoreInSearch,
         includeWeightInSearch: includeWeightInSearch,
         preselectedMealType: preselectedMealType,
         preselectedLoggedAt: preselectedLoggedAt,
         autofocusSearchField: autofocusSearchField,
       );

  /// Selection route args.
  const new selection({
    required InventoryItem item,
    ProductSearchHubInitialIntent initialIntent =
        ProductSearchHubInitialIntent.launcher,
    String? initialQuery,
    bool includeStoreInSearch = true,
    bool includeWeightInSearch = true,
    bool autofocusSearchField = false,
    bool reestimates = false,
    bool replacesPlainFood = false,
    bool replacesProduct = false,
  }) : this(
         mode: ProductSearchHubMode.selection,
         initialIntent: initialIntent,
         item: item,
         initialQuery: initialQuery,
         includeStoreInSearch: includeStoreInSearch,
         includeWeightInSearch: includeWeightInSearch,
         autofocusSearchField: autofocusSearchField,
         reestimates: reestimates,
         replacesPlainFood: replacesPlainFood,
         replacesProduct: replacesProduct,
       );

  /// Launch mode.
  final ProductSearchHubMode mode;

  /// Initial action.
  final ProductSearchHubInitialIntent initialIntent;

  /// Optional base item used when hub replaces old product-search routes.
  final InventoryItem? item;

  /// Optional initial search query text or scanned barcode.
  final String? initialQuery;

  /// Whether store should be sent to product search.
  final bool includeStoreInSearch;

  /// Whether weight should be sent to product search.
  final bool includeWeightInSearch;

  /// Preselected diary meal type.
  final MealType? preselectedMealType;

  /// Preselected diary logged-at date.
  final DateTime? preselectedLoggedAt;

  /// Whether the search intent opens the keyboard. The search starts with the
  /// keyboard closed; a tap on the field opens it.
  final bool autofocusSearchField;

  /// Whether the Vorrat page after a pick also offers to eat or plan the
  /// food instead. Only the Vorrat's own add sheet sets it; a hub that picks
  /// an ingredient, such as the cooking flow's, must not eat it.
  final bool offersEatInstead;

  /// Whether the AI page estimates [item], an AI food, again: it starts
  /// from its photos and description and takes over the result (#763).
  final bool reestimates;

  /// Whether the picked or typed product replaces a plain food, whose serving
  /// [item] still has (`InventoryManualProductSearchRequest`).
  final bool replacesPlainFood;

  /// Whether the pick takes the place of the product of [item], a food of the
  /// Vorrat ("Produkt wechseln").
  final bool replacesProduct;

  /// The recipe ingredient a meal food is for, such as "250 g Mehl": the hub
  /// then asks which food it is ([isRecipe]).
  final String? ingredient;

  /// The grams or ml of one piece of [ingredient]; a food in pieces without a
  /// piece weight starts with it.
  final int? pieceWeight;

  /// Whether [pieceWeight] is only what the AI estimated for the line, not a
  /// weight the recipe gives or the cook typed: a plain food's counted piece
  /// then goes before it.
  final bool pieceWeightEstimated;

  /// The unit [ingredient] is measured in; null for a line without one,
  /// such as "Salz".
  final InventoryAmountUnit? ingredientUnit;

  /// What [ingredient] needs, in [ingredientUnit], when the caller knows it.
  final int? ingredientNeed;

  /// Whether the caller also takes a food that is already in the Vorrat:
  /// the search then finds the Vorrat's foods too and offers the whole
  /// Vorrat.
  final bool takesFromStock;

  /// The Vorrat items that have nothing left for [ingredient]: other cook
  /// runs or other lines hold all their stock. The pick neither offers them
  /// nor takes a scanned pack of them; such a product goes in as a new pack.
  final Set<String> heldItemIds;

  /// The order of the plain foods for a meal food without a recipe line; the
  /// caller of the food pick decides it (GF12).
  final GenericFoodOrder mealFoodOrder;

  /// Whether the hub finds a food for the recipe line [ingredient]: it asks
  /// which food it is, scanning first, and returns a [RecipeFoodPick].
  bool get isRecipe =>
      mode == ProductSearchHubMode.mealFood && ingredient != null;

  /// Whether the pick is for a receipt line, which has its text; "Produkt
  /// wechseln" takes the place of a food of the Vorrat instead (S57).
  bool get isReceiptLine =>
      mode == ProductSearchHubMode.selection &&
      !replacesProduct &&
      item?.ocrName != null;

  /// Whether the hub is running in diary mode.
  bool get isDiary => mode == ProductSearchHubMode.diary;

  /// Whether a picked food opens the Vorrat page or the eat page before the
  /// editor: in the Vorrat and for a meal.
  bool get opensItemPageFirst =>
      mode == ProductSearchHubMode.inventory ||
      mode == ProductSearchHubMode.mealFood;

  /// Default action to preselect in the manual product editor.
  InventoryReceiptManualProductAction get initialManualProductAction =>
      switch (mode) {
        ProductSearchHubMode.inventory =>
          InventoryReceiptManualProductAction.addToInventory,
        ProductSearchHubMode.selection || ProductSearchHubMode.mealFood =>
          InventoryReceiptManualProductAction.addToInventory,
        ProductSearchHubMode.diary =>
          InventoryReceiptManualProductAction.eatNow,
      };

  /// The same way in while foods are collected: without the offer to eat a
  /// food instead of putting it into the Vorrat, as every food joins them,
  /// and with the day and meal they go to (S73).
  ProductSearchHubRouteArgs forCollecting({
    required DateTime loggedAt,
    required MealType mealType,
  }) => ProductSearchHubRouteArgs(
    mode: mode,
    initialIntent: initialIntent,
    item: item,
    initialQuery: initialQuery,
    includeStoreInSearch: includeStoreInSearch,
    includeWeightInSearch: includeWeightInSearch,
    preselectedMealType: mealType,
    preselectedLoggedAt: loggedAt,
    autofocusSearchField: autofocusSearchField,
  );

  /// Whether the rows have a plus that collects (K28): in the diary and the
  /// Vorrat. Elsewhere the cook looks for exactly one food.
  bool get offersPlus =>
      mode == ProductSearchHubMode.diary ||
      mode == ProductSearchHubMode.inventory;

  /// The order of the plain foods the search asks for (K14, #967): as eaten
  /// for the diary, [mealFoodOrder] for a meal, as bought everywhere else.
  GenericFoodOrder get genericFoodOrder => switch (mode) {
    ProductSearchHubMode.diary => GenericFoodOrder.eaten,
    ProductSearchHubMode.mealFood when !isRecipe => mealFoodOrder,
    ProductSearchHubMode.mealFood ||
    ProductSearchHubMode.inventory ||
    ProductSearchHubMode.selection => GenericFoodOrder.raw,
  };

  /// The hint of the empty search field, which names the way in (K9).
  String searchHint(AppLocalizations l10n) {
    if (isRecipe) return l10n.productSearchHintRecipe;
    final line = (item?.ocrName ?? item?.name ?? '').trim();
    return switch (mode) {
      ProductSearchHubMode.inventory => l10n.productSearchHintInventory,
      ProductSearchHubMode.diary => l10n.productSearchHintEat,
      ProductSearchHubMode.mealFood => l10n.productSearchHintCombine,
      // A new line without a name has nothing to ask about.
      ProductSearchHubMode.selection when line.isEmpty =>
        l10n.productSearchHubSearchHint,
      ProductSearchHubMode.selection =>
        isReceiptLine
            ? l10n.productSearchHintReceiptLine(line)
            : l10n.productSearchHintReplace,
    };
  }
}

/// Resolves route args from go_router extra.
ProductSearchHubRouteArgs resolveProductSearchHubRouteArgs(Object? extra) {
  if (extra is ProductSearchHubRouteArgs) {
    return extra;
  }
  if (extra is InventoryManualProductSearchRequest) {
    return ProductSearchHubRouteArgs.selection(
      item: extra.item,
      initialIntent: extra.startsWithAi
          ? ProductSearchHubInitialIntent.ai
          : ProductSearchHubInitialIntent.launcher,
      reestimates: extra.startsWithAi,
      replacesPlainFood: extra.replacesPlainFood,
      replacesProduct: true,
      includeStoreInSearch: extra.includeStoreInSearch,
      includeWeightInSearch: extra.includeWeightInSearch,
    );
  }
  if (extra is ProductSearchHubMode) {
    return ProductSearchHubRouteArgs(mode: extra);
  }
  return const ProductSearchHubRouteArgs.inventory();
}
