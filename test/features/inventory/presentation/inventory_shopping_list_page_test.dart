import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/inventory_shopping_list_page.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/inventory_item_whole_list_writes.dart';
import '../../calories/support/fake_planned_entry_repository.dart';
import '../../shoppinglist/support/fake_shopping_list_repository.dart';

final _now = DateTime(2026, 10, 7, 9);

class _StockRepository with InventoryItemWholeListWrites {
  bool fail = false;
  int watchCount = 0;
  @override
  Stream<List<InventoryItem>> watchAll() {
    watchCount++;
    return fail
        ? Stream.error(StateError('offline'))
        : Stream.value([
            InventoryItem.create(
              id: 'milk',
              name: 'Milk',
              entryDate: DateTime.now(),
              storeName: 'Shop',
              quantity: 0,
            ),
          ]);
  }

  @override
  Future<List<InventoryItem>> readAll() async => [];
  @override
  Future<bool> replaceItems(List<InventoryItem> items) async => true;
  @override
  Future<bool> appendAll(List<InventoryItem> items) async => true;
}

Future<FakeShoppingListRepository> _pump(
  WidgetTester tester,
  _StockRepository stock, {
  List<CalorieEntry> plans = const [],
  FakePlannedEntryRepository? planRepository,
}) async {
  final repository = FakeShoppingListRepository();
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      inventoryItemRepositoryProvider.overrideWithValue(stock),
      shoppingListRepositoryProvider.overrideWithValue(repository),
      plannedEntryRepositoryProvider.overrideWithValue(
        planRepository ?? FakePlannedEntryRepository(plans: plans),
      ),
      clockProvider.overrideWithValue(() => _now),
    ],
  );
  addTearDown(container.dispose);
  addTearDown(repository.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(
        locale: Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: InventoryShoppingListPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

CalorieEntry _plan(DateTime day) => CalorieEntry.create(
  id: 'plan',
  userId: 'user-1',
  name: 'Milk',
  mealType: MealType.breakfast,
  consumedAmount: 200,
  consumedUnit: ConsumedUnit.milliliters,
  per100Kcal: 50,
  per100Protein: 3,
  per100Carbs: 5,
  per100Fat: 2,
  sourceInventoryItemId: 'milk',
  loggedAt: day,
  createdAt: day,
  updatedAt: day,
);

Future<void> _openSuggestions(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'integrated page reads inventory and adds a low-stock suggestion',
    (tester) async {
      final repository = await _pump(tester, _StockRepository());
      expect(find.text('Milk'), findsNothing);
      await _openSuggestions(tester, 'Vorschläge · 1');
      expect(find.text('Aufgebraucht'), findsOneWidget);
      expect(find.text('Fast leer'), findsNothing);
      expect(find.text('Milk'), findsOneWidget);

      await tester.tap(find.text('Milk'));
      await tester.pumpAndSettle();

      expect(repository.savedItems.single.name, 'Milk');
      expect(find.text('Aufgebraucht'), findsNothing);
      expect(find.text('Liste · 1'), findsOneWidget);
    },
  );

  testWidgets(
    'source errors keep shopping usable and retry reloads inventory',
    (tester) async {
      final stock = _StockRepository()..fail = true;
      await _pump(tester, stock);
      expect(find.text('Noch nichts auf der Liste.'), findsOneWidget);
      await _openSuggestions(tester, 'Vorschläge · 0');
      final suggestionsRetry = find.text('Vorschläge erneut laden');
      expect(suggestionsRetry, findsOneWidget);
      stock.fail = false;
      final watchesBefore = stock.watchCount;

      await tester.tap(suggestionsRetry);
      await tester.pumpAndSettle();

      // The plan needs read the stock too, so it loads more than once.
      expect(stock.watchCount, greaterThan(watchesBefore));
      expect(find.text('Milk'), findsOneWidget);
    },
  );

  testWidgets('a plan the Vorrat cannot cover leads the tab with its meal', (
    tester,
  ) async {
    final tomorrow = _now.add(const Duration(days: 1));
    final repository = await _pump(
      tester,
      _StockRepository(),
      plans: [_plan(tomorrow)],
    );

    await _openSuggestions(tester, 'Vorschläge · 1');
    expect(find.text('Für Do · Frühstück'), findsOneWidget);
    expect(find.text('Aufgebraucht'), findsNothing);
    await tester.tap(find.text('Milk'));
    await tester.pumpAndSettle();

    expect(repository.savedItems.single.name, 'Milk');
    expect(repository.savedItems.single.plannedFor, (
      day: DateTime(2026, 10, 8),
      mealType: MealType.breakfast,
    ));
    await _openSuggestions(tester, 'Liste · 1');
    // The planned meal shows on the tile.
    expect(find.text('Für Do · Frühstück'), findsOneWidget);
  });

  testWidgets('plans that fail to load say so, and retry loads them', (
    tester,
  ) async {
    final plans = FakePlannedEntryRepository()..loadShouldFail = true;
    await _pump(tester, _StockRepository(), planRepository: plans);
    await _openSuggestions(tester, 'Vorschläge · 0');

    expect(find.text('Vorschläge erneut laden'), findsOneWidget);
    plans.loadShouldFail = false;
    await tester.tap(find.text('Vorschläge erneut laden'));
    await tester.pumpAndSettle();

    expect(find.text('Vorschläge erneut laden'), findsNothing);
    expect(find.text('Aufgebraucht'), findsOneWidget);
  });

  testWidgets('a stock failure under a plan recovers on the tab retry', (
    tester,
  ) async {
    final tomorrow = _now.add(const Duration(days: 1));
    final stock = _StockRepository()..fail = true;
    await _pump(tester, stock, plans: [_plan(tomorrow)]);
    await _openSuggestions(tester, 'Vorschläge · 0');
    expect(find.text('Vorschläge erneut laden'), findsOneWidget);

    stock.fail = false;
    await tester.tap(find.text('Vorschläge erneut laden'));
    await tester.pumpAndSettle();

    expect(find.text('Für Do · Frühstück'), findsOneWidget);
    expect(find.text('Vorschläge erneut laden'), findsNothing);
  });
}
