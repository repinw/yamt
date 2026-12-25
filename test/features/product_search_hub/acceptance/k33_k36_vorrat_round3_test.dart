// K33 (S81), K34, K35, K36 (S78, S84), K56 and K60 in the way in Vorrat,
// round 3 of #940: a food made only for eating asks how much, a tap on a
// choice collects at once, "Hinzufügen" instead of "Dazunehmen", whole
// kilograms and litres read "kg" and "l", and the old number is selected.
import 'package:flutter_test/flutter_test.dart';

import 'collect_scenario.dart';
import 'generic_scenario.dart';
import 'round3_harness.dart';
import 'search_hub_scenario.dart';

Future<Round3App> _openVorrat(WidgetTester tester) async {
  final foods = [serverApfel, serverMehl, serverMilchFettarm];
  return await openRound3(
    tester,
    ways['Vorrat']!,
    off: await serverWith(
      eaten: foods,
      raw: foods,
      perWord: true,
      hits: [
        hit(
          'Magerquark',
          brand: 'Milbona',
          size: '250 g',
          nutrition: fullLabel(67),
        ),
      ],
    ),
  );
}

void main() {
  searchTest('K33 (S81, K54): "Zuletzt" "Birne", Babylove, made only for '
      'eating (pack 190 g on the server, 100 g eaten): the plus asks '
      '"Wie viel Birne?", never "1 Packung, 100 g"', (tester) async {
    // The food comes to "Zuletzt" the real way: eaten in Essen with the plus.
    final eaten = await openRound3(
      tester,
      essenSnack,
      hits: [
        hit(
          'Birne',
          brand: 'Babylove',
          size: '190 g',
          nutrition: fullLabel(62),
        ),
      ],
    );
    await typeAndCollect(tester, 'Birne', 'Babylove');
    await tester.tap(find.text('Ins Tagebuch'));
    await settle(tester);
    expect(eaten.diary.entries.map((e) => e.name), ['Birne']);

    await openRound3(
      tester,
      ways['Vorrat']!,
      vorratRepo: eaten.vorrat,
      hits: [
        hit(
          'Birne',
          brand: 'Babylove',
          size: '190 g',
          nutrition: fullLabel(62),
        ),
      ],
    );
    await settle(tester);
    expect(plusLike('Birne'), findsOneWidget, reason: '"Zuletzt" shows it');
    await tester.tap(plusLike('Birne'));
    await settle(tester);
    expect(find.text('Wie viel Birne?'), findsOneWidget);
    expect(textWithAnySpace('1 Packung, 100 g'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('Liste öffnen')), findsNothing);
  });

  searchTest('K36 (S78): the sheet says "Hinzufügen", never "Dazunehmen"; '
      'it cannot be tapped while the field is empty or 0', (tester) async {
    await _openVorrat(tester);
    await typeAndCollect(tester, 'Mehl', 'Mehl');
    expect(find.text('Wie viel Mehl?'), findsOneWidget);
    expect(find.text('Hinzufügen'), findsOneWidget);
    expect(find.text('Dazunehmen'), findsNothing, reason: 'must not');
    expect(buttonEnabled(tester, find.text('Hinzufügen')), isFalse);
    await typeInSheet(tester, '0');
    expect(buttonEnabled(tester, find.text('Hinzufügen')), isFalse);
    await typeInSheet(tester, '750');
    expect(buttonEnabled(tester, find.text('Hinzufügen')), isTrue);
  });

  final choices = <String, String>{'500 g': '500 g', '1 kg': '1 kg'};
  for (final entry in choices.entries) {
    searchTest('K36 (S84): a tap on "${entry.key}" collects Mehl at once and '
        'closes the sheet', (tester) async {
      await _openVorrat(tester);
      await typeAndCollect(tester, 'Mehl', 'Mehl');
      await tester.tap(find.text(entry.key));
      await settle(tester);
      expect(find.text('Wie viel Mehl?'), findsNothing, reason: 'closed');
      expect(barOf(1), findsWidgets, reason: 'collected at once');
      expect(find.text(entry.value), findsOneWidget, reason: 'the bar');
    });
  }

  searchTest('K36 (S78): a typed 750 and "Hinzufügen" collect Mehl, 750 g', (
    tester,
  ) async {
    await _openVorrat(tester);
    await typeAndCollect(tester, 'Mehl', 'Mehl');
    await typeInSheet(tester, '750');
    await tester.tap(find.text('Hinzufügen'));
    await settle(tester);
    expect(barOf(1), findsWidgets);
    expect(find.text('750 g'), findsOneWidget);
  });

  searchTest('K36 (S84, K60): a food per 100 ml: the choices are "500 ml" and '
      '"1 l"; a tap on "1 l" collects 1 l at once', (tester) async {
    await _openVorrat(tester);
    await typeSearch(tester, 'Milch');
    await tester.tap(plusLike('Milch'));
    await settle(tester);
    expect(find.textContaining('Wie viel Milch'), findsOneWidget);
    expect(find.text('500 ml'), findsOneWidget);
    expect(find.text('1 l'), findsOneWidget);
    expect(find.text('1000 ml'), findsNothing, reason: 'K60');
    await tester.tap(find.text('1 l'));
    await settle(tester);
    expect(barOf(1), findsWidgets, reason: 'collected at once');
    expect(find.textContaining('Wie viel Milch'), findsNothing);
    await openList(tester, 1);
    expect(find.text('1 l'), findsOneWidget, reason: 'the list');
    expect(find.text('1000 ml'), findsNothing);
  });

  // (typed amount in the sheet, how the bar's line 2 and the list read it)
  final reads = <int, String>{
    999: '999 g',
    1250: '1250 g',
    1500: '1500 g',
    2000: '2 kg',
  };
  for (final entry in reads.entries) {
    searchTest('K60: ${entry.key} g of Mehl in the Vorrat read '
        '"${entry.value}" in the bar and in the list', (tester) async {
      await _openVorrat(tester);
      await typeAndCollect(tester, 'Mehl', 'Mehl');
      await typeInSheet(tester, '${entry.key}');
      await tester.tap(find.text('Hinzufügen'));
      await settle(tester);
      expect(find.text(entry.value), findsOneWidget, reason: 'the bar');
      if (entry.value != '${entry.key} g') {
        expect(find.text('${entry.key} g'), findsNothing, reason: 'K60');
      }
      await openList(tester, 1);
      expect(find.text(entry.value), findsOneWidget, reason: 'the list');
    });
  }

  searchTest('K34/K60: Mehl 1000 g reads "1 kg" in the list, not "1000 g"', (
    tester,
  ) async {
    await _openVorrat(tester);
    await typeAndCollect(tester, 'Mehl', 'Mehl');
    await tester.tap(find.text('1 kg'));
    await settle(tester);
    await openList(tester, 1);
    expect(find.text('1 kg'), findsOneWidget);
    expect(find.text('1000 g'), findsNothing, reason: 'was "1000 g"');
  });

  searchTest('K56: the amount sheet of a food counted in pieces opens with '
      'the old number selected: 6 Stück, a typed 3 gives 3 Stück', (
    tester,
  ) async {
    await _openVorrat(tester);
    await typeAndCollect(tester, 'Apfel', 'Apfel');
    await openList(tester, 1);
    await tester.tap(find.bySemanticsLabel('Anzahl Apfel ändern'));
    await settle(tester);
    await typeInSheet(tester, '6');
    await tester.tap(find.text('Übernehmen'));
    await settle(tester);
    expect(find.text('6 Stück'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Anzahl Apfel ändern'));
    await settle(tester);
    final field = sheetField(tester);
    expect(field.text, '6');
    expect(
      (field.selection.start, field.selection.end),
      (0, 1),
      reason: 'the old number is selected',
    );
    await typeLikeAKeyboard(tester, '3');
    expect(sheetField(tester).text, '3', reason: 'not "63"');
    await tester.tap(find.text('Übernehmen'));
    await settle(tester);
    expect(find.text('3 Stück'), findsOneWidget);
  });

  searchTest('K56: the sheet of a pack opens with the old number selected: '
      '2 Packungen, a typed 1 gives 1 Packung', (tester) async {
    await _openVorrat(tester);
    await typeAndCollect(tester, 'quark', 'Magerquark Milbona');
    await openList(tester, 1);
    await tester.tap(find.bySemanticsLabel(RegExp('^Anzahl .* ändern')));
    await settle(tester);
    await typeInSheet(tester, '2');
    await tester.tap(find.text('Übernehmen'));
    await settle(tester);
    expect(find.text('2 Packungen'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel(RegExp('^Anzahl .* ändern')));
    await settle(tester);
    final field = sheetField(tester);
    expect(field.text, '2');
    expect(
      (field.selection.start, field.selection.end),
      (0, 1),
      reason: 'the old number is selected',
    );
    await typeLikeAKeyboard(tester, '1');
    expect(sheetField(tester).text, '1', reason: 'not "21"');
    await tester.tap(find.text('Übernehmen'));
    await settle(tester);
    expect(find.text('1 Packung'), findsOneWidget);
  });
}
