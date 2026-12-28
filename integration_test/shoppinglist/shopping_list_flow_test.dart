import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/data/shopping_shelf_choice_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/presentation/shopping_list_page.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../test/features/shoppinglist/support/fake_shopping_list_repository.dart';
import '../../test/helpers/fake_shopping_shelf_choice_repository.dart';
import '../../test/helpers/household_members_overrides.dart';
import '../../test/helpers/memory_app_preferences.dart';
import '../../test/helpers/soft_keyboard_test_utils.dart';

ShoppingListItem _item(String id, String name, int minute) => ShoppingListItem(
  id: id,
  name: name,
  normalizedName: name.toLowerCase(),
  normalizedBrand: '',
  quantity: 1,
  estimatedUnitPrice: 0,
  addedAt: DateTime.utc(2026, 12, 22, 8, minute),
);

Finder _tile(String name) => find.byKey(ShoppingListPageKeys.tile(name));
Finder _row(String name) => find.byKey(ShoppingListPageKeys.row(name));
Finder _trayTile(String name) =>
    find.byKey(ShoppingListPageKeys.trayTile(name));

String _sheetQuantity(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(ShoppingListPageKeys.sheetQuantity)).data!;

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

/// Types [text] into the tray and presses OK on the keyboard.
Future<void> _addInTray(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(ShoppingListPageKeys.trayInput), text);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgetsKeyboardClosed(
    'ticking off in the shop, taking back, the entry sheet, the tray and '
    'finding the ticked entries under "Zuletzt verwendet"',
    (tester) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repository = FakeShoppingListRepository(
        initialItems: [
          _item('milk', 'Milk', 1),
          _item('bread', 'Bread', 2),
          _item('eggs', 'Eggs', 3),
        ],
      );
      addTearDown(repository.dispose);
      final container = ProviderContainer(
        overrides: [
          shoppingListRepositoryProvider.overrideWithValue(repository),
          shoppingShelfChoiceRepositoryProvider.overrideWithValue(
            FakeShoppingShelfChoiceRepository(),
          ),
          appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
          ...householdMembersOverrides(memberCount: 1),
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
            home: ShoppingListPage(
              suggestions: AsyncData([
                ShoppingSuggestion(name: 'Oats', isLowStock: true),
                ShoppingSuggestion(name: 'Butter', isOutOfStock: true),
              ]),
            ),
          ),
        ),
      );
      await _waitFor(tester, _tile('Milk'));

      // In the shop: tick two entries; their rows go.
      await _tap(tester, find.byKey(ShoppingListPageKeys.stateShop));
      await _waitFor(tester, _row('Milk'));
      await tester.pumpAndSettle();
      await _tap(tester, _row('Milk'));
      await _waitGone(tester, _row('Milk'));
      await tester.pumpAndSettle();
      await _tap(tester, _row('Bread'));
      await _waitGone(tester, _row('Bread'));
      expect(_row('Eggs'), findsOneWidget);

      // Take back the one ticked last.
      await _tap(tester, find.byKey(ShoppingListPageKeys.shopTakeBack));
      await _waitFor(tester, _row('Bread'));
      expect(_row('Milk'), findsNothing);

      // "Add" goes home; raise the quantity of an open entry in its sheet.
      await _tap(tester, find.byKey(ShoppingListPageKeys.shopAdd));
      await _waitFor(tester, _tile('Eggs'));
      await _tap(tester, _tile('Eggs'));
      await _waitFor(tester, find.byKey(ShoppingListPageKeys.sheetQuantity));
      await tester.pumpAndSettle();
      await _tap(tester, find.bySemanticsLabel('Increase quantity'));
      for (var i = 0; i < 50 && _sheetQuantity(tester) != '2'; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(_sheetQuantity(tester), '2');
      await _tap(tester, find.byKey(ShoppingListPageKeys.sheetDone));
      await tester.pumpAndSettle();
      expect(
        repository.savedItems.singleWhere((item) => item.id == 'eggs').quantity,
        2,
      );

      // The tray: "Runs out" holds the suggestions; a tap puts one on the list.
      await _tap(tester, find.byKey(ShoppingListPageKeys.trayStock));
      await _waitFor(tester, _trayTile('Butter'));
      expect(_trayTile('Oats'), findsOneWidget);
      await _tap(tester, _trayTile('Butter'));
      await _waitFor(tester, _tile('Butter'));
      await _waitGone(tester, _trayTile('Butter'));

      // Typed entries: one with a count, one plain.
      await _addInTray(tester, '2 Apples');
      await _waitFor(tester, _tile('Apples'));
      await _addInTray(tester, 'Salt');
      await _waitFor(tester, _tile('Salt'));
      expect(
        repository.savedItems
            .singleWhere((item) => item.name == 'Apples')
            .quantity,
        2,
      );

      // Tick everything in the shop: all of it is under "Recently used".
      await _tap(tester, find.byKey(ShoppingListPageKeys.stateShop));
      await _waitFor(tester, _row('Salt'));
      await tester.pumpAndSettle();
      for (final name in [
        'Milk',
        'Bread',
        'Eggs',
        'Butter',
        'Apples',
        'Salt',
      ]) {
        if (_row(name).evaluate().isEmpty) continue;
        await tester.pumpAndSettle();
        await _tap(tester, _row(name));
        await _waitGone(tester, _row(name));
      }
      await _tap(tester, find.byKey(ShoppingListPageKeys.stateHome));
      await tester.pumpAndSettle();
      await _tap(tester, find.byKey(ShoppingListPageKeys.trayRecent));
      await tester.pumpAndSettle();
      for (final name in ['Bread', 'Eggs', 'Butter', 'Apples', 'Salt']) {
        expect(_trayTile(name), findsOneWidget, reason: '$name was ticked');
      }
      expect(tester.takeException(), isNull);
    },
  );
}
