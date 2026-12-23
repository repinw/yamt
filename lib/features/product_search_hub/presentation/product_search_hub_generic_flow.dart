import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'collected_food_builders.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'collected_generic_food.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_hub_mode.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'product_search_collection_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_editor_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_amount_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Collects the plain [food] of [row] with what the plus takes of it: the
/// amount typed with it (K62), else in the diary its smallest portion (K23),
/// in the Vorrat one piece, or the amount the cook types for a food without
/// pieces (K33, K36). Closing that question collects nothing.
Future<void> collectProductSearchGenericRow({
  required BuildContext context,
  required ProductSearchHubRouteArgs args,
  required ProductSearchRow row,
  required GenericFood food,
}) async {
  final collection = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(productSearchCollectionControllerProvider.notifier);
  final baseItem = buildProductSearchHubDraftItem(
    l10n: AppLocalizations.of(context)!,
    sourceItem: args.item,
  );
  final amount =
      row.typedTake?.amount ??
      (args.isDiary
          ? collectedGenericPortion(food)
          : await _vorratAmount(context, food, row.name!));
  if (amount == null || !context.mounted) return;
  collection.collect(
    collectedNewFood(
      row.foodKey,
      collectedGenericResult(
        baseItem: baseItem,
        food: food,
        name: row.name!,
        amount: amount,
        action: args.initialManualProductAction,
      ),
      amount,
    ),
  );
}

/// The product that a tap on the row [name] of the plain [food] picks. Its
/// amount is where the page of the way in starts: the [typed] amount (K62),
/// else the smallest portion for the diary and a meal, what the plus takes for
/// the Vorrat, and for "Produkt wechseln" what one pack of the replaced food
/// holds. A receipt line ignores the amount. Null when the cook closes the
/// question for it.
Future<InventoryReceiptManualProductResult?> productSearchGenericPick({
  required BuildContext context,
  required ProductSearchHubRouteArgs args,
  required GenericFood food,
  required String name,
  CollectedMeasure? typed,
}) async {
  final baseItem = buildProductSearchHubDraftItem(
    l10n: AppLocalizations.of(context)!,
    sourceItem: args.item,
  );
  final amount = typed ?? await _startAmount(context, args, food, name);
  if (amount == null) return null;
  return collectedGenericResult(
    baseItem: baseItem,
    food: food,
    name: name,
    amount: amount,
    action: args.initialManualProductAction,
  );
}

Future<CollectedAmount?> _startAmount(
  BuildContext context,
  ProductSearchHubRouteArgs args,
  GenericFood food,
  String name,
) async {
  switch (args.mode) {
    case ProductSearchHubMode.diary || ProductSearchHubMode.mealFood:
      return collectedGenericPortion(food);
    case ProductSearchHubMode.inventory:
      return await _vorratAmount(context, food, name);
    case ProductSearchHubMode.selection:
      return await _replacementAmount(context, args, food, name);
  }
}

Future<CollectedAmount?> _vorratAmount(
  BuildContext context,
  GenericFood food,
  String name,
) async =>
    collectedGenericPiece(food) ??
    await showProductSearchAskSheet(context, food: name, unit: food.unit);

// "Produkt wechseln" makes the amount the stock, so it never takes a portion
// for a Vorrat item that names no amount: the cook says it.
Future<CollectedAmount?> _replacementAmount(
  BuildContext context,
  ProductSearchHubRouteArgs args,
  GenericFood food,
  String name,
) async {
  final replaced = args.item;
  if (replaced == null) return collectedGenericPortion(food);
  final amount = genericReplacementAmount(replaced, food);
  if (amount != null) return amount;
  final vorrat = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(inventoryItemsProvider).value;
  // A Vorrat that cannot be read may hold it, so the cook says how much
  // (S58). A receipt line takes no amount.
  if (vorrat == null && !args.isReceiptLine) {
    return await showProductSearchAskSheet(
      context,
      food: name,
      unit: food.unit,
    );
  }
  final isStocked = vorrat?.any((item) => item.id == replaced.id) ?? false;
  return isStocked
      ? await _vorratAmount(context, food, name)
      : collectedGenericPortion(food);
}
