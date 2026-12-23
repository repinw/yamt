import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_import_repository.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/data/shopping_shelf_choice_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/shopping_import_page.dart';
import 'package:yamt/features/shoppinglist/presentation/shopping_list_page.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_import/shopping_import_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../test/features/shoppinglist/support/fake_shopping_list_repository.dart';
import '../../test/helpers/fake_shopping_shelf_choice_repository.dart';
import '../../test/helpers/household_members_overrides.dart';
import '../../test/helpers/memory_app_preferences.dart';

const _answer = '''
{"items": [
  {"name": "Milch", "quantity": 1},
  {"name": "Hackfleisch", "quantity": 1, "note": "500 g"}
 ],
 "skipped": ["Samstag"]}
''';

/// Pumps until [finder] matches, at most five seconds.
Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 50 && finder.evaluate().isEmpty; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(finder, findsOneWidget);
}

/// Pumps until [finder] no longer matches, at most five seconds.
Future<void> _waitGone(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 50 && finder.evaluate().isNotEmpty; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(finder, findsNothing);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a pasted list goes on the list, a ticked entry is under '
      '"Recently used", and the private list keeps its own entries', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = FakeShoppingListRepository(
      initialItems: [
        const ShoppingListItem(
          id: 'milk',
          name: 'Milch',
          normalizedName: 'milch',
          normalizedBrand: '',
          quantity: 1,
          estimatedUnitPrice: 0,
        ),
      ],
    );
    addTearDown(repository.dispose);
    final container = ProviderContainer(
      overrides: [
        shoppingListRepositoryProvider.overrideWithValue(repository),
        shoppingShelfChoiceRepositoryProvider.overrideWithValue(
          FakeShoppingShelfChoiceRepository(),
        ),
        shoppingListImportRepositoryProvider.overrideWithValue(
          ShoppingListImportRepository(templateClient: (_) async => _answer),
        ),
        appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
        // Someone else is in the household, so there is a private list.
        ...householdMembersOverrides(memberCount: 2),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ShoppingListPage(),
        ),
      ),
    );
    await _waitFor(tester, find.byKey(ShoppingListPageKeys.tile('Milch')));

    // Paste a list: Milch is on the list already, so only Hackfleisch is
    // picked. The import button stands beside the input of the tray.
    await _tap(tester, find.byKey(ShoppingListPageKeys.importButton));
    await _waitFor(tester, find.byType(ShoppingImportPage));
    await tester.enterText(
      find.byKey(ShoppingImportKeys.textField),
      'Samstag\nMilch\nHackfleisch 500 g',
    );
    await tester.pump();
    await _tap(tester, find.byKey(ShoppingImportKeys.readButton));
    await _waitFor(tester, find.byKey(ShoppingImportKeys.foundCount));
    await _tap(tester, find.byKey(ShoppingImportKeys.addButton));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(ShoppingImportPage), findsNothing);
    expect(repository.savedItems.map((item) => item.name), [
      'Milch',
      'Hackfleisch',
    ]);
    expect(repository.savedItems.last.note, '500 g');

    // Tick the minced meat in the shop: its row goes, it stands under
    // "Recently used" at home.
    await tester.pumpAndSettle();
    await _tap(tester, find.byKey(ShoppingListPageKeys.stateShop));
    await _waitFor(tester, find.byKey(ShoppingListPageKeys.row('Hackfleisch')));
    await _tap(tester, find.byKey(ShoppingListPageKeys.row('Hackfleisch')));
    await _waitGone(
      tester,
      find.byKey(ShoppingListPageKeys.row('Hackfleisch')),
    );
    await _tap(tester, find.byKey(ShoppingListPageKeys.stateHome));
    await tester.pumpAndSettle();
    await _tap(tester, find.byKey(ShoppingListPageKeys.trayRecent));
    await tester.pumpAndSettle();
    expect(
      find.byKey(ShoppingListPageKeys.trayTile('Hackfleisch')),
      findsOneWidget,
    );

    // The private list starts empty; an entry added there stays private and
    // leaves the household list alone.
    await _tap(tester, find.byKey(ShoppingListPageKeys.scope('private')));
    await tester.pumpAndSettle();
    expect(find.byKey(ShoppingListPageKeys.tile('Milch')), findsNothing);
    await tester.enterText(find.byKey(ShoppingListPageKeys.trayInput), 'Deo');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(repository.savedItems.map((item) => (item.name, item.isPrivate)), [
      ('Milch', false),
      ('Hackfleisch', false),
      ('Deo', true),
    ]);
    expect(tester.takeException(), isNull);
  });
}
