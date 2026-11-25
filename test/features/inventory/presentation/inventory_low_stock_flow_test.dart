import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/inventory_low_stock_flow.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../shoppinglist/support/fake_shopping_list_repository.dart';
import '../acceptance/acceptance_harness.dart';

final _now = DateTime(2026, 11, 25, 12);

InventoryItem _pack(int left) => InventoryItem.create(
  id: 'a',
  name: 'Magerquark',
  entryDate: DateTime(2026, 11),
  storeName: 'Aldi',
  quantity: 1,
  initialAmount: 500,
  currentAmount: left,
  amountUnit: InventoryAmountUnit.gram,
  lastConsumedAt: _now.subtract(const Duration(minutes: 1)),
);

class _UnreadableVorrat extends FakeInventoryItemRepository {
  new() : super(const []);

  @override
  Future<List<InventoryItem>> readAll() => Future.error(StateError('offline'));
}

void main() {
  testWidgets('a failed save of the list says so and keeps the eat', (
    tester,
  ) async {
    final app = await pumpVorrat(
      tester,
      items: [pack('quark', 325)],
      openItemId: 'quark',
    );
    await eatGrams(tester, 200);
    expect(lowStockQuestion, findsOneWidget);
    app.shopping.saveAllShouldFail = true;

    await tester.tap(onTheListButton);
    await settle(tester);

    expect(
      find.text(
        'Artikel konnte nicht hinzugefügt werden. Bitte erneut '
        'versuchen.',
      ),
      findsOneWidget,
    );
    expect(app.diary.entries, hasLength(1));
    expect(await app.openShoppingEntries(), isEmpty);
  });

  testWidgets('a failed read of the stock only logs, no question, no error', (
    tester,
  ) async {
    final list = FakeShoppingListRepository();
    addTearDown(list.dispose);
    final container = ProviderContainer(
      overrides: [
        inventoryItemRepositoryProvider.overrideWithValue(_UnreadableVorrat()),
        shoppingListRepositoryProvider.overrideWithValue(list),
        clockProvider.overrideWithValue(() => _now),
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
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => InventoryLowStockFlow.ask(
                  context,
                  container,
                  _pack(125),
                  200,
                ),
                child: const Text('ask'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('ask'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
    expect(tester.takeException(), isNull);
    expect(list.savedItems, isEmpty);
  });

  testWidgets('the question still shows when the page of the eat closes '
      'before the slow stock read answers (K2)', (tester) async {
    final vorrat = _SlowVorrat([_pack(125)]);
    final list = FakeShoppingListRepository();
    addTearDown(list.dispose);
    final container = ProviderContainer(
      overrides: [
        inventoryItemRepositoryProvider.overrideWithValue(vorrat),
        shoppingListRepositoryProvider.overrideWithValue(list),
        clockProvider.overrideWithValue(() => _now),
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
          home: Builder(
            builder: (home) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(home).push(
                  MaterialPageRoute<void>(
                    builder: (page) => Scaffold(
                      body: TextButton(
                        onPressed: () {
                          unawaited(
                            InventoryLowStockFlow.ask(
                              page,
                              container,
                              _pack(325),
                              200,
                            ),
                          );
                          Navigator.of(page).pop();
                        },
                        child: const Text('eat'),
                      ),
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('eat'));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget, reason: 'the page is closed');

    vorrat.answer.complete();
    await tester.pumpAndSettle();

    expect(
      find.text('Vorrat ist bald leer, auf Einkaufsliste setzen?'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}

class _SlowVorrat extends FakeInventoryItemRepository {
  new(super.items);

  /// Completed by the test when the read may answer.
  final answer = Completer<void>();

  @override
  Future<List<InventoryItem>> readAll() async {
    await answer.future;
    return await super.readAll();
  }
}
