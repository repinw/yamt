// Source: K72 and K73 of lib/features/shoppinglist/CRITERIA.md (as changed
// 2026-12-22, issue #1068): the details sheet applies at once; a tile of the
// tray gets on the list only with "Auf die Liste".
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';

Finder get _sheet => find.byType(BottomSheet);

Finder get _plus => find.descendant(
  of: _sheet,
  matching: find.byWidgetPredicate(
    (widget) => widget is Icon && plusIcons.contains(widget.icon),
  ),
);

Finder get _sheetClose => closeIconIn(_sheet);

Future<void> _closeSheet(WidgetTester tester) async {
  expect(_sheetClose, findsOneWidget, reason: 'the sheet has an x at the top');
  await tapAndSettle(tester, _sheetClose);
}

Future<void> _plusTwice(WidgetTester tester) async {
  await tester.tap(_plus);
  await settle(tester);
  await tester.tap(_plus);
  await settle(tester);
}

Future<void> _openMilkAndRaise(WidgetTester tester) async {
  await pumpListPage(tester, stored: [storedEntry('Milch', quantity: 2)]);
  await openEntrySheet(tester, 'Milch');
  await tester.tap(_plus);
  await settle(tester);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('K72: plus applies at once, x closes the sheet', (tester) async {
    await _openMilkAndRaise(tester);
    await _closeSheet(tester);

    expect(_sheet, findsNothing);
    expect(paragraphTexts(tester, homeTile('Milch')), contains('3×'));
  });

  testWidgets('K72: a tap beside the sheet closes it with the count kept', (
    tester,
  ) async {
    await _openMilkAndRaise(tester);
    await tester.tapAt(const Offset(5, 5));
    await settle(tester);

    expect(_sheet, findsNothing);
    expect(paragraphTexts(tester, homeTile('Milch')), contains('3×'));
  });

  testWidgets('K72: "Fertig" closes the sheet with the count kept', (
    tester,
  ) async {
    await _openMilkAndRaise(tester);
    await tapAndSettle(tester, keyed('shopping_list_sheet_done'));

    expect(_sheet, findsNothing);
    expect(paragraphTexts(tester, homeTile('Milch')), contains('3×'));
  });

  testWidgets('K72: the sheet has "Fertig" and no Speichern', (tester) async {
    await pumpListPage(tester, stored: [storedEntry('Milch', quantity: 2)]);
    await openEntrySheet(tester, 'Milch');

    expect(textIn(_sheet, 'Fertig'), findsOneWidget);
    expect(textIn(_sheet, 'Speichern'), findsNothing);
  });

  group(
    'K72: a tile of the tray gets on the list only with "Auf die Liste"',
    () {
      Future<void> check(
        WidgetTester tester, {
        required String name,
        required Map<String, dynamic> stored,
        TrayWord? word,
      }) async {
        final app = await pumpListPage(tester, stored: [stored]);
        if (word != null) await pickTrayWord(tester, word);

        await longPressAndSettle(tester, trayTile(name));
        expect(_sheet, findsOneWidget, reason: 'a long press opens the sheet');
        await _plusTwice(tester);
        await _closeSheet(tester);

        expect(_sheet, findsNothing);
        expect(homeNames(tester), isNot(contains(name)));
        expect((await app.storedNamed(name))!.isOpen, isFalse);

        await longPressAndSettle(tester, trayTile(name));
        expect(_sheet, findsOneWidget, reason: 'a long press opens the sheet');
        await _plusTwice(tester);
        await tapAndSettle(tester, keyed('shopping_list_tray_sheet_add'));

        expect(_sheet, findsNothing);
        final item = await app.storedNamed(name);
        expect(item!.isOpen, isTrue);
        expect(item.quantity, 3);
        expect(homeNames(tester), contains(name));
      }

      testWidgets('K72: Skyr under "Zuletzt verwendet"', (tester) async {
        await check(
          tester,
          name: 'Skyr',
          stored: storedEntry('Skyr', isDone: true, doneAt: acceptanceNow),
        );
      });

      testWidgets('K72: Tomaten under "Favoriten"', (tester) async {
        await check(
          tester,
          name: 'Tomaten',
          stored: storedEntry('Tomaten', isFavorite: true, isArchived: true),
          word: TrayWord.favorites,
        );
      });
    },
  );

  testWidgets('K73: Als Favorit speichern keeps the sheet open, then the '
      'favorite stands under "Favoriten" with its check', (tester) async {
    final app = await pumpListPage(tester, stored: [storedEntry('Reis')]);
    await openEntrySheet(tester, 'Reis');

    expect(textIn(_sheet, 'Als Favorit speichern'), findsOneWidget);
    await tapAndSettle(tester, find.text('Als Favorit speichern'));

    expect(_sheet, findsOneWidget);
    expect(textIn(_sheet, 'Favorit entfernen'), findsOneWidget);
    expect(textIn(_sheet, 'Als Favorit speichern'), findsNothing);

    await tester.tap(_plus);
    await settle(tester);
    await _closeSheet(tester);

    expect(_sheet, findsNothing);
    final rice = await app.storedNamed('Reis');
    expect(rice!.quantity, 2);
    expect(rice.isFavorite, isTrue);

    await pickTrayWord(tester, TrayWord.favorites);
    expect(trayTile('Reis'), findsOneWidget);
    expect(keyed('shopping_list_tray_check_Reis'), findsOneWidget);
  });
}
