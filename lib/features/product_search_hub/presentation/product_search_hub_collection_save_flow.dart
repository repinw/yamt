import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/inventory/presentation/'
    'inventory_collected_eat_flow.dart';
import 'package:yamt/features/inventory/presentation/'
    'inventory_manual_product_save_flow.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_manual_product_save_outcome.dart';
import 'package:yamt/features/product_search_hub/domain/collected_eat.dart';
import 'package:yamt/features/product_search_hub/domain/collected_food.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'collected_generic_food.dart';
import 'package:yamt/features/product_search_hub/domain/collected_stock.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'product_search_collection_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_collection_page.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_collect_page_flow.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Opens the list of the collected foods and saves when the cook taps save
/// there. Returns whether all of it was saved.
Future<bool> openProductSearchCollectionList({
  required BuildContext context,
  required ProductSearchHubRouteArgs args,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  if (container.read(productSearchCollectionControllerProvider).isSaving) {
    return false;
  }
  final save = await ProductSearchCollectionPage.open(context, args);
  return save &&
      context.mounted &&
      await saveProductSearchCollection(context: context, args: args);
}

/// Saves everything collected (K30, K37) without any question (S25). Returns
/// whether all of it was saved; otherwise a message says so and the rest
/// stays collected (K32).
Future<bool> saveProductSearchCollection({
  required BuildContext context,
  required ProductSearchHubRouteArgs args,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final l10n = AppLocalizations.of(context)!;
  final when = productSearchCollectionWhen(
    container.read(productSearchCollectionControllerProvider),
    args,
    container.read(clockProvider)(),
  );
  final saved = await container
      .read(productSearchCollectionControllerProvider.notifier)
      .save(
        (food) async =>
            context.mounted &&
            await _saveFood(context, container, l10n, args, food, when),
      );
  if (saved == false && context.mounted) {
    ScaffoldMessenger.of(context).showAppSnackBar(
      args.isDiary
          ? l10n.productSearchSaveDiaryFailed
          : l10n.productSearchSaveStockFailed,
      tone: AppSnackBarTone.error,
    );
  }
  return saved ?? false;
}

/// Saves one food the way a single pick of it is saved.
Future<bool> _saveFood(
  BuildContext context,
  ProviderContainer container,
  AppLocalizations l10n,
  ProductSearchHubRouteArgs args,
  CollectedFood food,
  ({DateTime loggedAt, MealType mealType}) when,
) async {
  final source = food.source;
  if (!args.isDiary) {
    if (source is! CollectedNewFood) {
      throw StateError('The Vorrat takes only new foods: ${food.key}.');
    }
    final outcome = await saveManualProductResultToInventory(
      context: context,
      container: container,
      l10n: l10n,
      result: collectedResultToSave(source.result, food.amount),
      adjustItem: (item) => collectedVorratItem(item, food.amount),
      asksForBarcode: false,
    );
    return outcome.status == InventoryManualProductSaveStatus.saved;
  }

  switch (collectedEat(food, when: when)) {
    case CollectedPackEat(:final pack, :final request):
      return await eatCollectedStock(
        container: container,
        pack: pack,
        request: request,
      );
    case CollectedProductEat(:final result, :final request, :final unit):
      return await eatCollectedProduct(
        context: context,
        container: container,
        l10n: l10n,
        result: result,
        request: request,
        unit: unit,
      );
  }
}
