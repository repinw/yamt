import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_entry_tile.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';

import 'acceptance_harness.dart';

List<String> _titlesWith(WidgetTester tester, String part) => [
  for (final title in addLineRowTitles(tester))
    if (title.toLowerCase().contains(part.toLowerCase())) title,
];

/// All texts of each row of the add line, joined, one string per row.
List<String> _rowTexts(WidgetTester tester) => [
  for (final tile in addLineRows.evaluate())
    find
        .descendant(of: find.byWidget(tile.widget), matching: find.byType(Text))
        .evaluate()
        .map((e) {
          final text = e.widget as Text;
          return text.data ?? text.textSpan?.toPlainText() ?? '';
        })
        .join(' | '),
];

void _expectRowWith(WidgetTester tester, List<String> parts) {
  final rows = _rowTexts(tester);
  expect(
    rows.any((row) => parts.every(row.contains)),
    isTrue,
    reason: 'no row contains all of $parts; the rows show: $rows',
  );
}

void main() {
  testWidgets('K22: the add line stays open after each add', (tester) async {
    final app = await pumpShoppingPage(tester);
    await openAddLine(tester);

    await typeAndSubmit(tester, 'Bananen');
    await typeAndSubmit(tester, 'Skyr');

    expect(addLine, findsOneWidget);
    expect(addInput, findsOneWidget);
    expect(addInputText(tester), isEmpty);
    expect(addedLabel('Bananen'), findsOneWidget);
    expect(addedLabel('Skyr'), findsOneWidget);
    expect(isAbove(tester, addedLabel('Bananen'), addInput), isTrue);
    expect(isAbove(tester, addedLabel('Skyr'), addInput), isTrue);
    expect(await app.storedNamed('Bananen'), isNotNull);
    expect(await app.storedNamed('Skyr'), isNotNull);
    expect(sheetOrDialogOpen(), isFalse, reason: 'no sheet or dialog to add');
  });

  testWidgets('K23: a tap on + Bananen above the input takes the add back', (
    tester,
  ) async {
    final app = await pumpShoppingPage(tester);
    await openAddLine(tester);
    await typeAndSubmit(tester, 'Bananen');
    expect(await app.storedNamed('Bananen'), isNotNull);

    await tapAndSettle(tester, addedLabel('Bananen'));

    expect(await app.storedNamed('Bananen'), isNull);
    expect(addedLabel('Bananen'), findsNothing);
  });

  testWidgets('K24: the x closes the add line', (tester) async {
    final app = await pumpShoppingPage(
      tester,
      items: [entry('Milch')],
      suggestions: const AsyncData([
        ShoppingSuggestion(name: 'Skyr', isOutOfStock: true),
      ]),
    );
    await openAddLine(tester);
    await typeAndSubmit(tester, 'Bananen');
    expect(
      textWords('Liste · 1'),
      findsNothing,
      reason: 'tabs hide while typing',
    );

    await closeAddLine(tester);

    expect(addInput, findsNothing);
    expect(addLine, findsNothing);
    expect(find.byKey(ShoppingListPageKeys.addButton), findsOneWidget);
    expect(tester.testTextInput.isVisible, isFalse, reason: 'keyboard closed');
    expect(textWords('Liste · 2'), findsOneWidget);
    expect(textWords('Vorschläge · 1'), findsOneWidget);
    expect(await app.storedNamed('Bananen'), isNotNull);
    expect(tileOf('Bananen'), findsOneWidget);
  });

  testWidgets('K24: Fertig beside the open line still finishes the trip', (
    tester,
  ) async {
    await pumpShoppingPage(
      tester,
      items: [entry('Brot', isDone: true), entry('Milch')],
    );
    await openAddLine(tester);

    await tapAndSettle(tester, find.byKey(ShoppingListPageKeys.finishButton));

    expect(find.text('Einkauf abschließen'), findsWidgets);
    expect(find.text('1 Artikel erledigt'), findsOneWidget);
  });

  testWidgets('K25: "2 mi" is quantity 2 and search term mi', (tester) async {
    await pumpShoppingPage(tester);
    await openAddLine(tester);

    await typeInAddField(tester, '2 mi');

    expect(find.text('Menge erkannt: 2×'), findsOneWidget);
    // Each hit adds two: its add button shows "2×" (the plus before it may be
    // a character or an icon, the criterion does not fix it).
    final milkHit = addLineRow('Milch');
    expect(milkHit, findsOneWidget);
    expect(
      find.descendant(of: milkHit, matching: find.textContaining('2×')),
      findsOneWidget,
    );
    expect(_titlesWith(tester, 'Mineralwasser'), isNotEmpty);
    expect(_titlesWith(tester, 'Bananen'), isEmpty, reason: 'term is mi');
  });

  testWidgets('K25: "2 mi", a tap on the hit Milch adds Milch twice', (
    tester,
  ) async {
    final app = await pumpShoppingPage(tester);
    await openAddLine(tester);
    await typeInAddField(tester, '2 mi');

    await tapAndSettle(tester, addLineRow('Milch'));

    final milk = await app.storedNamed('Milch');
    expect(milk, isNotNull);
    expect(milk!.quantity, 2);
  });

  testWidgets('K25: "2 Milch" adds Milch with quantity 2', (tester) async {
    final app = await pumpShoppingPage(tester);
    await openAddLine(tester);

    await typeAndSubmit(tester, '2 Milch');

    final milk = await app.storedNamed('Milch');
    expect(milk, isNotNull);
    expect(milk!.quantity, 2);
  });

  testWidgets('K25: "ban" has no recognized quantity', (tester) async {
    await pumpShoppingPage(tester);
    await openAddLine(tester);

    await typeInAddField(tester, 'ban');

    expect(find.textContaining('Menge erkannt'), findsNothing);
    expect(_titlesWith(tester, 'Bananen'), isNotEmpty);
    expect(_titlesWith(tester, 'ban'), isNotEmpty, reason: 'the typed row');
  });

  testWidgets('K26: a favorite hit says Favorit', (tester) async {
    await pumpShoppingPage(
      tester,
      items: [
        entry(
          'Milch',
          brand: 'Berchtesgadener',
          isFavorite: true,
          isArchived: true,
        ),
      ],
    );
    await openAddLine(tester);

    await typeInAddField(tester, 'Milch');

    _expectRowWith(tester, ['Berchtesgadener', 'Favorit']);
  });

  testWidgets(
    'K26: a hit of an earlier purchase says how often it was bought',
    (tester) async {
      await pumpShoppingPage(
        tester,
        suggestions: const AsyncData([
          ShoppingSuggestion(
            name: 'Mineralwasser',
            brand: 'Gerolsteiner',
            purchaseCount: 4,
          ),
        ]),
      );
      await openAddLine(tester);

      await typeInAddField(tester, 'Mineralwasser');

      _expectRowWith(tester, ['Gerolsteiner', '4× gekauft']);
    },
  );

  testWidgets('K26: a hit of a used up Vorrat item says so', (tester) async {
    await pumpShoppingPage(
      tester,
      suggestions: const AsyncData([
        ShoppingSuggestion(name: 'Miso-Paste', isOutOfStock: true),
      ]),
    );
    await openAddLine(tester);

    await typeInAddField(tester, 'Miso');

    _expectRowWith(tester, ['Im Vorrat aufgebraucht']);
  });

  testWidgets('K26: a catalog hit shows its shelf', (tester) async {
    await pumpShoppingPage(tester);
    await openAddLine(tester);

    await typeInAddField(tester, 'ban');

    _expectRowWith(tester, ['Bananen', 'Obst & Gemüse']);
  });

  testWidgets('K27: hits match word starts, catalog first, typed row last', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpShoppingPage(
      tester,
      suggestions: const AsyncData([
        ShoppingSuggestion(name: 'Nesquick Milchpulver', brand: 'Nestlé'),
        ShoppingSuggestion(name: 'Kit Kat Milch', brand: 'Nestlé'),
        ShoppingSuggestion(name: 'Yunmi'),
        ShoppingSuggestion(
          name: 'Mineralwasser',
          brand: 'Gerolsteiner',
          purchaseCount: 4,
        ),
        ShoppingSuggestion(name: 'Miso-Paste', isOutOfStock: true),
      ]),
    );
    await openAddLine(tester);

    await typeInAddField(tester, 'mi');

    final titles = addLineRowTitles(tester);
    expect(titles, contains('Milch'));
    expect(titles, contains('Mineralwasser'));
    expect(titles, contains('Miso-Paste'));
    expect(titles.where((title) => title.contains('Yunmi')), isEmpty);
    final milk = titles.indexOf('Milch');
    expect(milk, lessThan(titles.indexOf('Nesquick Milchpulver')));
    expect(milk, lessThan(titles.indexOf('Kit Kat Milch')));
    expect(titles.last, contains('mi'), reason: 'the typed row stands last');
    expect(titles.last, isNot(anyOf(contains('Milch'), contains('Miso'))));
  });

  testWidgets('K27: for ban the catalog hit Bananen stands first', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpShoppingPage(tester);
    await openAddLine(tester);

    await typeInAddField(tester, 'ban');

    expect(addLineRowTitles(tester).first, 'Bananen');
  });

  testWidgets('K27: "an" does not find Bananen (inside the word, 2 letters)', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpShoppingPage(tester);
    await openAddLine(tester);

    await typeInAddField(tester, 'an');

    expect(_titlesWith(tester, 'Bananen'), isEmpty);
  });

  testWidgets('K27: "ana" finds Bananen (inside the word, 3 letters)', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpShoppingPage(tester);
    await openAddLine(tester);

    await typeInAddField(tester, 'ana');

    expect(addLineRowTitles(tester), contains('Bananen'));
  });

  testWidgets('K27: "ana" lists Ananas above Bananen', (tester) async {
    useTallScreen(tester);
    await pumpShoppingPage(tester);
    await openAddLine(tester);

    await typeInAddField(tester, 'ana');

    final titles = addLineRowTitles(tester);
    expect(titles, contains('Ananas'));
    expect(titles, contains('Bananen'));
    expect(titles.indexOf('Ananas'), lessThan(titles.indexOf('Bananen')));
  });

  testWidgets('K29: favorites and suggestions show as rows with a plus', (
    tester,
  ) async {
    final app = await pumpShoppingPage(
      tester,
      items: [
        entry('Gurke', isFavorite: true, isArchived: true),
        entry('Milch', isFavorite: true),
      ],
      suggestions: const AsyncData([
        ShoppingSuggestion(name: 'Skyr', isOutOfStock: true),
      ]),
    );
    await openAddLine(tester);

    expect(addLineRow('Gurke'), findsOneWidget);
    expect(addLineRow('Skyr'), findsOneWidget);
    expect(plusIn(addLineRow('Gurke')), findsWidgets);
    expect(plusIn(addLineRow('Skyr')), findsWidgets);
    expect(addLineRow('Milch'), findsNothing, reason: 'already on the list');
    expect(
      find.descendant(of: addLine, matching: find.byType(ActionChip)),
      findsNothing,
      reason: 'rows, not chips',
    );

    await tapAndSettle(tester, addLineRow('Gurke'));

    final cucumber = await app.storedNamed('Gurke');
    expect(cucumber, isNotNull);
    expect(cucumber!.isArchived, isFalse);
    expect(cucumber.quantity, 1);
    expect(addedLabel('Gurke'), findsOneWidget);
    expect(addLineRow('Gurke'), findsNothing, reason: 'leaves the menu');
    expect(addInput, findsOneWidget, reason: 'the line stays open');
  });

  testWidgets('K30: free text is added as typed, under Sonstiges', (
    tester,
  ) async {
    useTallScreen(tester);
    final app = await pumpShoppingPage(tester);
    await openAddLine(tester);
    await typeInAddField(tester, 'ban');

    // The row that takes the text as typed stands last (K27).
    await tapAndSettle(tester, addLineRows.last);
    await closeAddLine(tester);

    expect(await app.storedNamed('ban'), isNotNull);
    expect(find.text('ban'), findsOneWidget);
    expect(shelfHeading('Sonstiges'), findsOneWidget);
    expect(isAbove(tester, shelfHeading('Sonstiges'), find.text('ban')), true);
  });

  group('K56: the search forgives one typo per word', () {
    Future<List<String>> typed(WidgetTester tester, String text) async {
      useTallScreen(tester);
      await pumpShoppingPage(tester);
      await openAddLine(tester);
      await typeInAddField(tester, text);
      return addLineRowTitles(tester);
    }

    testWidgets('K56: Banna finds Bananen', (tester) async {
      expect(await typed(tester, 'Banna'), contains('Bananen'));
    });

    testWidgets('K56: Bonone (two typos) does not find Bananen', (
      tester,
    ) async {
      expect(await typed(tester, 'Bonone'), isNot(contains('Bananen')));
    });

    testWidgets('K56: Gehakte Tomatn finds Gehackte Tomaten', (tester) async {
      expect(
        await typed(tester, 'Gehakte Tomatn'),
        contains('Gehackte Tomaten'),
      );
    });

    testWidgets('K56: Salz stands first, Salat (one off) after it', (
      tester,
    ) async {
      final titles = await typed(tester, 'Salz');
      // The row for exactly this name is the first one, whether it is the
      // known product or the typed text.
      expect(titles.first, anyOf('Salz', '„Salz“ hinzufügen'));
      expect(titles, contains('Salat'));
      expect(titles.indexOf('Salat'), greaterThan(titles.indexOf('Salz')));
      expect(
        titles.indexOf('Salat'),
        lessThan(titles.length - 1),
        reason: 'the typed row still stands below the typo hit',
      );
    });

    testWidgets('K56: Mlich (two swapped letters) finds Milch', (tester) async {
      expect(await typed(tester, 'Mlich'), contains('Milch'));
    });
  });

  group('K57: the add line shows its items as rows only', () {
    Future<void> expectRowsOnly(WidgetTester tester) async {
      expect(addLineRows, findsWidgets);
      for (final row in addLineRows.evaluate()) {
        expect(
          plusIn(find.byWidget(row.widget)),
          findsWidgets,
          reason: 'each row has a plus',
        );
      }
      expect(
        find.descendant(of: addLine, matching: find.byType(ActionChip)),
        findsNothing,
      );
      expect(
        find.descendant(of: addLine, matching: find.byType(FilterChip)),
        findsNothing,
      );
      expect(textIn(addLine, 'Kacheln'), findsNothing);
      expect(
        find.descendant(of: addLine, matching: find.byType(SegmentedButton)),
        findsNothing,
      );
      expect(
        find.descendant(of: addLine, matching: find.byType(ToggleButtons)),
        findsNothing,
      );
      expect(
        find.descendant(
          of: addLine,
          matching: find.byType(ShoppingListEntryTile),
        ),
        findsNothing,
        reason: 'no tiles in the add line',
      );
    }

    testWidgets('K57: with an empty input', (tester) async {
      await pumpShoppingPage(
        tester,
        items: [entry('Kaffee', isFavorite: true, isArchived: true)],
      );
      await openAddLine(tester);
      await expectRowsOnly(tester);
    });

    testWidgets('K57: with mi typed', (tester) async {
      await pumpShoppingPage(tester);
      await openAddLine(tester);
      await typeInAddField(tester, 'mi');
      await expectRowsOnly(tester);
    });
  });
}
