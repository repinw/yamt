import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/inventory_shopping_list_page.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../calories/support/fake_planned_entry_repository.dart';
import '../support/fake_shopping_list_repository.dart';
import 'acceptance_harness.dart';

/// A used up pack of [name] of [brand] in the Vorrat, bought a few days ago.
InventoryItem _usedUp(String id, String name, String? brand) =>
    InventoryItem.create(
      id: id,
      name: name,
      brand: brand,
      entryDate: acceptanceNow.subtract(const Duration(days: 3)),
      storeName: 'Aldi',
      quantity: 0,
    );

// Source: K76 in lib/features/shoppinglist/CRITERIA.md (phone findings of the
// user 2026-11-25). The suggestions come from the Vorrat, as on the page the
// app shows.
void main() {
  testWidgets('K76: Vorschläge shows each item once, whatever the brand', (
    tester,
  ) async {
    useTallScreen(tester);
    final vorrat = FakeInventoryItemRepository([
      _usedUp('s1', 'Räucherlachs', 'Marke A'),
      _usedUp('s2', 'Räucherlachs', 'Marke B'),
      _usedUp('s3', 'Räucherlachs', 'Marke C'),
      _usedUp('q1', 'Magerquark', 'Marke A'),
      _usedUp('q2', 'Magerquark', 'Marke B'),
      _usedUp('q3', 'Magerquark', 'Marke C'),
      _usedUp('q4', 'Magerquark', 'Marke D'),
      _usedUp('l1', 'Lasagne', null),
      _usedUp('l2', 'Lasagne', null),
      _usedUp('l3', 'Lasagne', null),
      _usedUp('l4', 'Lasagne', null),
    ]);
    final list = FakeShoppingListRepository();
    addTearDown(list.dispose);
    final container = ProviderContainer(
      overrides: [
        inventoryItemRepositoryProvider.overrideWithValue(vorrat),
        shoppingListRepositoryProvider.overrideWithValue(list),
        plannedEntryRepositoryProvider.overrideWithValue(
          FakePlannedEntryRepository(),
        ),
        clockProvider.overrideWithValue(() => acceptanceNow),
      ],
    );
    addTearDown(container.dispose);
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
    await settle(tester);
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
    });

    expect(
      textWords('Vorschläge · 3'),
      findsOneWidget,
      reason: 'the tab counts each item once',
    );
    await openTab(tester, 'Vorschläge · 3');

    for (final name in ['Räucherlachs', 'Magerquark', 'Lasagne']) {
      expect(find.text(name), findsOneWidget, reason: 'one tile of $name');
    }
  });
}
