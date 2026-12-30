import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/domain/eat_selection.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'inventory_items_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_completion_flow.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../calories/support/fake_planned_entry_repository.dart';
import '../../product_search_hub/support/fake_product_search_sources.dart';
import 'plan_days_support.dart';

class _MockFirebaseAuth extends Mock implements FirebaseAuth;

class _MockUser extends Mock implements User;

class _Stock extends InventoryItemsController {
  @override
  Future<List<InventoryItem>> build() async {
    super.build();
    return const <InventoryItem>[];
  }

  @override
  Future<bool> addItem(InventoryItem item) async => true;
}

/// What the completion flow of the search hub did.
class SearchPlanRun {
  const new(this.plans);

  /// The plans that were saved.
  final FakePlannedEntryRepository plans;
}

InventoryItem _food(
  String name, {
  required bool aiEstimated,
  int grams = 500,
}) => InventoryItem.create(
  id: 'search-item',
  name: name,
  entryDate: DateTime.utc(2026, 12, 12),
  storeName: 'Manual',
  quantity: 1,
  barcode: '4006381333931',
  weight: '$grams g',
  initialAmount: grams,
  currentAmount: grams,
  amountUnit: InventoryAmountUnit.gram,
  nutrition: const GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.verified,
    per100Kcal: 52,
    per100Protein: 1,
    per100Carbs: 12,
    per100Fat: 1,
  ),
).copyWith(aiEstimated: aiEstimated);

Future<SearchPlanRun> _run(
  WidgetTester tester, {
  required InventoryReceiptManualProductResult result,
  required DateTime now,
}) async {
  final auth = _MockFirebaseAuth();
  final user = _MockUser();
  when(() => user.uid).thenReturn('user-1');
  when(() => auth.currentUser).thenReturn(user);
  final plans = FakePlannedEntryRepository();
  final container = ProviderContainer(
    overrides: [
      firebaseAuthProvider.overrideWithValue(auth),
      inventoryItemsControllerProvider.overrideWith(_Stock.new),
      plannedEntryRepositoryProvider.overrideWithValue(plans),
      clockProvider.overrideWithValue(() => now),
      globalFoodItemRepositoryProvider.overrideWithValue(
        FakeGlobalFoodItemRepository(),
      ),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => FilledButton(
              onPressed: () => unawaited(
                completeProductSearchHubResult(
                  context: context,
                  container: container,
                  l10n: AppLocalizations.of(context),
                  args: const ProductSearchHubRouteArgs.diary(),
                  sourceKey: '4006381333931',
                  result: result,
                ),
              ),
              child: const Text('run'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('run'));
  await tester.pumpAndSettle();
  return SearchPlanRun(plans);
}

/// A food from the search ([aiEstimated] false) or an AI estimate named
/// [name], as the eat page hands it over after "Planen" or "Einplanen" on
/// [loggedAt], with the drawn [icon] if any. Runs the completion flow in
/// German with today at [now].
Future<SearchPlanRun> planFoodFromSearch(
  WidgetTester tester, {
  required String name,
  required bool aiEstimated,
  required DateTime now,
  required DateTime loggedAt,
  String? icon,
}) {
  final food = _food(name, aiEstimated: aiEstimated);
  final result =
      InventoryReceiptManualProductResult(
        item: icon == null ? food : withIcon(food, icon),
        action: InventoryReceiptManualProductAction.eatNow,
        requiresGlobalPersistence: false,
        skipMissingBarcodePrompt: true,
        eatSelection: EatSelection(
          inventoryAmount: 200,
          loggedAt: loggedAt,
          mealType: MealType.lunch,
        ),
      ).withEatRequest(
        InventoryItemEatRequest(
          inventoryAmount: 200,
          loggedAt: loggedAt,
          mealType: MealType.lunch,
          isPlan: true,
        ),
      );
  return _run(tester, result: result, now: now);
}

/// Opens the eat page of a food from the search that is not in the Vorrat:
/// "Apfel" of 500 g, or [name] of [grams] g; [aiEstimated] makes it an AI
/// estimate.
Future<SearchPlanRun> openSearchFoodEatPage(
  WidgetTester tester, {
  required DateTime now,
  String name = 'Apfel',
  bool aiEstimated = false,
  int grams = 500,
}) => _run(
  tester,
  now: now,
  result: InventoryReceiptManualProductResult(
    item: _food(name, aiEstimated: aiEstimated, grams: grams),
    action: InventoryReceiptManualProductAction.eatNow,
    requiresGlobalPersistence: false,
    skipMissingBarcodePrompt: true,
  ),
);
