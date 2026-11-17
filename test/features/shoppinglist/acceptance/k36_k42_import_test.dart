import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_import/shopping_import_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';

import 'acceptance_harness.dart';

Map<String, Object?> _line(
  String name,
  int quantity,
  String shelf, {
  String? note,
}) => {'name': name, 'quantity': quantity, 'shelf': shelf, 'note': ?note};

String _answer(
  List<Map<String, Object?>> items, [
  List<String> skipped = const [],
]) => jsonEncode({'items': items, 'skipped': skipped});

final String _pasted = [
  '- 2x Paprika (rot)',
  '- 1 Gurke',
  '- 500 g Hackfleisch',
  '- 1 Dose gehackte Tomaten',
  '- 3 Zwiebeln',
  '- Kreuzkümmel',
  '- Zaubertrank',
].join('\n');

/// What the reader makes of the pasted list of mock 8a.
final String _mockReading = _answer(
  [
    _line('Paprika, rot', 2, 'produce'),
    _line('Gurke', 1, 'produce'),
    _line('Hackfleisch', 1, 'meatFish', note: '500 g'),
    _line('Gehackte Tomaten', 1, 'pantry', note: 'Dose'),
    _line('Zwiebeln', 3, 'produce'),
    _line('Kreuzkümmel', 1, 'pantry'),
    _line('Zaubertrank', 1, 'other'),
  ],
  [
    'Hier ist deine Einkaufsliste für die Woche:',
    '**Gemüse**',
    'Für die Soße:',
  ],
);

Future<ShoppingAcceptance> _openImport(
  WidgetTester tester, {
  required String aiAnswer,
  List<ShoppingListItem> items = const [],
}) async {
  useTallScreen(tester);
  final app = await pumpShoppingPage(tester, items: items, aiAnswer: aiAnswer);
  await tapAndSettle(tester, find.byKey(ShoppingListPageKeys.importButton));
  return app;
}

Future<void> _pasteAndRead(WidgetTester tester) async {
  await tester.enterText(find.byKey(ShoppingImportKeys.textField), _pasted);
  await settle(tester);
  await tapAndSettle(tester, find.byKey(ShoppingImportKeys.readButton));
}

String _row(WidgetTester tester, int index) {
  final row = find.byKey(ShoppingImportKeys.row(index));
  final name = tester
      .widgetList<Text>(
        find.descendant(
          of: find.byKey(ShoppingImportKeys.rowName(index)),
          matching: find.byType(Text),
        ),
      )
      .first
      .data;
  final detail = tester
      .widget<Text>(find.byKey(ShoppingImportKeys.rowDetail(index)))
      .data;
  final quantity = find.descendant(
    of: row,
    matching: find.byKey(ShoppingImportKeys.rowQuantity(index)),
  );
  final count = quantity.evaluate().isEmpty
      ? null
      : tester.widget<Text>(quantity).data;
  return [name, detail, ?count].join(' · ');
}

