import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/router/fade_page_route.dart';
import 'package:yamt/features/inventory/application/inventory_serving_suggestion_service.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/domain/inventory_prepared_meal_eat_request.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_item_eat_sheet_result.dart';
import 'package:yamt/features/inventory/presentation/models/prepared_meal_actions.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/inventory_item_eat_sheet_body.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/prepared_meal_eat_sheet_body.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Opens the eat sheet for [item] and returns the entered request.
Future<InventoryItemEatRequest?> showInventoryItemEatSheet({
  required BuildContext context,
  required InventoryItem item,
  num? initialInventoryAmount,
  DateTime? initialLoggedAt,
  MealType? initialMealType,
  bool plansOnly = false,
  bool collects = false,
}) async {
  final result = await showInventoryItemEatSheetResult(
    context: context,
    item: item,
    initialInventoryAmount: initialInventoryAmount,
    initialLoggedAt: initialLoggedAt,
    initialMealType: initialMealType,
    plansOnly: plansOnly,
    collects: collects,
  );
  return result?.request;
}

/// Opens the eat sheet for [item] and also returns the chosen intent.
Future<InventoryItemEatSheetResult?> showInventoryItemEatSheetResult({
  required BuildContext context,
  required InventoryItem item,
  num? initialInventoryAmount,
  DateTime? initialLoggedAt,
  MealType? initialMealType,
  bool hasOpenStock = false,
  bool plansOnly = false,
  bool collects = false,
}) {
  return pushEatPage(
    context,
    item,
    _sheetRoute<InventoryItemEatSheetResult>(
      InventoryItemEatSheetBody(
        item: item,
        confirmIntent: InventoryItemEatSheetIntent.logOnly,
        plansOnly: plansOnly,
        collects: collects,
        initialInventoryAmount: initialInventoryAmount,
        initialLoggedAt: initialLoggedAt,
        initialMealType: initialMealType,
        hasOpenStock: hasOpenStock,
        offersPlanDays: true,
      ),
    ),
  );
}

/// Pushes [route], the eat page of [item], on the root navigator once what is
/// known of the food is read, so the page starts right from its first frame
/// (K122). Returns what the page pops with.
Future<T?> pushEatPage<T>(
  BuildContext context,
  InventoryItem item,
  Route<T> route,
) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final caller = ModalRoute.of(context);
  // Held while the page is open, so the page finds what was read.
  final learned = ProviderScope.containerOf(
    context,
    listen: false,
  ).listen(itemServingSuggestionsProvider(item).future, (_, _) {});
  // Takes the taps while reading, so that a second one opens no second page.
  final shield = OverlayEntry(
    builder: (_) => const AbsorbPointer(child: SizedBox.expand()),
  );
  navigator.overlay!.insert(shield);
  try {
    try {
      await learned.read();
    } finally {
      shield
        ..remove()
        ..dispose();
    }
    // No eat page opens after its caller is gone. A page that was left is
    // still mounted while it slides away, but its route is no longer active.
    if (!context.mounted || !navigator.mounted) return null;
    if (!(caller?.isActive ?? true)) return null;
    return await navigator.push<T>(route);
  } finally {
    learned.close();
  }
}

/// Opens the eat sheet for [meal] and returns the entered request.
Future<InventoryPreparedMealEatRequest?> showPreparedMealEatSheet(
  BuildContext context,
  PreparedMeal meal, {
  DateTime? initialLoggedAt,
  MealType? initialMealType,
  PreparedMealActions? actions,
}) {
  return Navigator.of(context, rootNavigator: true).push(
    _sheetRoute<InventoryPreparedMealEatRequest>(
      PreparedMealEatSheetBody(
        meal: meal,
        localeName: AppLocalizations.of(context)!.localeName,
        initialLoggedAt: initialLoggedAt,
        initialMealType: initialMealType,
        actions: actions,
      ),
    ),
  );
}

Route<T> _sheetRoute<T>(Widget body) => FadePageRoute<T>(builder: (_) => body);
