// B41, B42, B43: the sort of the list, its four orders, and that the choice
// is remembered on this phone.
//
// Red for the right reason today: there is no sort button and the recipes
// stand in the order of the Kochbuch, so no label "Zuletzt gekocht" and no
// menu exist.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/data/payload_cipher.dart';

import '../../../helpers/memory_app_preferences.dart';
import 'acceptance_harness.dart';
import 'list_harness.dart';
import 'rueckfrage_harness.dart';

DateTime _day(int month, int day, [int hour = 12, int minute = 0]) =>
    DateTime.utc(2026, month, day, hour, minute);

/// The table of B41. The Kochbuch holds them in an order that is none of the
/// expected orders.
Future<CookbookAcceptance> _b14(WidgetTester tester) async {
  final app = await CookbookAcceptance.open(
    recipes: [
      listRecipe('kos', 'Koshari', kcal: 500, added: _day(12, 20)),
      listRecipe('oat', 'Overnight Oats', kcal: 403, added: _day(11, 15)),
      listRecipe('lin', 'Linsensuppe', kcal: 466, added: _day(12, 1)),
      listRecipe('ofe', 'Ofengemüse', kcal: 290, added: _day(10, 1)),
      listRecipe('sha', 'Shakshuka', kcal: 324, added: _day(11, 1)),
    ],
  );
  app.listOptions();
  await app.seedLastCooks(tester, [
    lastCookOf('sha', cookedAt: _day(12, 22, 18, 40), kcal: 351),
    lastCookOf('lin', cookedAt: _day(12, 10), kcal: 466),
    lastCookOf('ofe', cookedAt: _day(11, 30), kcal: 290),
    lastCookOf(
      'ofe',
      cookedAt: _day(12, 22, 12, 15),
      versionId: 'scharf',
      kcal: 310,
      cookingId: 'c2',
    ),
  ]);
  return app;
}

const _b14Names = {
  'kos': 'Koshari',
  'oat': 'Overnight Oats',
  'lin': 'Linsensuppe',
  'ofe': 'Ofengemüse',
  'sha': 'Shakshuka',
};

/// Recipes for the four orders, with ties and umlauts.
Future<CookbookAcceptance> _fourOrders(WidgetTester tester) async {
  final app = await CookbookAcceptance.open(
    recipes: [
      listRecipe('pan', 'Pandan-Kuchen', added: _day(11, 20)),
      listRecipe('sha', 'Shakshuka', kcal: 324, added: _day(11, 1)),
      listRecipe('oat', 'Overnight Oats', kcal: 403, added: _day(11, 15)),
      listRecipe('aeg', 'Ägyptisches Koshari', kcal: 733, added: _day(12, 20)),
      listRecipe('apf', 'apfelmus-Kuchen', kcal: 403, added: _day(12, 20)),
      listRecipe('lin', 'Linsensuppe', kcal: 466, added: _day(12, 1)),
      listRecipe('ofe', 'Ofengemüse', kcal: 403, added: _day(10, 1)),
    ],
  );
  app.estimate.failure = Exception('no estimate for Pandan-Kuchen');
  app.listOptions();
  await app.seedLastCooks(tester, [
    lastCookOf('sha', cookedAt: _day(12, 22), kcal: 351),
  ]);
  return app;
}

const _fourNames = {
  'pan': 'Pandan-Kuchen',
  'sha': 'Shakshuka',
  'oat': 'Overnight Oats',
  'aeg': 'Ägyptisches Koshari',
  'apf': 'apfelmus-Kuchen',
  'lin': 'Linsensuppe',
  'ofe': 'Ofengemüse',
};

