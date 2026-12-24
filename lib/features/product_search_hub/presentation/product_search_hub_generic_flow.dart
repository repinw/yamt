import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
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
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_replace_question.dart';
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
      row.typedTake ??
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

/// The product that a tap on [row], a row of the plain [food], picks. Its
/// amount is where the page of the way in starts: the [typed] amount (K62),
/// else the smallest portion for the diary and a meal and what the plus takes
/// for the Vorrat. A receipt line ignores the amount. "Produkt ersetzen" takes
/// what one pack of the replaced food holds, and its sheet asks first (K72).
/// Null when the cook closes that question or the one for the amount.
Future<InventoryReceiptManualProductResult?> productSearchGenericPick({
  required BuildContext context,
  required ProductSearchHubRouteArgs args,
  required ProductSearchRow row,
  required GenericFood food,
  CollectedMeasure? typed,
}) async {
  final name = row.name!;
  final baseItem = buildProductSearchHubDraftItem(
    l10n: AppLocalizations.of(context)!,
    sourceItem: args.item,
  );
  final amount = typed ?? await _startAmount(context, args, food, row);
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
  ProductSearchRow row,
) async {
  switch (args.mode) {
    case ProductSearchHubMode.diary || ProductSearchHubMode.mealFood:
      return collectedGenericPortion(food);
    case ProductSearchHubMode.inventory:
      return await _vorratAmount(context, food, row.name!);
    case ProductSearchHubMode.selection:
      return await _replacementAmount(context, args, food, row);
  }
}

Future<CollectedAmount?> _vorratAmount(
  BuildContext context,
  GenericFood food,
  String name,
) async =>
    collectedGenericPiece(food) ??
    await showProductSearchAskSheet(context, food: name, unit: food.unit);

Future<CollectedAmount?> _replacementAmount(
  BuildContext context,
  ProductSearchHubRouteArgs args,
  GenericFood food,
  ProductSearchRow row,
) async {
  // Read once, so the sentence of the question and the result agree.
  final known = productSearchReplacementAmount(
    args: args,
    food: food,
    vorrat: ProviderScope.containerOf(
      context,
      listen: false,
    ).read(inventoryItemsProvider),
  );
  // In the sheet only "Ersetzen" of the question replaces (K72).
  if (args.item case final replaced? when args.opensAsSheet) {
    final confirmed = await showProductSearchReplaceQuestion(
      context,
      replaced: replaced,
      row: row,
      food: food,
      amount: known,
    );
    if (!confirmed || !context.mounted) return null;
  }
  return known ??
      await showProductSearchAskSheet(
        context,
        food: row.name!,
        unit: food.unit,
      );
}

/// What "Produkt ersetzen" takes of the plain [food] without asking, with the
/// foods of the [vorrat]: what one pack of the replaced food holds, else its
/// smallest portion where there is no stock to keep. Null when the cook says
/// it, as the amount becomes the stock: never a portion or a piece (S58, K73).
/// A receipt line takes no amount.
CollectedAmount? productSearchReplacementAmount({
  required ProductSearchHubRouteArgs args,
  required GenericFood food,
  required AsyncValue<List<InventoryItem>> vorrat,
}) {
  final replaced = args.item;
  if (replaced == null) return collectedGenericPortion(food);
  // "Produkt ersetzen" takes no amount while the Vorrat cannot be read (S58).
  if (vorrat.hasError && !vorrat.hasValue && args.replacesProduct) return null;
  final amount = genericReplacementAmount(replaced, food);
  if (amount != null) return amount;
  // A Vorrat that cannot be read may hold it.
  final isStocked =
      vorrat.value?.any((item) => item.id == replaced.id) ??
      !args.isReceiptLine;
  return isStocked ? null : collectedGenericPortion(food);
}
