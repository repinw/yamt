import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/widgets/app_input_sheet.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/presentation/inventory_shopping_list_page.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/data/shopping_shelf_choice_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_import/shopping_import_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/fake_shopping_shelf_choice_repository.dart';
import '../../../helpers/household_members_overrides.dart';
import '../../../helpers/item_icon_finders.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../calories/support/fake_planned_entry_repository.dart';
import '../../inventory/acceptance/acceptance_harness.dart' as vorrat_app;
import '../support/fake_shopping_list_repository.dart';
import 'acceptance_harness.dart';
import 'shopping_icons_harness.dart';

// Source: K97, K98, K99 and K94 and K7 (as changed 2026-12-22) in
// lib/features/shoppinglist/CRITERIA.md (#967), with the rules of core
// widgets G1 to G4 and G15. The fake icon server is the only server.
//
// Not driven here: the row of K97 with a recipe line put on the list (K34):
// the contract names no form for the icon of a recipe line, and the
// cookbook is another feature. Phone only: how the drawings look in the
// three-column tiles.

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

Future<void> _importAs(
  WidgetTester tester,
  IconShopping world, {
  String? renameFirstTo,
}) async {
  await openAddLine(tester);
  await tapAndSettle(tester, textWords('Import').hitTestable());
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

void main() {
  group('K97: an entry without an image shows the drawn icon of its food', () {
    testWidgets('K97: typed "2 Milch": "M", then `milch`; only "Milch" is '
        'sent', (tester) async {
      final server = FakeItemIconServer(answers: {'Milch': 'milch'})..hold();
      await pumpShoppingWithIcons(tester, server: server);
      await openAddLine(tester);
      await typeAndSubmit(tester, '2 Milch');
      await closeAddLine(tester);
      await pumpUntil(tester, () => server.askedNames.isNotEmpty);

      expectLetter(tileOf('Milch'), 'M');
      expectNoMessage();

      server.release();
      await _untilIcon(tester, iconIn(tileOf('Milch'), 'milch'));
      expectIcon(tileOf('Milch'), 'milch');
      expect(server.askedNames, ['Milch']);
    });

    testWidgets('K97: typed "Hackfleisch", the server cannot be reached: '
        '"H"', (tester) async {
      final server = FakeItemIconServer()
        ..postFault = IconServerFault.unreachable;
      await pumpShoppingWithIcons(tester, server: server);
      await openAddLine(tester);
      await typeAndSubmit(tester, 'Hackfleisch');
      await closeAddLine(tester);
      await pumpUntil(tester, () => server.askedNames.isNotEmpty);
      await settle(tester);

      expectLetter(tileOf('Hackfleisch'), 'H');
      expectNoMessage();
    });

    testWidgets('K97: typed "Zaubertrank": nothing fits, "Z"', (tester) async {
      final server = FakeItemIconServer();
      await pumpShoppingWithIcons(tester, server: server);
      await openAddLine(tester);
      await typeAndSubmit(tester, 'Zaubertrank');
      await closeAddLine(tester);
      await pumpUntil(tester, () => server.askedNames.isNotEmpty);
      await settle(tester);

      expectLetter(tileOf('Zaubertrank'), 'Z');
    });

    testWidgets('K97: imported as text "Milch, Hackfleisch", both kept: "M" '
        'and "H", then `milch` and `hack`', (tester) async {
      final server = FakeItemIconServer(
        answers: {'Milch': 'milch', 'Hackfleisch': 'hack'},
      )..hold();
      final world = await pumpShoppingWithIcons(
        tester,
        server: server,
        aiAnswer: _importAnswer(['Milch', 'Hackfleisch']),
      );
      await _importAs(tester, world);
      await pumpUntil(tester, () => server.askedNames.length >= 2);

      expectLetter(tileOf('Milch'), 'M');
      expectLetter(tileOf('Hackfleisch'), 'H');

      server.release();
      await _untilIcon(tester, iconIn(tileOf('Hackfleisch'), 'hack'));
      expectIcon(tileOf('Milch'), 'milch');
      expectIcon(tileOf('Hackfleisch'), 'hack');
    });

    testWidgets('K97: imported as "Mlich", renamed to "Milch" in the '
        'review: `milch`; "Mlich" is not sent', (tester) async {
      final server = FakeItemIconServer(answers: {'Milch': 'milch'});
      final world = await pumpShoppingWithIcons(
        tester,
        server: server,
        aiAnswer: _importAnswer(['Mlich']),
      );
      await _importAs(tester, world, renameFirstTo: 'Milch');
      await _untilIcon(tester, iconIn(tileOf('Milch'), 'milch'));
      await pumpForAsking(tester);

      expect(server.askedNames, ['Milch']);
    });

    testWidgets('K97: a favorite "Milch" with `milch` that comes back: '
        '`milch`; "Milch" is not sent again', (tester) async {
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
      await openTab(tester, 'Favoriten · 1');
      await tapAndSettle(tester, find.text('Milch').hitTestable());
      await openTab(tester, 'Liste · 1');

      expectIcon(tileOf('Milch'), 'milch');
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
      await openAddLine(tester);
      await typeAndSubmit(tester, 'Milch');
      await closeAddLine(tester);
      await pumpForAsking(tester);

      expect((await world.storedNamed('Milch'))!.quantity, 2);
      expectIcon(tileOf('Milch'), 'milch');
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

      expectIcon(tileOf('Butter'), 'butter');
      await pumpForAsking(tester);
      expect(server.askedNames, isNot(contains('Butter')));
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
      await longPressAndSettle(tester, tileOf('Milch'));

      final sheet = find.byType(BottomSheet);
      expect(sheet, findsOneWidget, reason: 'the details sheet is open');
      expect(iconIn(sheet, 'milch'), findsOneWidget);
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
      await longPressAndSettle(tester, tileOf('Zaubertrank'));

      final sheet = find.byType(BottomSheet);
      expect(sheet, findsOneWidget, reason: 'the details sheet is open');
      expect(letterIn(sheet, 'Z'), findsOneWidget);
      expect(anyIconIn(sheet), findsNothing);
    });
  });

  group('K98: shelves keep their signs until they go', () {
    testWidgets('K98: "Milch" shows `milch`; the heading "Kühlregal" and '
        'the shelf picker keep their shelf signs', (tester) async {
      final server = FakeItemIconServer();
      await pumpShoppingWithIcons(
        tester,
        server: server,
        items: [iconEntry('Milch', icon: storedIcon('milch'))],
      );

      expect(shelfHeading('Kühlregal'), findsOneWidget);
      expectIcon(tileOf('Milch'), 'milch');

      await longPressAndSettle(tester, tileOf('Milch'));
      await tapAndSettle(tester, find.text('Regal'));
      final picker = find.ancestor(
        of: find.text('Wo steht Milch?'),
        matching: find.byType(BottomSheet),
      );
      expect(picker, findsOneWidget, reason: 'the shelf picker is open');
      expect(
        find.descendant(of: picker, matching: find.byType(Icon)),
        findsWidgets,
        reason: 'the single-colour shelf signs stay',
      );
      expect(anyIconIn(picker), findsNothing, reason: 'no drawn icons here');
    });
  });

  group('K99: hits in the add line never ask the server', () {
    testWidgets('K99: typing "M", "Mi", "Mil" offers the used-up "Milchreis" '
        'of the Vorrat and sends nothing; a free text that I add is sent '
        'alone', (tester) async {
      final server = FakeItemIconServer(answers: {'Haferdrink': 'milch'});
      await pumpShoppingWithIcons(
        tester,
        server: server,
        // A used-up Vorrat item without picture and icon: a hit "Im Vorrat
        // aufgebraucht" (K26) comes from the suggestions of the page.
        suggestions: const AsyncData([
          ShoppingSuggestion(name: 'Milchreis', isOutOfStock: true),
        ]),
      );
      await openAddLine(tester);

      for (final text in ['M', 'Mi', 'Mil']) {
        await typeInAddField(tester, text);
      }
      expect(
        addLineRow('Milchreis'),
        findsOneWidget,
        reason: 'the used-up Vorrat item is offered as a hit',
      );
      expect(
        anyIconIn(addLine),
        findsNothing,
        reason: 'the hit rows show what they show today',
      );
      await pumpForAsking(tester);
      expect(server.askedNames, isEmpty, reason: 'a hit is not sent');

      await typeAndSubmit(tester, 'Haferdrink');
      await closeAddLine(tester);
      await _untilIcon(tester, iconIn(tileOf('Haferdrink'), 'milch'));
      await pumpForAsking(tester);

      expect(server.askedNames, ['Haferdrink']);
      expect(server.askedNames, isNot(contains('Milchreis')));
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
  useTallScreen(tester);
  final shelves = FakeShoppingShelfChoiceRepository();
  addTearDown(shelves.dispose);
  final container = ProviderContainer(
    overrides: [
      iconServerOverride(server),
      appUpdateStatusProvider.overrideWith(
        (ref) => Stream.value(const AppUpToDate()),
      ),
      inventoryItemRepositoryProvider.overrideWithValue(stock),
      shoppingListRepositoryProvider.overrideWithValue(list),
      shoppingShelfChoiceRepositoryProvider.overrideWithValue(shelves),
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
    await tester.pump(const Duration(minutes: 11));
  });
}
