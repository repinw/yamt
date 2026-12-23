// Source: K111 and K112 of lib/features/shoppinglist/CRITERIA.md (issue
// #1068), the cases added 2026-12-22 by the session after the review.
import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_import/shopping_import_keys.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'tray_harness.dart';

DateTime _at(int n) => acceptanceNow.subtract(Duration(hours: 100 - n));

Finder _chip(String recipe) => keyed('shopping_list_recipe_chip_$recipe');

Finder get _all => keyed('shopping_list_recipe_chip_all');

List<Map<String, dynamic>> _stored() => [
  storedEntry('Hackfleisch', recipes: ['Lasagne'], addedAt: _at(1)),
  storedEntry('Lasagneplatten', recipes: ['Lasagne'], addedAt: _at(2)),
  storedEntry('Kidneybohnen', recipes: ['Chili con Carne'], addedAt: _at(3)),
  storedEntry('Zahnpasta', addedAt: _at(4)),
];

Future<ShoppingAcceptance> _openWithImport(WidgetTester tester) =>
    pumpShoppingPage(
      tester,
      items: [for (final json in _stored()) ShoppingListItem.fromJson(json)],
      aiAnswer: jsonEncode({
        'items': [
          {'name': 'Basilikum', 'quantity': 1, 'shelf': 'produce'},
        ],
        'skipped': <String>[],
      }),
      phone: const Size(390, 1200),
      appTheme: true,
    );

/// Opens the import, reads one row ("Basilikum"), and either takes it over
/// or closes the import with the back button.
Future<void> _importRows(WidgetTester tester, {required bool takeOver}) async {
  await tapAndSettle(tester, keyed('shopping_list_import_button'));
  await tester.enterText(find.byKey(ShoppingImportKeys.textField), 'Basilikum');
  await settle(tester);
  await tapAndSettle(tester, find.byKey(ShoppingImportKeys.readButton));
  if (takeOver) {
    await tapAndSettle(tester, find.byKey(ShoppingImportKeys.addButton));
  } else {
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(
      find.byKey(ShoppingImportKeys.addButton),
      findsNothing,
      reason: 'the import is closed',
    );
  }
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('K111: the last open entry ticked Im Laden, then "Zuhause" '
      'within 700 ms: "Noch nichts auf der Liste." right away', (tester) async {
    await pumpListPage(tester, stored: [storedEntry('Milch', addedAt: _at(1))]);
    await showShop(tester);

    await tester.ensureVisible(shopRow('Milch'));
    await tester.tap(shopRow('Milch'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(keyed('shopping_list_state_home'));
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Noch nichts auf der Liste.'), findsOneWidget);
    expect(find.text('Alles gekauft.'), findsNothing);
    await settle(tester);
    expect(find.text('Noch nichts auf der Liste.'), findsOneWidget);
  });

  testWidgets('K112: "Auf die Liste" in the sheet of a tray tile picks '
      '"Alles" again', (tester) async {
    await pumpTrayPage(
      tester,
      stored: _stored(),
      suggestions: AsyncData([usedUp('Skyr')]),
    );
    await tapAndSettle(tester, _chip('Lasagne'));
    expect(homeNames(tester), ['Hackfleisch', 'Lasagneplatten']);
    await pickTrayWord(tester, TrayWord.stock);
    await longPressAndSettle(tester, trayTile('Skyr'));

    await tapAndSettle(tester, keyed('shopping_list_tray_sheet_add'));

    expect(homeNames(tester), hasLength(5));
    expect(homeNames(tester), contains('Skyr'));
    expect(homeNames(tester), contains('Zahnpasta'));
  });

  testWidgets('K112: the last entries of the picked recipe ticked, then one '
      'taken back: the chip is back and "Alles" stays picked', (tester) async {
    await pumpListPage(tester, stored: _stored());
    await showShop(tester);
    await tapAndSettle(tester, _chip('Lasagne'));
    await tickOff(tester, 'Hackfleisch');
    await tickOff(tester, 'Lasagneplatten');
    expect(_chip('Lasagne'), findsNothing);

    await tapAndSettle(tester, keyed('shopping_list_shop_take_back'));

    expect(_chip('Lasagne'), findsOneWidget);
    expect(shopNames(tester), [
      'Lasagneplatten',
      'Kidneybohnen',
      'Zahnpasta',
    ], reason: '"Alles" stays: every open entry shows, not only the recipe');
    await showHome(tester);
    expect(homeNames(tester), ['Lasagneplatten', 'Kidneybohnen', 'Zahnpasta']);
    expect(_all, findsOneWidget);
  });
  testWidgets('K112: "Lasagne" picked, rows taken over from an import: '
      '"Alles" is picked and the imported entries show', (tester) async {
    await _openWithImport(tester);
    await tapAndSettle(tester, _chip('Lasagne'));
    expect(homeNames(tester), ['Hackfleisch', 'Lasagneplatten']);

    await _importRows(tester, takeOver: true);

    expect(homeNames(tester), contains('Basilikum'));
    expect(homeNames(tester), contains('Zahnpasta'));
  });

  testWidgets('K112: "Lasagne" picked, the import closed without taking '
      'anything over: "Lasagne" stays picked', (tester) async {
    await _openWithImport(tester);
    await tapAndSettle(tester, _chip('Lasagne'));

    await _importRows(tester, takeOver: false);

    expect(homeNames(tester), ['Hackfleisch', 'Lasagneplatten']);
  });

  for (final saves in [true, false]) {
    testWidgets('K112: "Lasagne" picked, "Übernehmen" tapped on a slow '
        'connection, the import left with the back button before the save '
        'returns, then the save ${saves ? 'returns' : 'fails'}: '
        '${saves ? '"Alles" is picked, imported entries show' : ''}'
        '${saves ? '' : '"Lasagne" stays picked'}', (tester) async {
      final page = await _openWithImport(tester);
      await tapAndSettle(tester, _chip('Lasagne'));
      await tapAndSettle(tester, keyed('shopping_list_import_button'));
      await tester.enterText(
        find.byKey(ShoppingImportKeys.textField),
        'Basilikum',
      );
      await settle(tester);
      await tapAndSettle(tester, find.byKey(ShoppingImportKeys.readButton));
      final hold = Completer<void>();
      page.repository
        ..holdSave = hold
        ..saveAllShouldFail = !saves;
      await tester.tap(find.byKey(ShoppingImportKeys.addButton));
      await tester.pump(const Duration(milliseconds: 100));

      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(
        find.byKey(ShoppingImportKeys.addButton),
        findsNothing,
        reason: 'the import is left',
      );
      page.repository.holdSave = null;
      hold.complete();
      await settle(tester);

      if (saves) {
        expect(homeNames(tester), contains('Basilikum'));
        expect(homeNames(tester), contains('Zahnpasta'));
        expect(_all, findsOneWidget);
      } else {
        expect(homeNames(tester), ['Hackfleisch', 'Lasagneplatten']);
        expect(homeNames(tester), isNot(contains('Basilikum')));
      }
    });
  }
}
