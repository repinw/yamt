import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/inventory_shopping_list_page.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/household_members_overrides.dart';
import '../../../helpers/inventory_item_whole_list_writes.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../calories/support/fake_planned_entry_repository.dart';
import '../../shoppinglist/acceptance/acceptance_harness.dart';
import '../../shoppinglist/acceptance/tray_harness.dart';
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
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repository = FakeShoppingListRepository();
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      inventoryItemRepositoryProvider.overrideWithValue(stock),
      shoppingListRepositoryProvider.overrideWithValue(repository),
      plannedEntryRepositoryProvider.overrideWithValue(
        planRepository ?? FakePlannedEntryRepository(plans: plans),
      ),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      clockProvider.overrideWithValue(() => _now),
      ...householdMembersOverrides(memberCount: 1),
    ],
  );
  addTearDown(container.dispose);
  addTearDown(repository.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light(),
        home: const InventoryShoppingListPage(),
      ),
    ),
  );
  await settle(tester);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
  });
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

Finder get _retry => keyed('shopping_list_tray_retry');

void main() {
  setUpAll(loadAppFonts);

  testWidgets('the page reads the Vorrat and offers a used up product under '
      '"Geht aus"', (tester) async {
    final repository = await _pump(tester, _StockRepository());
    expect(homeTile('Milk'), findsNothing);
    await pickTrayWord(tester, TrayWord.stock);
    expect(trayLines(tester, 'Milk'), contains('Leer'));

    await tapAndSettle(tester, trayTile('Milk'));

    expect(repository.savedItems.single.name, 'Milk');
    expect(homeTile('Milk'), findsOneWidget);
    expect(trayTile('Milk'), findsNothing);
  });

  testWidgets('source errors keep shopping usable and retry reloads the '
      'Vorrat', (tester) async {
    final stock = _StockRepository()..fail = true;
    await _pump(tester, stock);
    await pickTrayWord(tester, TrayWord.stock);
    expect(_retry, findsOneWidget);
    stock.fail = false;
    final watchesBefore = stock.watchCount;

    await tapAndSettle(tester, _retry);

    // The plan needs read the stock too, so it loads more than once.
    expect(stock.watchCount, greaterThan(watchesBefore));
    expect(trayTile('Milk'), findsOneWidget);
  });

  testWidgets('a plan the Vorrat cannot cover leads "Geht aus" with its '
      'meal', (tester) async {
    final tomorrow = _now.add(const Duration(days: 1));
    final repository = await _pump(
      tester,
      _StockRepository(),
      plans: [_plan(tomorrow)],
    );

    await pickTrayWord(tester, TrayWord.stock);
    expect(trayLines(tester, 'Milk'), ['Für Do']);
    await tapAndSettle(tester, trayTile('Milk'));

    expect(repository.savedItems.single.name, 'Milk');
    expect(repository.savedItems.single.plannedFor, (
      day: DateTime(2026, 10, 8),
      mealType: MealType.breakfast,
    ));
    await showShop(tester);
    expect(
      paragraphTexts(tester, shopRow('Milk')).join(' | '),
      contains('Für Do · Frühstück'),
    );
  });

  testWidgets('plans that fail to load say so, and retry loads them', (
    tester,
  ) async {
    final plans = FakePlannedEntryRepository()..loadShouldFail = true;
    await _pump(tester, _StockRepository(), planRepository: plans);
    await pickTrayWord(tester, TrayWord.stock);

    expect(_retry, findsOneWidget);
    plans.loadShouldFail = false;
    await tapAndSettle(tester, _retry);

    expect(_retry, findsNothing);
    expect(trayTile('Milk'), findsOneWidget);
  });

  testWidgets('a stock failure under a plan recovers on the retry', (
    tester,
  ) async {
    final tomorrow = _now.add(const Duration(days: 1));
    final stock = _StockRepository()..fail = true;
    await _pump(tester, stock, plans: [_plan(tomorrow)]);
    await pickTrayWord(tester, TrayWord.stock);
    expect(_retry, findsOneWidget);

    stock.fail = false;
    await tapAndSettle(tester, _retry);

    expect(trayLines(tester, 'Milk'), ['Für Do']);
    expect(_retry, findsNothing);
  });
}
