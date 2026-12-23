import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/network_connectivity.dart';
import 'package:yamt/core/router/app_route_definitions.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_item_consumption.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_search_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_search_models.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_result_flow.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../support/fake_product_search_sources.dart';
import '../support/fake_search_vorrat.dart';

const _completeNutrition = GlobalFoodNutrition(
  qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
  per100Kcal: 100,
  per100Carbs: 10,
  per100Protein: 5,
  per100Fat: 2,
);

void main() {
  testWidgets('an eaten-up recent item is eaten again from a full package', (
    tester,
  ) async {
    final eatenUp = InventoryItem.create(
      id: 'recent-1',
      name: 'Skyr',
      entryDate: DateTime(2026, 9, 20),
      storeName: 'Manual',
      quantity: 1,
      weight: '500 g',
      nutrition: _completeNutrition,
    ).copyWith(quantity: 0, currentAmount: 0);
    expect(consumableInventoryAmount(eatenUp), isNull);

    InventoryReceiptManualProductResult? completed;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => editAndSaveProductSearchHubRecentItem(
              context: context,
              args: const ProductSearchHubRouteArgs.diary(),
              item: eatenUp,
              isSourceBlocked: (_) => false,
              completeResult: ({required sourceKey, required result}) async {
                completed = result;
                return null;
              },
            ),
            child: const Text('eat'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('eat'));
    await tester.pump();

    final item = completed!.item;
    expect(item.name, 'Skyr');
    expect(item.quantity, 1);
    expect(item.currentAmount, 500);
    expect(consumableInventoryAmount(item), 500);
  });

  testWidgets('a recent item given a size counts one package', (tester) async {
    // An old stock entry of four packages, never weighed.
    final recent = InventoryItem.create(
      id: 'recent-2',
      name: 'Joghurt',
      entryDate: DateTime(2026, 9, 20),
      storeName: 'Manual',
      quantity: 4,
      initialQuantity: 4,
      barcode: '4311596490202',
      nutrition: _completeNutrition,
    ).copyWith(quantity: 0);

    InventoryReceiptManualProductResult? completed;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => editAndSaveProductSearchHubRecentItem(
              context: context,
              args: const ProductSearchHubRouteArgs.diary(),
              item: recent,
              isSourceBlocked: (_) => false,
              completeResult: ({required sourceKey, required result}) async {
                completed = result;
                return null;
              },
            ),
            child: const Text('eat'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('eat'));
    await tester.pump();

    final draft = completed!.item;
    expect(draft.quantity, 1);
    expect(draft.initialQuantity, 1);

    // "Bearbeiten" on the pick page adds the package size.
    // Disposed in the body: its pending cleanup must not outlive the test.
    final container = ProviderContainer();
    final provider = inventoryReceiptManualProductControllerProvider(
      InventoryReceiptManualProductConfig(item: draft),
    );
    final controller = container.read(provider.notifier)
      ..updateWeightAmount('500');

    final weighed = controller.buildSavePayload()?.item;

    container.dispose();
    expect(weighed?.initialAmount, 500);
    expect(weighed?.currentAmount, 500);
  });

  // K55, K29: only the diary and the Vorrat bring the form back when the page
  // of its food is closed. Elsewhere (Beleg, "Produkt wechseln") a row tap
  // stays as it is: the form opens once.
  testWidgets('K55 (K29): in a way without a plus the form opens once, also '
      'when the completer gives the food back as canceled', (tester) async {
    final recent = InventoryItem.create(
      id: 'recent-3',
      name: 'Skyr',
      entryDate: DateTime(2026, 9, 20),
      storeName: 'Manual',
      quantity: 1,
      weight: '500 g',
      nutrition: _completeNutrition,
    );
    var completed = 0;
    final routerProvider = Provider<GoRouter>(
      (ref) => GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => Scaffold(
              body: TextButton(
                onPressed: () => editAndSaveProductSearchHubRecentItem(
                  context: context,
                  args: ProductSearchHubRouteArgs.selection(item: recent),
                  item: recent,
                  isSourceBlocked: (_) => false,
                  completeResult:
                      ({required sourceKey, required result}) async {
                        completed++;
                        return result;
                      },
                ),
                child: const Text('open'),
              ),
            ),
          ),
          // The real routes of the app, without its start route.
          ...buildAppRoutes(ref).skip(1),
        ],
      ),
    );
    tester.view
      ..devicePixelRatio = 3
      ..physicalSize = const Size(411 * 3, 900 * 3);
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        deviceOfflineProvider.overrideWith((ref) => Stream.value(false)),
        globalFoodItemRepositoryProvider.overrideWithValue(
          FakeGlobalFoodItemRepository(),
        ),
        authStateChangesProvider.overrideWith((ref) => Stream.value(null)),
        inventoryItemRepositoryProvider.overrideWithValue(FakeSearchVorrat([])),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: container.read(routerProvider),
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final save = find.byKey(const Key('receipt_review_manual_save_button'));
    expect(save, findsOneWidget, reason: 'the form opens');
    await tester.tap(
      find.byKey(const Key('receipt_review_manual_no_barcode_checkbox')),
    );
    await tester.pump();
    for (final (key, value) in [
      ('weight', '500'),
      ('kcal', '60'),
      ('fat', '1'),
      ('saturated_fat', '0.5'),
      ('carbs', '10'),
      ('sugar', '2'),
      ('protein', '5'),
      ('salt', '0.1'),
    ]) {
      await tester.enterText(
        find.byKey(Key('receipt_review_manual_${key}_field')),
        value,
      );
      await tester.pump();
    }
    await tester.tap(
      find.byKey(const Key('receipt_review_manual_weight_unit_field')),
    );
    await tester.pump();
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(completed, 1, reason: 'the food was completed once');
    expect(save, findsNothing, reason: 'the form does not open again');
  });
}