void main() {
  testWidgets('K36: a pasted list opens the review and adds nothing yet', (
    tester,
  ) async {
    final app = await _openImport(tester, aiAnswer: _mockReading);
    expect(find.text('Liste importieren'), findsOneWidget);
    expect(find.text('Text einfügen'), findsOneWidget);
    expect(
      textIn(find.byKey(ShoppingImportKeys.readButton), 'Mit KI auslesen'),
      findsOneWidget,
    );

    await _pasteAndRead(tester);

    expect(find.text('Erkannte Artikel'), findsOneWidget);
    expect(await app.stored(), isEmpty);
  });

  testWidgets('K38: the text mode says we read the list', (tester) async {
    await _openImport(tester, aiAnswer: _mockReading);

    // Fixed: these words. What stands before or after is not decided.
    expect(
      find.textContaining('Wir lesen Artikel, Mengen und Regale heraus'),
      findsOneWidget,
    );
  });

  testWidgets('K38: the scan mode says I check what was read after the photo', (
    tester,
  ) async {
    await _openImport(tester, aiAnswer: _mockReading);

    await tapAndSettle(tester, find.byKey(ShoppingImportKeys.modeScan));

    expect(find.text('Zettel scannen'), findsWidgets);
    // The words of this sentence are not decided; its meaning is: after the
    // photo I check what was read.
    final sentence = find.byWidgetPredicate((widget) {
      if (widget is! Text) return false;
      final text = (widget.data ?? '').toLowerCase();
      return (text.contains('foto') || text.contains('danach')) &&
          text.contains('prüf') &&
          (text.contains('erkannt') || text.contains('gelesen'));
    }, description: 'a sentence on checking what was read after the photo');
    expect(sentence, findsOneWidget);
  });

  const rows = <int, String>{
    0: 'Paprika, rot · Obst & Gemüse · 2×',
    1: 'Gurke · Obst & Gemüse · 1×',
    2: 'Hackfleisch · Fleisch & Fisch · Notiz: 500 g · 1×',
    3: 'Gehackte Tomaten · Trockenware · Notiz: Dose · 1×',
    4: 'Zwiebeln · Obst & Gemüse · 3×',
    5: 'Kreuzkümmel · Trockenware · 1×',
    6: 'Zaubertrank · Nicht im Katalog · kommt unter Sonstiges · 1×',
  };
  for (final MapEntry(key: index, value: expected) in rows.entries) {
    testWidgets('K39: review row ${index + 1} reads "$expected"', (
      tester,
    ) async {
      await _openImport(tester, aiAnswer: _mockReading);
      await _pasteAndRead(tester);

      expect(_row(tester, index), expected);
    });
  }

  testWidgets('K39: lines that are no product are listed as overlooked', (
    tester,
  ) async {
    await _openImport(tester, aiAnswer: _mockReading);
    await _pasteAndRead(tester);

    final skipped = find.byKey(ShoppingImportKeys.skipped);
    expect(textIn(skipped, '3 Zeilen überlesen:'), findsOneWidget);
    expect(
      textIn(skipped, 'Hier ist deine Einkaufsliste für die Woche:'),
      findsOneWidget,
    );
    expect(textIn(skipped, '**Gemüse**'), findsOneWidget);
    expect(textIn(skipped, 'Für die Soße:'), findsOneWidget);
    expect(find.byKey(ShoppingImportKeys.row(7)), findsNothing);
  });

  testWidgets('K40: something already on the list starts deselected', (
    tester,
  ) async {
    await _openImport(
      tester,
      aiAnswer: _answer([_line('Milch', 1, 'chilled')]),
      items: [entry('Milch', quantity: 2)],
    );
    await _pasteAndRead(tester);

    expect(
      tester
          .widget<Checkbox>(find.byKey(ShoppingImportKeys.rowCheckbox(0)))
          .value,
      isFalse,
    );
    expect(
      textIn(
        find.byKey(ShoppingImportKeys.row(0)),
        'Steht schon auf der Liste (2×)',
      ),
      findsOneWidget,
    );
    expect(find.text('+1 dazu'), findsNothing);

    await tapAndSettle(tester, find.byKey(ShoppingImportKeys.rowCheckbox(0)));

    expect(find.text('+1 dazu'), findsOneWidget);
  });

  testWidgets('K41: only the selected rows go on the list', (tester) async {
    final names = [
      'Artikel A',
      'Artikel B',
      'Artikel C',
      'Artikel D',
      'Artikel E',
      'Artikel F',
      'Artikel G',
      'Artikel H',
    ];
    final app = await _openImport(
      tester,
      aiAnswer: _answer([
        for (final (i, name) in names.indexed)
          _line(name, i == 1 ? 3 : 1, 'pantry', note: i == 2 ? '500 g' : null),
      ]),
    );
    await _pasteAndRead(tester);
    expect(find.text('8 Artikel gefunden'), findsWidgets);

    await tapAndSettle(tester, find.byKey(ShoppingImportKeys.rowCheckbox(7)));
    await tapAndSettle(tester, find.text('7 Artikel auf die Liste'));

    final stored = await app.stored();
    expect(stored.map((item) => item.name).toSet(), {
      for (final name in names.take(7)) name,
    });
    expect(stored.firstWhere((item) => item.name == 'Artikel B').quantity, 3);
    expect(stored.firstWhere((item) => item.name == 'Artikel C').note, '500 g');
    expect(stored.any((item) => item.name == 'Artikel H'), isFalse);
  });

  testWidgets('K42: a name can be changed in the review', (tester) async {
    final app = await _openImport(tester, aiAnswer: _mockReading);
    await _pasteAndRead(tester);

    await tapAndSettle(tester, find.byKey(ShoppingImportKeys.rowName(0)));
    await tester.enterText(
      find.byKey(ShoppingImportKeys.renameField),
      'Paprika',
    );
    await settle(tester);
    await tapAndSettle(tester, find.byKey(ShoppingImportKeys.renameSave));
    await tapAndSettle(tester, find.byKey(ShoppingImportKeys.addButton));

    expect(await app.storedNamed('Paprika'), isNotNull);
    expect(await app.storedNamed('Paprika, rot'), isNull);
  });

  testWidgets(
    'K39: an imported product the catalog does not know lands under Sonstiges',
    (tester) async {
      final app = await _openImport(
        tester,
        aiAnswer: _answer([_line('Zaubertrank', 1, 'other')]),
      );
      await _pasteAndRead(tester);
      await tapAndSettle(tester, find.byKey(ShoppingImportKeys.addButton));

      expect(await app.storedNamed('Zaubertrank'), isNotNull);
      expect(shelfHeading('Sonstiges'), findsOneWidget);
      expect(
        isAbove(tester, shelfHeading('Sonstiges'), find.text('Zaubertrank')),
        true,
      );
    },
  );
}
