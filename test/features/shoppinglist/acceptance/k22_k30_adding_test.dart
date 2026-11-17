import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';

import 'acceptance_harness.dart';

List<String> _titlesWith(WidgetTester tester, String part) => [
  for (final title in addSheetRowTitles(tester))
    if (title.toLowerCase().contains(part.toLowerCase())) title,
];

/// All texts of each hit row of the add sheet, joined, one string per row.
List<String> _rowTexts(WidgetTester tester) => [
  for (final tile
      in find
          .descendant(of: addSheet, matching: find.byType(ListTile))
          .evaluate())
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
  testWidgets('K22: the add sheet stays open and lists what was added', (
    tester,
  ) async {
    final app = await pumpShoppingPage(tester);
    await openAddSheet(tester);

    await typeAndSubmit(tester, 'Bananen');
    await typeAndSubmit(tester, 'Skyr');

    expect(addSheet, findsOneWidget);
    expect(find.byKey(ShoppingListPageKeys.addSheetField), findsOneWidget);
    expect(find.textContaining('Gerade hinzugefügt'), findsOneWidget);
    expect(find.byKey(ShoppingListPageKeys.addSheetAdded(0)), findsOneWidget);
    expect(find.byKey(ShoppingListPageKeys.addSheetAdded(1)), findsOneWidget);
    expect(textIn(addSheet, 'Bananen'), findsOneWidget);
    expect(textIn(addSheet, 'Skyr'), findsOneWidget);
    expect(await app.storedNamed('Bananen'), isNotNull);
    expect(await app.storedNamed('Skyr'), isNotNull);
  });

  testWidgets('K23: a chip under Gerade hinzugefügt takes the add back', (
    tester,
  ) async {
    final app = await pumpShoppingPage(tester);
    await openAddSheet(tester);
    await typeAndSubmit(tester, '6 Bananen');
    expect(await app.storedNamed('Bananen'), isNotNull);

    await tapAndSettle(
      tester,
      find.byKey(ShoppingListPageKeys.addSheetAdded(0)),
    );

    expect(await app.storedNamed('Bananen'), isNull);
    expect(find.byKey(ShoppingListPageKeys.addSheetAdded(0)), findsNothing);
  });

  testWidgets('K24: Fertig closes the add sheet and the list shows the adds', (
    tester,
  ) async {
    await pumpShoppingPage(tester);
    await openAddSheet(tester);
    await typeAndSubmit(tester, 'Bananen');

    await tapAndSettle(
      tester,
      find.byKey(ShoppingListPageKeys.addSheetDoneButton),
    );

    expect(find.byKey(ShoppingListPageKeys.addSheetField), findsNothing);
    expect(find.text('Bananen'), findsOneWidget);
  });

  testWidgets('K25: "2 mi" is quantity 2 and search term mi', (tester) async {
    await pumpShoppingPage(tester);
    await openAddSheet(tester);

    await typeInAddField(tester, '2 mi');

    expect(find.text('Menge erkannt: 2×'), findsOneWidget);
    // Each hit adds two: its add button shows "2×" (the plus before it may be
    // a character or an icon, the criterion does not fix it).
    final milkHit = find.widgetWithText(ListTile, 'Milch');
    expect(milkHit, findsOneWidget);
    expect(
      find.descendant(of: milkHit, matching: find.textContaining('2×')),
      findsOneWidget,
    );
    final typedRow = find.byKey(ShoppingListPageKeys.addSheetNewEntry);
    expect(textIn(typedRow, '„mi“ hinzufügen'), findsOneWidget);
  });

  testWidgets('K25: "2 mi", a tap on the hit Milch adds Milch twice', (
    tester,
  ) async {
    final app = await pumpShoppingPage(tester);
    await openAddSheet(tester);
    await typeInAddField(tester, '2 mi');

    await tapAndSettle(tester, find.widgetWithText(ListTile, 'Milch'));

    final milk = await app.storedNamed('Milch');
    expect(milk, isNotNull);
    expect(milk!.quantity, 2);
  });

  testWidgets('K25: "2 Milch" adds Milch with quantity 2', (tester) async {
    final app = await pumpShoppingPage(tester);
    await openAddSheet(tester);

    await typeAndSubmit(tester, '2 Milch');

    final milk = await app.storedNamed('Milch');
    expect(milk, isNotNull);
    expect(milk!.quantity, 2);
  });

  testWidgets('K25: "ban" has no recognized quantity', (tester) async {
    await pumpShoppingPage(tester);
    await openAddSheet(tester);

    await typeInAddField(tester, 'ban');

    expect(find.textContaining('Menge erkannt'), findsNothing);
    expect(
      textIn(
        find.byKey(ShoppingListPageKeys.addSheetNewEntry),
        '„ban“ hinzufügen',
      ),
      findsOneWidget,
    );
    expect(_titlesWith(tester, 'Bananen'), isNotEmpty);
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
    await openAddSheet(tester);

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
      await openAddSheet(tester);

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
    await openAddSheet(tester);

    await typeInAddField(tester, 'Miso');

    _expectRowWith(tester, ['Im Vorrat aufgebraucht']);
  });

  testWidgets('K26: a catalog hit shows its shelf', (tester) async {
    await pumpShoppingPage(tester);
    await openAddSheet(tester);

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
    await openAddSheet(tester);

    await typeInAddField(tester, 'mi');

    final titles = addSheetRowTitles(tester);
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
    await openAddSheet(tester);

    await typeInAddField(tester, 'ban');

    expect(addSheetRowTitles(tester).first, 'Bananen');
  });

  testWidgets('K27: "an" does not find Bananen (inside the word, 2 letters)', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpShoppingPage(tester);
    await openAddSheet(tester);

    await typeInAddField(tester, 'an');

    expect(_titlesWith(tester, 'Bananen'), isEmpty);
  });

  testWidgets('K27: "ana" finds Bananen (inside the word, 3 letters)', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpShoppingPage(tester);
    await openAddSheet(tester);

    await typeInAddField(tester, 'ana');

    expect(addSheetRowTitles(tester), contains('Bananen'));
  });

  testWidgets('K27: "ana" lists Ananas above Bananen', (tester) async {
    useTallScreen(tester);
    await pumpShoppingPage(tester);
    await openAddSheet(tester);

    await typeInAddField(tester, 'ana');

    final titles = addSheetRowTitles(tester);
    expect(titles, contains('Ananas'));
    expect(titles, contains('Bananen'));
    expect(titles.indexOf('Ananas'), lessThan(titles.indexOf('Bananen')));
  });

  testWidgets('K28: Mehr aus chips offer more items of the shelf', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpShoppingPage(tester);
    await openAddSheet(tester);

    await typeInAddField(tester, 'ban');

    expect(find.text('Mehr aus Obst & Gemüse'), findsOneWidget);
    final chips = find.descendant(
      of: addSheet,
      matching: find.byType(ActionChip),
    );
    expect(chips.evaluate().length, greaterThanOrEqualTo(3));
  });

  testWidgets('K29: favorites show as chips and a tap adds the item', (
    tester,
  ) async {
    final app = await pumpShoppingPage(
      tester,
      items: [
        entry('Kaffee', isFavorite: true, isArchived: true),
        entry('Butter', isFavorite: true, isArchived: true),
      ],
    );
    await openAddSheet(tester);

    expect(textIn(addSheet, 'Favoriten'), findsOneWidget);
    expect(find.widgetWithText(ActionChip, 'Kaffee'), findsOneWidget);
    expect(find.widgetWithText(ActionChip, 'Butter'), findsOneWidget);

    await tapAndSettle(tester, find.widgetWithText(ActionChip, 'Kaffee'));

    final coffee = await app.storedNamed('Kaffee');
    expect(coffee, isNotNull);
    expect(coffee!.isArchived, isFalse);
  });

  testWidgets('K30: free text is added as typed, under Sonstiges', (
    tester,
  ) async {
    useTallScreen(tester);
    final app = await pumpShoppingPage(tester);
    await openAddSheet(tester);
    await typeInAddField(tester, 'ban');

    await tapAndSettle(
      tester,
      find.byKey(ShoppingListPageKeys.addSheetNewEntry),
    );
    await tapAndSettle(
      tester,
      find.byKey(ShoppingListPageKeys.addSheetDoneButton),
    );

    expect(await app.storedNamed('ban'), isNotNull);
    expect(find.text('ban'), findsOneWidget);
    expect(shelfHeading('Sonstiges'), findsOneWidget);
    expect(isAbove(tester, shelfHeading('Sonstiges'), find.text('ban')), true);
  });

  group('K56: the search forgives one typo per word', () {
    Future<List<String>> typed(WidgetTester tester, String text) async {
      useTallScreen(tester);
      await pumpShoppingPage(tester);
      await openAddSheet(tester);
      await typeInAddField(tester, text);
      return addSheetRowTitles(tester);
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

  testWidgets('K57: the add sheet has no switch between Kacheln and Liste', (
    tester,
  ) async {
    await pumpShoppingPage(tester);
    await openAddSheet(tester);

    expect(textIn(addSheet, 'Kacheln'), findsNothing);
    expect(textIn(addSheet, 'Liste'), findsNothing);
    expect(
      find.descendant(
        of: addSheet,
        matching: find.byWidgetPredicate((widget) => widget is SegmentedButton),
      ),
      findsNothing,
    );
    expect(
      find.descendant(of: addSheet, matching: find.byType(ToggleButtons)),
      findsNothing,
    );
  });
}
