import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/app_input_sheet.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/inventory_shopping_list_page.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/data/shopping_shelf_choice_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_import/shopping_import_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/household_members_overrides.dart';
import '../../../helpers/item_icon_finders.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../calories/support/fake_planned_entry_repository.dart';
import '../../inventory/acceptance/acceptance_harness.dart' as vorrat_app;
import '../support/fake_shopping_list_repository.dart';
import 'acceptance_harness.dart';
import 'shopping_icons_harness.dart';

// Source: K97 and K99, K94 and K89 in lib/features/shoppinglist/CRITERIA.md
// (#967, worded for the new page of #1068), with the rules of core widgets
// G1 to G4 and G15. K98 is retired (shelves go), so it has no test. The fake
// icon server is the only server.
//
// "Its picture" shows in the same way in each place of K97: the tile on
// "Zuhause", the row "Im Laden", the tile of the tray once the entry is
// ticked or a favorite, and the details sheet.
//
// Not testable: the row of K97 "a recipe line '200 g Hackfleisch' with `hack`
// put on the list (K34)": the contract names no form for the icon that a
// recipe line carries, so no test can give a line `hack` and tell "at once"
// from "asked and answered". Phone only: how the drawings look in the tiles
// and the rows.

Future<void> _untilIcon(WidgetTester tester, Finder finder) async {
  final seen = await pumpUntil(tester, () => finder.evaluate().isNotEmpty);
  expect(seen, isTrue, reason: 'the answer of the server brings the icon');
}

String _importAnswer(List<String> names) => jsonEncode({
  'items': [
    for (final name in names) {'name': name, 'quantity': 1, 'shelf': 'pantry'},
  ],
  'skipped': <String>[],
});

Future<void> _importAs(WidgetTester tester, {String? renameFirstTo}) async {
  await tapAndSettle(tester, keyed('shopping_list_import_button'));
  await tester.enterText(find.byKey(ShoppingImportKeys.textField), 'x');
  await settle(tester);
  await tapAndSettle(tester, find.byKey(ShoppingImportKeys.readButton));
  if (renameFirstTo != null) {
    await tapAndSettle(tester, find.byKey(ShoppingImportKeys.rowName(0)));
    await tester.enterText(find.byKey(AppInputSheet.fieldKey), renameFirstTo);
    await settle(tester);
    await tapAndSettle(tester, find.byKey(AppInputSheet.submitKey));
  }
  await tapAndSettle(tester, find.byKey(ShoppingImportKeys.addButton));
}

/// Closes the open details sheet with a tap on the scrim above it.
Future<void> _closeSheet(WidgetTester tester) async {
  await tester.tapAt(const Offset(195, 20));
  await settle(tester);
  expect(sheetIsOpen, isFalse, reason: 'the sheet is closed');
}

/// The entry [name] shows the drawn icon [icon] in every place of K97: the
/// tile, the details sheet, the row "Im Laden", and (ticked) the tray.
Future<void> _expectIconEverywhere(
  WidgetTester tester,
  String name,
  String icon,
) async {
  expectIcon(homeTile(name), icon, reason: 'the tile on Zuhause');

  await openEntrySheet(tester, name);
  expect(iconIn(openSheet, icon), findsOneWidget, reason: 'the sheet');
  await _closeSheet(tester);

  await showShop(tester);
  expectIcon(shopRow(name), icon, reason: 'the row Im Laden');
  await tickOff(tester, name);
  await showHome(tester);
  await pickTrayWord(tester, TrayWord.recent);
  expectIcon(trayTile(name), icon, reason: 'the tile in the tray');
}

