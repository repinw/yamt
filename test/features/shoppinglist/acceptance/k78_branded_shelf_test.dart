import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_catalog.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';

import 'acceptance_harness.dart';

// Source: K78 in lib/features/shoppinglist/CRITERIA.md (phone test finding of
// 2026-12-05, user decisions 2026-12-05, K21 the household's choice of
// shelf): a product with a brand is not put on a shelf by a word in its name.
// Without a choice of the household it stands under "Sonstiges".
//
// "Im Wagen": a chip shows only the name and a check mark, no shelf, so the
// criterion's "chips under Im Wagen" cannot be told apart by a test.

/// The branded products of the table, none of them with a choice.
const _branded = <(String, String)>[
  ('Jaffa cakes orange', 'Biscoteria'),
  ('Hähnchenbrust Filetstücke', 'Chef Select'),
  ('Feiner Nudelsalat', 'WALTER POPPS'),
];

const _unassigned = 'Noch kein Regal · antippen zum Zuordnen';

Future<void> _openDetails(WidgetTester tester, String name) async {
  await longPressAndSettle(tester, tileOf(name));
}

Finder get _shelfRow => find.byKey(ShoppingListPageKeys.sheetShelf);

void main() {
  group('K78: the table', () {
    for (final (name, brand) in _branded) {
      testWidgets('K78: "$name" by $brand, no shelf chosen: Sonstiges', (
        tester,
      ) async {
        useTallScreen(tester);
        await pumpShoppingPage(tester, items: [entry(name, brand: brand)]);

        expect(shelfHeadingsInOrder(tester), ['sonstiges']);
        expect(isAbove(tester, shelfHeading('Sonstiges'), tileOf(name)), true);
        expect(shelfHeading('Obst & Gemüse'), findsNothing);
      });
    }

    testWidgets('K78: Jaffa cakes orange by Biscoteria, household chose '
        'Süßes & Snacks: that shelf', (tester) async {
      useTallScreen(tester);
      await pumpShoppingPage(
        tester,
        items: [entry('Jaffa cakes orange', brand: 'Biscoteria')],
        shelfChoices: {
          shoppingCatalogKey('Jaffa cakes orange'): ShoppingShelf.sweets,
        },
      );

      expect(shelfHeadingsInOrder(tester), ['süßes & snacks']);
    });

    for (final name in ['Tomaten', 'Knoblauch']) {
      testWidgets('K78: "$name", no brand, from the catalog: Obst & Gemüse '
          'as before', (tester) async {
        useTallScreen(tester);
        await pumpShoppingPage(tester, items: [entry(name)]);

        expect(shelfHeadingsInOrder(tester), ['obst & gemüse']);
      });
    }
  });

  group('K78: the same shelf in every place', () {
    testWidgets('K78: the tab Vorschläge puts the branded suggestion under '
        'Sonstiges, and a tap keeps it there on the list', (tester) async {
      useTallScreen(tester);
      await pumpShoppingPage(
        tester,
        suggestions: const AsyncData([
          ShoppingSuggestion(
            name: 'Jaffa cakes orange',
            brand: 'Biscoteria',
            isOutOfStock: true,
          ),
        ]),
      );
      await openTab(tester, 'Vorschläge · 1');

      expect(shelfHeadingsInOrder(tester), ['sonstiges']);
      expect(shelfHeading('Obst & Gemüse'), findsNothing);

      await tapAndSettle(tester, find.text('Jaffa cakes orange').hitTestable());
      await openTab(tester, 'Liste · 1');

      expect(shelfHeadingsInOrder(tester), ['sonstiges']);
      expect(
        isAbove(
          tester,
          shelfHeading('Sonstiges'),
          tileOf('Jaffa cakes orange'),
        ),
        true,
      );
    });

    testWidgets('K78: the hit row of a branded product shows no shelf, '
        'the hit row of a catalog product does', (tester) async {
      useTallScreen(tester);
      await pumpShoppingPage(
        tester,
        items: [
          entry(
            'Jaffa cakes orange',
            brand: 'Biscoteria',
            isFavorite: true,
            isArchived: true,
          ),
        ],
      );
      await openAddLine(tester);

      await typeInAddField(tester, 'jaffa');
      final jaffa = addLineRow('Jaffa cakes orange');
      expect(jaffa, findsOneWidget);
      expect(
        find.descendant(
          of: jaffa,
          matching: find.textContaining('Obst & Gemüse'),
        ),
        findsNothing,
      );

      await typeInAddField(tester, 'tomat');
      expect(
        textIn(addLineRow('Tomaten'), 'Obst & Gemüse'),
        findsOneWidget,
        reason: 'as before for a product without a brand',
      );
    });

    testWidgets('K78: the hit row of a branded product with a chosen shelf '
        'shows that shelf', (tester) async {
      useTallScreen(tester);
      await pumpShoppingPage(
        tester,
        items: [
          entry(
            'Jaffa cakes orange',
            brand: 'Biscoteria',
            isFavorite: true,
            isArchived: true,
          ),
        ],
        shelfChoices: {
          shoppingCatalogKey('Jaffa cakes orange'): ShoppingShelf.sweets,
        },
      );
      await openAddLine(tester);

      await typeInAddField(tester, 'jaffa');

      expect(
        find.descendant(
          of: addLineRow('Jaffa cakes orange'),
          matching: find.textContaining('Süßes & Snacks'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('K78: the details of a branded product say that no shelf '
        'is chosen yet', (tester) async {
      useTallScreen(tester);
      await pumpShoppingPage(
        tester,
        items: [entry('Jaffa cakes orange', brand: 'Biscoteria')],
      );

      await _openDetails(tester, 'Jaffa cakes orange');

      expect(textIn(_shelfRow, _unassigned), findsOneWidget);
      expect(textIn(_shelfRow, 'Obst & Gemüse'), findsNothing);
    });

    testWidgets('K78: the details of a branded product with a chosen shelf '
        'show that shelf', (tester) async {
      useTallScreen(tester);
      await pumpShoppingPage(
        tester,
        items: [entry('Jaffa cakes orange', brand: 'Biscoteria')],
        shelfChoices: {
          shoppingCatalogKey('Jaffa cakes orange'): ShoppingShelf.sweets,
        },
      );

      await _openDetails(tester, 'Jaffa cakes orange');

      expect(textIn(_shelfRow, 'Süßes & Snacks'), findsOneWidget);
    });

    testWidgets('K78: the details of Tomaten show Obst & Gemüse as before', (
      tester,
    ) async {
      useTallScreen(tester);
      await pumpShoppingPage(tester, items: [entry('Tomaten')]);

      await _openDetails(tester, 'Tomaten');

      expect(textIn(_shelfRow, 'Obst & Gemüse'), findsOneWidget);
    });
  });

  testWidgets('K78 must not: Jaffa cakes orange stands under Obst & Gemüse '
      'because of "orange"', (tester) async {
    useTallScreen(tester);
    await pumpShoppingPage(
      tester,
      items: [
        entry('Jaffa cakes orange', brand: 'Biscoteria'),
        entry('Tomaten'),
      ],
    );

    expect(shelfHeadingsInOrder(tester), ['obst & gemüse', 'sonstiges']);
    expect(isAbove(tester, tileOf('Tomaten'), shelfHeading('Sonstiges')), true);
    expect(
      isAbove(tester, shelfHeading('Sonstiges'), tileOf('Jaffa cakes orange')),
      true,
    );
  });
}
