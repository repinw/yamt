import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/inventory_item_hub_page.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_item_hub_result.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/auth_user_data_key_session.dart';
import '../acceptance/eat_dock_handles.dart';

const _openKey = Key('open_item_hub');

/// Chicken legs in grams: their bones are an inedible part.
InventoryItem _chicken({int currentAmount = 1000, String id = 'item-chicken'}) {
  return InventoryItem.create(
    id: id,
    name: 'Chicken legs',
    entryDate: DateTime.utc(2026, 10, 2),
    storeName: 'Store',
    quantity: 1,
    initialAmount: 1000,
    currentAmount: currentAmount,
    amountUnit: InventoryAmountUnit.gram,
    weight: '1000 g',
    nutrition: const GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.verified,
      per100Kcal: 200,
      per100Protein: 18,
      per100Carbs: 0,
      per100Fat: 14,
    ),
  );
}

/// Eggs counted in pieces, without grams per piece.
final InventoryItem _eggs = InventoryItem.create(
  id: 'item-eggs',
  name: 'Eggs',
  entryDate: DateTime.utc(2026, 10, 2),
  storeName: 'Store',
  quantity: 1,
  weight: '10 Stück',
  nutrition: const GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.verified,
    per100Kcal: 137,
    per100Protein: 12.6,
    per100Carbs: 0.7,
    per100Fat: 9.3,
  ),
).withDerivedAmount();

Widget _buildHarness({
  required InventoryItem item,
  ValueChanged<InventoryItemHubResult?>? onResult,
  List<InventoryItem> initialPicks = const <InventoryItem>[],
  Future<bool> Function()? onAction,
}) {
  // Signed out: the hub's shopping list, stock and serving reads stay empty.
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(() => DateTime(2026, 10, 12, 12)),
      userProfileProvider.overrideWith((ref) => Stream.value(null)),
      authStateChangesProvider.overrideWith((ref) => Stream.value(null)),
      userDataKeySessionProvider.overrideWith(AuthUserDataKeySession.new),
    ],
  );
  addTearDown(container.dispose);

  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: FilledButton(
              key: _openKey,
              onPressed: () async {
                final result = await Navigator.of(context)
                    .push<InventoryItemHubResult>(
                      MaterialPageRoute<InventoryItemHubResult>(
                        fullscreenDialog: true,
                        builder: (_) => InventoryItemHubPage(
                          item: item,
                          initialPicks: initialPicks,
                          onAction: (_, _) =>
                              onAction?.call() ?? Future.value(false),
                        ),
                      ),
                    );
                onResult?.call(result);
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> _openHub(
  WidgetTester tester,
  InventoryItem item, {
  ValueChanged<InventoryItemHubResult?>? onResult,
  List<InventoryItem> initialPicks = const <InventoryItem>[],
  Future<bool> Function()? onAction,
}) async {
  await tester.pumpWidget(
    _buildHarness(
      item: item,
      onResult: onResult,
      initialPicks: initialPicks,
      onAction: onAction,
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(_openKey));
  await tester.pumpAndSettle();
}

// Review 1 of #1062, finding 3: pieces without a known weight have no values
// to add up, so a combined meal refuses them with the same snack bar as any
// food that cannot be saved directly. Nothing is saved or closed.

Future<void> _expectRefused(
  WidgetTester tester,
  InventoryItem item,
  List<InventoryItem> picks,
) async {
  InventoryItemHubResult? result;
  await _openHub(
    tester,
    item,
    initialPicks: picks,
    onResult: (value) => result = value,
  );
  expect(find.byKey(eatDockMainButtonKey), findsOneWidget);
  await tester.tap(find.byKey(eatDockMainButtonKey));
  await tester.pumpAndSettle();

  expect(result, isNull, reason: 'the page stays: nothing is eaten');
  expect(find.byType(InventoryItemHubPage), findsOneWidget);
  expect(find.text('Action failed. Please try again.'), findsOneWidget);
}

void main() {
  testWidgets('3: Eggs without a weight on the page, combined with chicken: '
      'refused with the snack bar', (tester) async {
    await _expectRefused(tester, _eggs, [_chicken(id: 'item-chicken-2')]);
  });
}
