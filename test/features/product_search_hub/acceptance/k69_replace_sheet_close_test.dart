// K69 (#940, round 4, part B): the sheet "Produkt ersetzen": its height, the
// keyboard, and the ways to close it, none of which changes the item.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import 'generic_scenario.dart';
import 'replace_sheet_support.dart';
import 'search_hub_scenario.dart';

const _clearButton = Key('product_search_hub_search_clear_button');

/// Opens the keyboard of 300 dp like the phone does.
Future<void> _openKeyboard(WidgetTester tester) async {
  tester.view.viewInsets = const FakeViewPadding(bottom: 900);
  addTearDown(tester.view.resetViewInsets);
  await tester.pump(const Duration(milliseconds: 400));
}

void _expectUnchanged(ReplaceApp app, InventoryItem before) {
  expect(sheet, findsNothing, reason: 'the sheet is closed');
  expect(app.vorrat.items, [before], reason: '"Apfel" is unchanged');
}

void main() {
  searchTest('K69: the sheet reaches 90 % of the screen height', (
    tester,
  ) async {
    await openReplace(tester, foods: [serverApfel]);

    expect(sheetBox(tester).height, closeTo(900 * 0.9, 2));
  });

  searchTest('K69: its top edge stays when the hits load, the field is '
      'emptied and the keyboard opens', (tester) async {
    await openReplace(tester, foods: [serverApfel]);
    final top = sheetBox(tester).top;

    await typeSearch(tester, '');
    expect(sheetBox(tester).top, closeTo(top, 0.5), reason: 'field emptied');
    await typeSearch(tester, 'Apfel');
    expect(sheetBox(tester).top, closeTo(top, 0.5), reason: 'hits loaded');
    await _openKeyboard(tester);
    expect(sheetBox(tester).top, closeTo(top, 0.5), reason: 'keyboard open');
  });

  searchTest('K69: with the keyboard open the field stays visible and the '
      'two actions stand directly above the keyboard', (tester) async {
    await openReplace(tester, foods: [serverApfel]);
    await _openKeyboard(tester);

    final top = sheetBox(tester).top;
    expect(tester.getRect(find.byKey(searchFieldKey)).top, greaterThan(top));
    expect(tester.getRect(find.byKey(searchFieldKey)).bottom, lessThan(600));
    final keyboardTop = 900.0 - 300;
    for (final action in ['Mit KI schätzen', 'Selbst eintragen']) {
      final bottom = tester.getRect(find.text(action)).bottom;
      expect(bottom, lessThanOrEqualTo(keyboardTop), reason: action);
      expect(bottom, greaterThan(keyboardTop - 120), reason: '$action: near');
    }
  });

  group('K69 every way to close it leaves "Apfel" unchanged', () {
    final ways = <String, Future<void> Function(WidgetTester)>{
      'the X at the left of the field': (tester) async {
        await tester.tap(find.byKey(replaceSheetCloseKey));
      },
      'dragging the handle down': (tester) async {
        await tester.drag(
          find.byKey(replaceSheetHandleKey),
          const Offset(0, 700),
        );
      },
      'dragging the search row down': (tester) async {
        await tester.drag(find.byKey(searchFieldKey), const Offset(0, 700));
      },
      'the phone back': (tester) async {
        await phoneBack(tester);
      },
      'a tap on the dimmed strip above': (tester) async {
        await tester.tapAt(const Offset(200, 20));
      },
    };
    for (final MapEntry(key: way, value: close) in ways.entries) {
      searchTest('K69: $way closes the sheet, with text typed too', (
        tester,
      ) async {
        final before = apfelItem();
        final app = await openReplace(
          tester,
          item: before,
          foods: [serverApfel],
        );
        await typeSearch(tester, 'Birne');

        await close(tester);
        await settle(tester);

        _expectUnchanged(app, before);
      });
    }
  });

  searchTest('K69: swiping down inside the scrolled hits scrolls them up and '
      'keeps the sheet', (tester) async {
    await openReplace(
      tester,
      foods: [serverApfel],
      hits: [
        for (var i = 0; i < 30; i++)
          hit('Apfel', brand: 'Marke$i', nutrition: fullLabel(50.0 + i)),
      ],
    );
    final list = find.descendant(of: sheet, matching: find.byType(Scrollable));
    await tester.drag(list.first, const Offset(0, -500));
    await settle(tester);

    await tester.drag(list.first, const Offset(0, 200));
    await settle(tester);

    expect(sheet, findsOneWidget);
  });

  searchTest('K69: the "x" in the field only empties it, the sheet stays', (
    tester,
  ) async {
    await openReplace(tester, foods: [serverApfel]);

    await tester.tap(find.byKey(_clearButton));
    await settle(tester);

    expect(sheet, findsOneWidget);
    expect(fieldText(tester), isEmpty);
    expect(find.text('Womit ersetzen?'), findsOneWidget);
  });
}
