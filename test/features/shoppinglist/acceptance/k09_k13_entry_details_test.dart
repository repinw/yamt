// Source: K9, K10, K12 and K13 of lib/features/shoppinglist/CRITERIA.md (as
// changed 2026-12-22, issue #1068): the details sheet opens by a tap on a tile
// of "Zuhause". K11 is retired.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'acceptance_harness.dart';

Finder get _sheet => find.byType(BottomSheet);

final _plusIcons = <IconData>{
  Icons.add,
  Icons.add_circle_outline,
  Icons.add_rounded,
};
final _minusIcons = <IconData>{
  Icons.remove,
  Icons.remove_circle_outline,
  Icons.remove_rounded,
};

Finder _iconButton(Set<IconData> icons) => find.descendant(
  of: _sheet,
  matching: find.byWidgetPredicate(
    (widget) => widget is Icon && icons.contains(widget.icon),
  ),
);

Future<ShoppingAcceptance> _openMilkDetails(
  WidgetTester tester, {
  String? brand,
  int quantity = 2,
  bool isFavorite = false,
  int repeatEveryDays = 0,
  int repeatQuantity = 1,
  DateTime? nextDueDate,
}) async {
  final app = await pumpListPage(
    tester,
    stored: [
      storedEntry(
        'Milch',
        brand: brand,
        quantity: quantity,
        isFavorite: isFavorite,
        repeatEveryDays: repeatEveryDays,
        repeatQuantity: repeatQuantity,
        nextDueDate: nextDueDate,
      ),
    ],
  );
  await openEntrySheet(tester, 'Milch');
  return app;
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('K9: a tap on a tile opens the details of an entry', (
    tester,
  ) async {
    await _openMilkDetails(tester, brand: 'Berchtesgadener');

    expect(_sheet, findsOneWidget);
    expect(textIn(_sheet, 'Milch'), findsOneWidget);
    expect(textIn(_sheet, 'Berchtesgadener'), findsOneWidget);
    expect(
      tester.widget<Text>(keyed('shopping_list_sheet_quantity')).data,
      '2',
      reason: 'the quantity 2 stands in the sheet',
    );
    expect(_iconButton(_minusIcons), findsOneWidget);
    expect(_iconButton(_plusIcons), findsOneWidget);
    expect(keyed('shopping_list_sheet_note_field'), findsOneWidget);
    expect(textIn(_sheet, 'Regelmäßig kaufen'), findsOneWidget);
    expect(textIn(_sheet, 'Als Favorit speichern'), findsOneWidget);
    expect(textIn(_sheet, 'Von der Liste nehmen'), findsOneWidget);
    expect(textIn(_sheet, 'Fertig'), findsOneWidget);
    expect(keyed('shopping_list_sheet_done'), findsOneWidget);
  });

  testWidgets('K9: no "In den Wagen" and no row "Regal" in the sheet', (
    tester,
  ) async {
    await _openMilkDetails(tester, brand: 'Berchtesgadener');

    expect(_sheet, findsOneWidget);
    expect(textIn(_sheet, 'In den Wagen'), findsNothing);
    expect(textIn(_sheet, 'Regal'), findsNothing);
    expect(textIn(_sheet, 'Kühlregal'), findsNothing);
  });

  testWidgets('K10: plus in the details raises the quantity on sheet and '
      'tile', (tester) async {
    await _openMilkDetails(tester, brand: 'Berchtesgadener');

    await tester.tap(_iconButton(_plusIcons));
    await settle(tester);

    expect(
      tester.widget<Text>(keyed('shopping_list_sheet_quantity')).data,
      '3',
    );
    expect(paragraphTexts(tester, homeTile('Milch')), contains('3×'));
  });

  testWidgets('K12: Von der Liste nehmen removes the entry, also from '
      '"Zuletzt verwendet"', (tester) async {
    final app = await pumpListPage(tester, stored: [storedEntry('Eier')]);
    await openEntrySheet(tester, 'Eier');

    await tester.tap(find.text('Von der Liste nehmen'));
    await settle(tester);
    // K96: the question comes first; its row takes the entry off the list.
    await tapDeed(tester);
    await settle(tester);

    expect(homeTile('Eier'), findsNothing);
    final stillThere = (await app.stored()).where((item) => item.isOpen);
    expect(stillThere, isEmpty);
    expect(trayNames(tester), isNot(contains('Eier')));
  });

  testWidgets('K13: the button Als Favorit speichern, without the old '
      'sentence', (tester) async {
    await _openMilkDetails(tester);

    expect(textIn(_sheet, 'Als Favorit speichern'), findsOneWidget);
    expect(
      textIn(_sheet, 'Bleibt gespeichert, auch wenn die Liste leer ist'),
      findsNothing,
    );
  });

  const intervalRows = <(int, String)>[
    (1, 'jeden Tag'),
    (7, 'jede Woche'),
    (10, 'alle 10 Tage'),
    (14, 'alle 2 Wochen'),
    (28, 'alle 4 Wochen'),
    (365, 'alle 365 Tage'),
  ];
  for (final (days, words) in intervalRows) {
    testWidgets('K13: $days days stored: the row reads "$words", with '
        '"2 Stück" and "17.11."', (tester) async {
      await _openMilkDetails(
        tester,
        repeatEveryDays: days,
        repeatQuantity: 2,
        nextDueDate: DateTime(2026, 11, 17),
      );

      expect(textIn(_sheet, 'Regelmäßig kaufen'), findsWidgets);
      // Fixed: the three parts. Capitals, separators and layout are not.
      final all = paragraphTexts(tester, _sheet).join(' | ').toLowerCase();
      expect(all, contains('2 stück'));
      expect(all, contains(words.toLowerCase()));
      expect(all, contains('17.11.'));
      // Must not: the old "alle N Tage" for 1, 7, 14, 28 days.
      for (final wrong in ['alle 1 tage', 'alle 7 tage', 'alle 14 tage']) {
        expect(all, isNot(contains(wrong)), reason: 'must not read "$wrong"');
      }
      expect(all, isNot(contains('alle 28 tage')));
      expect(textIn(_sheet, 'Als Favorit speichern'), findsOneWidget);
    });
  }

  testWidgets('K13: "2 Stück", "alle 2 Wochen" and "17.11." never break '
      'across two lines on a narrow phone', (tester) async {
    await pumpListPage(
      tester,
      width: 320,
      stored: [
        storedEntry(
          'Milch',
          quantity: 2,
          repeatEveryDays: 14,
          repeatQuantity: 2,
          nextDueDate: DateTime(2026, 11, 17),
        ),
      ],
    );
    await openEntrySheet(tester, 'Milch');

    for (final part in ['2 Stück', 'alle 2 Wochen', '17.11.']) {
      final holder = paragraphWhere(
        (words) => words.toLowerCase().contains(part.toLowerCase()),
        within: _sheet,
        description: 'one paragraph that holds "$part" whole',
      );
      expect(holder, findsWidgets, reason: '"$part" stands in one text');
      final words = plainWords(
        tester.widget<RichText>(holder.first).text.toPlainText(),
      );
      final real = RegExp(
        RegExp.escape(part),
        caseSensitive: false,
      ).firstMatch(words)!.group(0)!;
      expectPartsOnOneLine(tester, holder.first, [real]);
    }
  });

  for (final (scale, together) in [
    (1.0, 'Nächster Termin: 2.1.'),
    (2.0, 'Termin: 2.1.'),
  ]) {
    testWidgets('K13: "$together" stays on one line at text size $scale', (
      tester,
    ) async {
      await pumpListPage(
        tester,
        stored: [
          storedEntry(
            'Milch',
            repeatEveryDays: 10,
            repeatQuantity: 2,
            nextDueDate: DateTime(2027, 1, 2),
          ),
        ],
        textScale: scale,
      );
      await openEntrySheet(tester, 'Milch');

      final summary = paragraphWhere(
        (words) => words.contains('Termin: 2.1.'),
        within: _sheet,
      );
      final lines = paintedLines(tester, summary).map(plainWords).toList();
      expect(
        lines.where((line) => line.contains(together)),
        hasLength(1),
        reason: '$lines',
      );
    });
  }
}
