import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/diary_day_status.dart';
import 'package:yamt/features/calories/presentation/widgets/logged_entry_snack_bar.dart';
import 'package:yamt/features/inventory/presentation/'
    'inventory_collected_eat_flow.dart';
import 'package:yamt/features/inventory/presentation/'
    'inventory_item_eat_flow.dart';
import 'package:yamt/features/inventory/presentation/'
    'inventory_manual_product_save_flow.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_manual_product_save_outcome.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_l10n.dart';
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
    'product_search_hub_collect_page_flow.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Whether the collected foods go to a later day, where saving them plans
/// them (K53).
bool productSearchCollectionPlans(
  ProductSearchCollection collection,
  ProductSearchHubRouteArgs args,
  DateTime now,
) =>
    args.isDiary &&
    DiaryDayStatus.of(
      day: productSearchCollectionWhen(collection, args, now).loggedAt,
      today: now,
    ).isFuture;

/// Saves everything collected (K30, K37) without any question (S25). Returns
/// whether all of it was saved; otherwise a message says so and the rest
/// stays collected (K32).
///
/// In the diary the foods are planned instead with [asPlan], on [planDays]
/// when the cook picked some, and for a later day (K53). A message with one
/// undo then names the plans.
Future<bool> saveProductSearchCollection({
  required BuildContext context,
  required ProductSearchHubRouteArgs args,
  bool asPlan = false,
  List<DateTime> planDays = const [],
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final l10n = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
  final now = container.read(clockProvider)();
  final collection = container.read(productSearchCollectionControllerProvider);
  final chosen = productSearchCollectionWhen(collection, args, now);
  final plans = asPlan || productSearchCollectionPlans(collection, args, now);
  // As on the eat page: the picked days, and no plan before today.
  final isPast = dateOnly(chosen.loggedAt).isBefore(dateOnly(now));
  final day = planDays.firstOrNull ?? (asPlan && isPast ? now : null);
  final when = (
    loggedAt: day == null ? chosen.loggedAt : loggedAtOnDay(day, now: now),
    mealType: chosen.mealType,
  );
  final planned = <CalorieEntry>[];
  final names = <String>[];
  final saved = await container
      .read(productSearchCollectionControllerProvider.notifier)
      .save((food) async {
        if (!context.mounted) return false;
        final entries = await _saveFood(
          context: context,
          container: container,
          l10n: l10n,
          args: args,
          food: food,
          when: when,
          asPlan: plans,
          planDays: planDays,
        );
        if (entries == null) return false;
        planned.addAll(entries);
        names.add(food.name);
        return true;
      }, asPlan: plans);
  if (saved == false) {
    messenger.showAppSnackBar(
      plans
          ? l10n.productSearchPlanFailed
          : args.isDiary
          ? l10n.productSearchSaveDiaryFailed
          : l10n.productSearchSaveStockFailed,
      tone: AppSnackBarTone.error,
    );
  } else if (saved == true && planned.isNotEmpty) {
    messenger.showAppSnackBar(
      _plannedMessage(l10n, names: names, plans: planned, today: now),
      picture: names.length == 1 ? calorieEntryPicture(planned.first) : null,
      onUndo: () =>
          InventoryItemEatFlow.undoPlans(container: container, plans: planned),
    );
  }
  return saved ?? false;
}

/// "Apfel für heute geplant" for one food, else how many foods.
String _plannedMessage(
  AppLocalizations l10n, {
  required List<String> names,
  required List<CalorieEntry> plans,
  required DateTime today,
}) {
  final days = {for (final plan in plans) dateOnly(plan.loggedAt)}.toList();
  if (names.length == 1) {
    return plansSavedMessage(
      l10n,
      name: names.single,
      days: days,
      today: today,
    );
  }
  return days.length == 1
      ? l10n.productSearchPlanDaySaved(
          names.length,
          planDayLabel(l10n, day: days.single, today: today),
        )
      : l10n.productSearchPlanDaysSaved(names.length, days.length);
}

/// Saves one food the way a single pick of it is saved. Returns the saved
/// plans, none when it was not planned, or null when it was not saved.
Future<List<CalorieEntry>?> _saveFood({
  required BuildContext context,
  required ProviderContainer container,
  required AppLocalizations l10n,
  required ProductSearchHubRouteArgs args,
  required CollectedFood food,
  required ({DateTime loggedAt, MealType mealType}) when,
  required bool asPlan,
  required List<DateTime> planDays,
}) async {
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
    return outcome.status == InventoryManualProductSaveStatus.saved
        ? const []
        : null;
  }

  switch (collectedEat(food, when: when, asPlan: asPlan, planDays: planDays)) {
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
