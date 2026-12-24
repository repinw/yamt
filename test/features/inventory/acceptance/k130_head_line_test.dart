import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_handles.dart';
import 'eat_head_pages.dart';
import 'eat_list_fixtures.dart';

// Source: K130 in lib/features/inventory/CRITERIA.md (#1062): the small line
// under the name, with these words.

String _line(WidgetTester tester) => textOf(tester, eatHeadLineKey);

void _noShortWords(String line) {
  expect(line, isNot(contains('Port.')));
  expect(line, isNot(contains('Stk')));
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('K130: Vorrat "Speisequark Magerstufe" by "Gutes Land", 500 g '
      'left: "Gutes Land · 500 g im Vorrat"', (tester) async {
    phone(tester);
    await openItemPage(tester, speisequark());
    expect(find.text('Speisequark Magerstufe'), findsWidgets);
    expect(_line(tester), 'Gutes Land · 500 g im Vorrat');
  });

  final pieces = <(String, int)>[('Apfel', 1), ('Eier', 3)];
  for (final (name, left) in pieces) {
    testWidgets('K130: Vorrat "$name", $left pieces left: "$left Stück im '
        'Vorrat", not "Stk"', (tester) async {
      phone(tester);
      await openItemPage(
        tester,
        stockFood(
          name,
          id: 'piece',
          left: left,
          initial: 10,
          unit: InventoryAmountUnit.piece,
        ),
      );
      expect(find.text(name), findsWidgets);
      expect(_line(tester), '$left Stück im Vorrat');
      _noShortWords(_line(tester));
    });
  }

  final meals = <(num, String)>[
    (1, '1 Portion im Vorrat'),
    (2, '2 Portionen im Vorrat'),
    (0.5, '0,5 Portionen im Vorrat'),
    (1.5, '1,5 Portionen im Vorrat'),
  ];
  for (final (portions, expected) in meals) {
    testWidgets('K130: cooked meal, $portions portions left: "$expected", not '
        '"Port."', (tester) async {
      phone(tester);
      await openMealPage(tester, chili(portions: portions));
      expect(find.text('Chili sin Carne'), findsWidgets);
      expect(_line(tester), expected);
      _noShortWords(_line(tester));
    });
  }

  testWidgets('K130: "In den Vorrat", pack 500 g: "Gutes Land · Packung: '
      '500 g"', (tester) async {
    phone(tester);
    await openStockAddPage(tester, speisequark());
    expect(find.text('Speisequark Magerstufe'), findsWidgets);
    expect(_line(tester), 'Gutes Land · Packung: 500 g');
  });

  testWidgets('K130: diary entry page: no stock in the line', (tester) async {
    phone(tester);
    await openEntry(tester, haferflocken());
    expect(find.text('Haferflocken'), findsWidgets);
    expect(textOf(tester, eatHeadLineKey), isNot(contains('im Vorrat')));
  });

  testWidgets('K130: diary entry of one cooked meal, no brand: the line is '
      '"Mahlzeit", not "Mahlzeiten"', (tester) async {
    phone(tester);
    mockImageCache(tester);
    await openEntry(
      tester,
      chiliEntry(at: DateTime(2026, 12, 12, 12)),
      meals: [chiliOf()],
    );
    expect(find.text('Chili sin Carne'), findsWidgets);
    expect(textOf(tester, eatHeadLineKey), 'Mahlzeit');
  });

  group('Kombinieren: the count of foods and their sum', () {
    testWidgets('K130: four foods of 240, 140, 400 and 90 g: "4 Zutaten · '
        '870 g"', (tester) async {
      phone(tester);
      await openKombinieren(tester, mealFood('bohnen', 'Kidneybohnen'), [
        mealFood('mais', 'Mais'),
        mealFood('tomaten', 'Tomaten, gehackt'),
        mealFood('zwiebel', 'Zwiebel'),
      ]);
      expect(find.text('Kidneybohnen'), findsWidgets);
      await setRowAmount(tester, 'bohnen', '240');
      await setRowAmount(tester, 'mais', '140');
      await setRowAmount(tester, 'tomaten', '400');
      await setRowAmount(tester, 'zwiebel', '90');
      expect(_line(tester), '4 Zutaten · 870 g');
    });

    testWidgets('K130: one food, 140 g: "1 Zutat · 140 g"', (tester) async {
      phone(tester);
      // Without picks the page is the plain eat page: take the hub item out.
      await openKombinieren(tester, mealFood('hub', 'Haferflocken'), [
        mealFood('mais', 'Mais'),
      ]);
      await tester.tap(find.byKey(eatIngredientRemoveKey('hub')));
      await dockSettle(tester);
      expect(find.text('Mais'), findsWidgets);
      await setRowAmount(tester, 'mais', '140');
      expect(_line(tester), '1 Zutat · 140 g');
    });

    testWidgets('K130: 200 g "Haferflocken" and 300 ml "Milch": "2 Zutaten · '
        '200 g + 300 ml"', (tester) async {
      phone(tester);
      final milch = stockFood(
        'Milch',
        id: 'milch',
        left: 1000,
        initial: 1000,
        weight: '1000 ml',
        unit: InventoryAmountUnit.milliliter,
      );
      await openKombinieren(tester, mealFood('hafer', 'Haferflocken'), [milch]);
      expect(find.text('Haferflocken'), findsWidgets);
      await setRowAmount(tester, 'hafer', '200');
      await setRowAmount(tester, 'milch', '300');
      expect(_line(tester), '2 Zutaten · 200 g + 300 ml');
    });
  });
}