void main() {
  group('B41 the list starts sorted "Zuletzt gekocht"', () {
    testWidgets('B41: the button reads "Zuletzt gekocht", rows in the order '
        'of the table', (tester) async {
      final app = await _b14(tester);
      await app.start(tester);

      expect(
        find.descendant(
          of: find.byKey(ListKeys.sort),
          matching: find.text('Zuletzt gekocht'),
        ),
        findsOneWidget,
      );
      expect(app.rowNames(tester, _b14Names), [
        'Shakshuka',
        'Ofengemüse',
        'Linsensuppe',
        'Koshari',
        'Overnight Oats',
      ]);
    });

    testWidgets('B41: a recipe whose last cooking cannot be read counts as '
        'never cooked', (tester) async {
      final app = await _b14(tester);
      await app.seedLastCooks(tester, [
        lastCookOf('kos', cookedAt: _day(12, 23), kcal: 500, cookingId: 'cx'),
      ], sealedWith: PayloadCipher(await PayloadCipher.newDataKey()));
      await app.start(tester);

      expect(app.rowNames(tester, _b14Names), [
        'Shakshuka',
        'Ofengemüse',
        'Linsensuppe',
        'Koshari',
        'Overnight Oats',
      ]);
    });

    testWidgets('B41: removed and brought back with "Rückgängig", it keeps '
        'its place', (tester) async {
      final app = await _b14(tester);
      await app.start(tester);

      await tester.longPress(find.byKey(ListKeys.row('lin')));
      await app.settle(tester);
      await app.tapText(tester, 'Entfernen');
      await tapRow(tester, app);
      expect(app.rowNames(tester, _b14Names), isNot(contains('Linsensuppe')));
      await app.tapText(tester, 'Rückgängig');

      expect(app.rowNames(tester, _b14Names), [
        'Shakshuka',
        'Ofengemüse',
        'Linsensuppe',
        'Koshari',
        'Overnight Oats',
      ]);
    });
  });

  group('B42 the sort button offers four orders', () {
    testWidgets('B42: the menu offers the four orders in this order and marks '
        'the chosen one; no search field', (tester) async {
      final app = await _fourOrders(tester);
      await app.start(tester);

      await tester.tap(find.byKey(ListKeys.sort));
      await app.settle(tester);

      final tops = <double>[];
      for (final order in SortOrder.values) {
        final entry = find.byKey(ListKeys.sortEntry(order.keyPart));
        expect(entry, findsOneWidget, reason: 'the entry "${order.label}"');
        expect(
          find.descendant(of: entry, matching: find.text(order.label)),
          findsOneWidget,
        );
        tops.add(tester.getTopLeft(entry).dy);
        // The chosen one stands marked, the others do not.
        expect(
          find.descendant(of: entry, matching: find.byType(Icon)),
          order == SortOrder.recentCook ? findsOneWidget : findsNothing,
          reason: 'the mark of "${order.label}"',
        );
      }
      expect(tops, [...tops]..sort(), reason: 'the entries stand in order');
      expect(
        find.byWidgetPredicate((w) {
          final key = w.key;
          return key is ValueKey<String> &&
              key.value.startsWith('cookbook-sort-');
        }),
        findsNWidgets(4),
        reason: 'no sort by a single macro, none by the Vorrat',
      );
      expect(find.byType(TextField), findsNothing, reason: 'no search field');
    });

    for (final (order, names) in [
      (
        SortOrder.newest,
        [
          'Ägyptisches Koshari',
          'apfelmus-Kuchen',
          'Linsensuppe',
          'Pandan-Kuchen',
          'Overnight Oats',
          'Shakshuka',
          'Ofengemüse',
        ],
      ),
      (
        SortOrder.name,
        [
          'Ägyptisches Koshari',
          'apfelmus-Kuchen',
          'Linsensuppe',
          'Ofengemüse',
          'Overnight Oats',
          'Pandan-Kuchen',
          'Shakshuka',
        ],
      ),
      (
        SortOrder.kcal,
        [
          'Shakshuka',
          'apfelmus-Kuchen',
          'Ofengemüse',
          'Overnight Oats',
          'Linsensuppe',
          'Ägyptisches Koshari',
          'Pandan-Kuchen',
        ],
      ),
    ]) {
      testWidgets('B42: "${order.label}" orders the rows', (tester) async {
        final app = await _fourOrders(tester);
        await app.start(tester);

        await app.chooseOrder(tester, order);

        expect(app.rowNames(tester, _fourNames), names);
        expect(
          find.descendant(
            of: find.byKey(ListKeys.sort),
            matching: find.text(order.label),
          ),
          findsOneWidget,
          reason: 'the button names the chosen order',
        );
      });
    }
  });

  group('B43 the chosen order is remembered on this phone', () {
    testWidgets('B43: "A–Z" stays after the app is opened again; another '
        'phone of the household keeps its own order', (tester) async {
      final app = await _fourOrders(tester);
      await app.start(tester);
      await app.chooseOrder(tester, SortOrder.name);

      await app.start(tester);

      expect(
        find.descendant(
          of: find.byKey(ListKeys.sort),
          matching: find.text('A–Z'),
        ),
        findsOneWidget,
      );
      expect(app.rowNames(tester, _fourNames).first, 'Ägyptisches Koshari');
      expect(app.rowNames(tester, _fourNames).last, 'Shakshuka');

      await app.startOnPhone(tester, MemoryAppPreferences());

      expect(
        find.descendant(
          of: find.byKey(ListKeys.sort),
          matching: find.text('Zuletzt gekocht'),
        ),
        findsOneWidget,
        reason: 'the partner has not chosen',
      );
    });
  });
}