void main() {
  setUpAll(loadAppFonts);

  group('K97: an entry without an image shows the drawn icon of its food', () {
    testWidgets('K97: typed "2 Milch" in the tray: "M", then `milch`; only '
        '"Milch" is sent', (tester) async {
      final server = FakeItemIconServer(answers: {'Milch': 'milch'})..hold();
      await pumpShoppingWithIcons(tester, server: server);
      await typeInTray(tester, '2 Milch');
      await pressOkInTray(tester);
      await pumpUntil(tester, () => server.askedNames.isNotEmpty);

      expectLetter(homeTile('Milch'), 'M');
      expectNoMessage();

      server.release();
      await _untilIcon(tester, iconIn(homeTile('Milch'), 'milch'));
      expect(server.askedNames, ['Milch']);
      await _expectIconEverywhere(tester, 'Milch', 'milch');
    });

    testWidgets('K97: typed "Hackfleisch", the server cannot be reached: '
        '"H"', (tester) async {
      final server = FakeItemIconServer()
        ..postFault = IconServerFault.unreachable;
      await pumpShoppingWithIcons(tester, server: server);
      await addInTray(tester, 'Hackfleisch');
      await pumpUntil(tester, () => server.askedNames.isNotEmpty);
      await settle(tester);

      expectLetter(homeTile('Hackfleisch'), 'H');
      expectNoMessage();
    });

    testWidgets('K97: typed "Zaubertrank": nothing fits, "Z"', (tester) async {
      final server = FakeItemIconServer();
      await pumpShoppingWithIcons(tester, server: server);
      await addInTray(tester, 'Zaubertrank');
      await pumpUntil(tester, () => server.askedNames.isNotEmpty);
      await settle(tester);

      expectLetter(homeTile('Zaubertrank'), 'Z');
    });

    testWidgets('K97: imported as text "Milch, Hackfleisch", both kept: "M" '
        'and "H", then `milch` and `hack`', (tester) async {
      final server = FakeItemIconServer(
        answers: {'Milch': 'milch', 'Hackfleisch': 'hack'},
      )..hold();
      await pumpShoppingWithIcons(
        tester,
        server: server,
        aiAnswer: _importAnswer(['Milch', 'Hackfleisch']),
      );
      await _importAs(tester);
      await pumpUntil(tester, () => server.askedNames.length >= 2);

      expectLetter(homeTile('Milch'), 'M');
      expectLetter(homeTile('Hackfleisch'), 'H');

      server.release();
      await _untilIcon(tester, iconIn(homeTile('Hackfleisch'), 'hack'));
      expectIcon(homeTile('Milch'), 'milch');
      expectIcon(homeTile('Hackfleisch'), 'hack');
    });

    testWidgets('K97: imported as "Mlich", renamed to "Milch" in the '
        'review: `milch`; "Mlich" is not sent', (tester) async {
      final server = FakeItemIconServer(answers: {'Milch': 'milch'});
      await pumpShoppingWithIcons(
        tester,
        server: server,
        aiAnswer: _importAnswer(['Mlich']),
      );
      await _importAs(tester, renameFirstTo: 'Milch');
      await _untilIcon(tester, iconIn(homeTile('Milch'), 'milch'));
      await pumpForAsking(tester);

      expect(server.askedNames, ['Milch']);
    });

    testWidgets('K97: a favorite "Milch" with `milch` that comes back: '
        '`milch` on its tile in the tray and on the list; "Milch" is not '
        'sent again', (tester) async {
      final server = FakeItemIconServer(answers: {'Milch': 'joghurt'});
      await pumpShoppingWithIcons(
        tester,
        server: server,
        items: [
          iconEntry(
            'Milch',
            isFavorite: true,
            isArchived: true,
            icon: storedIcon('milch'),
          ),
        ],
      );
      await pickTrayWord(tester, TrayWord.favorites);
      expectIcon(trayTile('Milch'), 'milch', reason: 'the favorite tile');

      await tapAndSettle(tester, trayTile('Milch'));

      expectIcon(homeTile('Milch'), 'milch');
      await pumpForAsking(tester);
      expect(server.askedNames, isEmpty);
    });

    testWidgets('K97/K87: "Milch" with `milch` is open and I add "Milch" '
        'again: the entry keeps `milch`', (tester) async {
      final server = FakeItemIconServer(answers: {'Milch': 'joghurt'});
      final world = await pumpShoppingWithIcons(
        tester,
        server: server,
        items: [iconEntry('Milch', icon: storedIcon('milch'))],
      );
      await addInTray(tester, 'Milch');
      await pumpForAsking(tester);

      expect((await world.storedNamed('Milch'))!.quantity, 2);
      expectIcon(homeTile('Milch'), 'milch');
      expect(server.askedNames, isEmpty);
    });

    testWidgets('K97: from the Vorrat item "Butter" with `butter` by its '
        'action: `butter` at once; "Butter" is not sent', (tester) async {
      final server = FakeItemIconServer(answers: {'Butter': 'kaese'})..hold();
      final butter = withStoredIcon(
        vorrat_app.pack('butter', 500, name: 'Butter'),
        'butter',
      );
      final app = await vorrat_app.pumpVorrat(
        tester,
        items: [butter],
        openItemId: butter.id,
        extraOverrides: [iconServerOverride(server)],
      );
      await tester.tap(find.byKey(const Key('inventory_acceptance_open_item')));
      await vorrat_app.settle(tester);
      final action = find.byKey(const Key('eat_item_action_shopping_list'));
      await tester.ensureVisible(action);
      await tester.tap(action);
      await vorrat_app.settle(tester);

      await _openList(tester, server, app.vorrat, app.shopping);

      expectIcon(homeTile('Butter'), 'butter');
      await pumpForAsking(tester);
      expect(server.askedNames, isNot(contains('Butter')));
      server.release();
    });
  });

  group('K97: on my private list no name is sent', () {
    Future<IconShopping> openPrivate(
      WidgetTester tester,
      FakeItemIconServer server, {
      List<InventoryItem> vorratItems = const [],
    }) async {
      final world = await pumpShoppingWithIcons(
        tester,
        server: server,
        vorratItems: vorratItems,
        members: 2,
      );
      await tapAndSettle(tester, keyed('shopping_list_scope_private'));
      return world;
    }

    testWidgets('K97/G3: "Privat": typed "Milch" shows `milch` of the '
        'same-named item; nothing is sent', (tester) async {
      final server = FakeItemIconServer(answers: {'Milch': 'joghurt'});
      await openPrivate(
        tester,
        server,
        vorratItems: [vorratItem('Milch', icon: 'milch')],
      );
      await addInTray(tester, 'Milch');
      await pumpForAsking(tester);

      expectIcon(homeTile('Milch'), 'milch');
      expect(server.askedNames, isEmpty, reason: 'no name of my private list');
      expect(server.posts, isEmpty);
    });

    testWidgets('K97/G3: "Privat": typed "Milch" with no same-named item '
        'shows "M"; nothing is sent', (tester) async {
      final server = FakeItemIconServer(answers: {'Milch': 'milch'});
      await openPrivate(tester, server);
      await addInTray(tester, 'Milch');
      await pumpForAsking(tester);

      expectLetter(homeTile('Milch'), 'M');
      expect(server.askedNames, isEmpty, reason: 'no name of my private list');
      expect(server.posts, isEmpty);
    });
  });

  group('K97 (E60): an entry from a Vorrat item is never asked by itself', () {
    testWidgets('K97/E60: the Vorrat item "Quark" has no icon; a tap on its '
        'tile under "Geht aus": "Q"; once "Quark" has its icon, the entry '
        'shows it', (tester) async {
      final server = FakeItemIconServer()..hold();
      final quark = vorratItem('Quark');
      final world = await pumpShoppingWithIcons(
        tester,
        server: server,
        vorratItems: [quark],
        suggestions: AsyncData([
          ShoppingSuggestion(
            name: 'Quark',
            isOutOfStock: true,
            stock: (itemId: quark.id, imageUrl: null),
          ),
        ]),
      );
      // The Vorrat asks for its own item (G15); that is not the list.
      await pumpForAsking(tester);
      final askedByTheVorrat = server.askedNames.length;
      await pickTrayWord(tester, TrayWord.stock);
      await tapAndSettle(tester, trayTile('Quark'));
      await pumpForAsking(tester);

      expectLetter(homeTile('Quark'), 'Q');
      expect(
        server.askedNames,
        hasLength(askedByTheVorrat),
        reason: 'an entry from a Vorrat item is never asked by itself',
      );

      await world.vorrat.replaceItems([withStoredIcon(quark, 'quark')]);
      await settle(tester);

      expectIcon(homeTile('Quark'), 'quark');
      server.release();
    });

    testWidgets('K97/E60: the Vorrat item "Quark" has no icon; put on the '
        'list by the Vorrat action: "Q", and the icon of the item once it '
        'has one', (tester) async {
      final server = FakeItemIconServer()..hold();
      final quark = vorrat_app.pack('quark', 500, name: 'Quark');
      final app = await vorrat_app.pumpVorrat(
        tester,
        items: [quark],
        openItemId: quark.id,
        extraOverrides: [iconServerOverride(server)],
      );
      await tester.tap(find.byKey(const Key('inventory_acceptance_open_item')));
      await vorrat_app.settle(tester);
      final action = find.byKey(const Key('eat_item_action_shopping_list'));
      await tester.ensureVisible(action);
      await tester.tap(action);
      await vorrat_app.settle(tester);

      await _openList(tester, server, app.vorrat, app.shopping);
      await pumpForAsking(tester);

      expectLetter(homeTile('Quark'), 'Q');

      await app.vorrat.replaceItems([withStoredIcon(quark, 'quark')]);
      await settle(tester);

      expectIcon(homeTile('Quark'), 'quark');
      server.release();
    });
  });

  group('K94: the details sheet shows what the tile shows', () {
    testWidgets('K94: the tile shows a drawn icon: the sheet shows the same '
        'drawn icon', (tester) async {
      final server = FakeItemIconServer();
      await pumpShoppingWithIcons(
        tester,
        server: server,
        items: [iconEntry('Milch', icon: storedIcon('milch'))],
      );

      await openEntrySheet(tester, 'Milch');

      expect(iconIn(openSheet, 'milch'), findsOneWidget);
    });

    testWidgets('K94: the tile shows the letter: the sheet shows the same '
        'letter', (tester) async {
      final server = FakeItemIconServer();
      await pumpShoppingWithIcons(
        tester,
        server: server,
        items: [iconEntry('Zaubertrank')],
      );
      await pumpUntil(tester, () => server.askedNames.isNotEmpty);
      await settle(tester);

      await openEntrySheet(tester, 'Zaubertrank');

      expect(letterIn(openSheet, 'Z'), findsOneWidget);
      expect(anyIconIn(openSheet), findsNothing);
    });
  });

  group('K99: typing and hits in the tray never ask the server', () {
    testWidgets('K99: typing "M", "Mi", "Mil" offers the hits "Milch" with '
        '`milch` and "Milchreis" with "M" and sends nothing; "Milchreis" is '
        'sent once I add it', (tester) async {
      final server = FakeItemIconServer(answers: {'Milchreis': 'getreide'});
      await pumpShoppingWithIcons(
        tester,
        server: server,
        // The household holds a Vorrat item "Milch" with the icon `milch` and
        // nothing named "Milchreis"; "Milchreis" is a hit from the catalog or
        // the used-up suggestions, never an entry of the list.
        vorratItems: [vorratItem('Milch', icon: 'milch')],
        suggestions: const AsyncData([
          ShoppingSuggestion(name: 'Milchreis', isOutOfStock: true),
        ]),
      );

      for (final text in ['M', 'Mi', 'Mil']) {
        await typeInTray(tester, text);
      }
      expect(trayTile('Milch'), findsWidgets, reason: 'the hit "Milch"');
      expect(
        trayTile('Milchreis'),
        findsWidgets,
        reason: 'the hit "Milchreis"',
      );
      expectIcon(trayTile('Milch').first, 'milch');
      expectLetter(trayTile('Milchreis').first, 'M');
      await pumpForAsking(tester);
      expect(server.askedNames, isEmpty, reason: 'a hit is not sent');

      await tapAndSettle(tester, trayTile('Milchreis').first);
      await _untilIcon(tester, iconIn(homeTile('Milchreis'), 'getreide'));
      await pumpForAsking(tester);

      expect(server.askedNames, ['Milchreis']);
    });

    testWidgets('K99: a typed text that I add is sent alone, never what I '
        'typed on the way', (tester) async {
      final server = FakeItemIconServer(answers: {'Haferdrink': 'milch'});
      await pumpShoppingWithIcons(tester, server: server);

      for (final text in ['H', 'Ha', 'Haf', 'Haferdr']) {
        await typeInTray(tester, text);
      }
      await pumpForAsking(tester);
      expect(server.askedNames, isEmpty);

      await typeInTray(tester, 'Haferdrink');
      await pressOkInTray(tester);
      await _untilIcon(tester, iconIn(homeTile('Haferdrink'), 'milch'));
      await pumpForAsking(tester);

      expect(server.askedNames, ['Haferdrink']);
    });
  });
}

/// Opens the list page of the Vorrat and the shopping list on the repositories
/// that the Vorrat item page just wrote to.
Future<void> _openList(
  WidgetTester tester,
  FakeItemIconServer server,
  FakeInventoryItemRepository stock,
  FakeShoppingListRepository list,
) async {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      iconServerOverride(server),
      appUpdateStatusProvider.overrideWith(
        (ref) => Stream.value(const AppUpToDate()),
      ),
      inventoryItemRepositoryProvider.overrideWithValue(stock),
      shoppingListRepositoryProvider.overrideWithValue(list),
      shoppingShelfChoiceRepositoryProvider.overrideWithValue(
        ShoppingShelfChoiceRepository(firestore: null, householdCipher: null),
      ),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      plannedEntryRepositoryProvider.overrideWithValue(
        FakePlannedEntryRepository(plans: const []),
      ),
      clockProvider.overrideWithValue(() => acceptanceNow),
      ...householdMembersOverrides(memberCount: 1),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(const SizedBox.shrink());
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
    await tester.pump(const Duration(minutes: 11));
  });
}
