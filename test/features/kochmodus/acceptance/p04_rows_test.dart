import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

import '../kochmodus_fixtures.dart';
import 'vorbereiten_harness.dart';

// P4: the rows under "Alle Zutaten" on "Vorbereiten": second line and state.

CookRun _run() => vorbereitenRun([
  pickedLine('hack', '500 g Rinderhack', 'hack', 400, own: 400),
  pickedLine('reis', '240 g Reis (roh)', 'reis', 240),
  pickedLine('kohl', '800 g Spitzkohl', 'china', 800),
  textLine('zwiebel', '1 Zwiebel'),
  textLine('paprika', '2 TL Paprikapulver'),
  textLine('kuemmel', '1 TL Kümmel', settlement: const LineIgnored()),
  textLine('hefe', '1 Päckchen Hefe', settlement: const LineShopping()),
  textLine('honig', '1 EL Honig'),
]).withNotWeighed('paprika');

Future<Vorbereiten> _open(WidgetTester tester, {CookRun? run}) =>
    Vorbereiten.open(
      tester,
      run: run ?? _run(),
      stock: [
        food('hack', 'Rinderhack', 1000),
        food('reis', 'Reis', 1000),
        food('china', 'Chinakohl', 1000),
      ],
    );

void main() {
  testWidgets('P4: a picked row with a changed amount says "Im Rezept 500 g" '
      'and "bereit"', (tester) async {
    final v = await _open(tester);

    final texts = v.textsOf(v.row('hack'));
    expect(texts, contains('Im Rezept 500 g'));
    expect(texts, contains('bereit'));
    expect(texts, isNot(contains('da')));
  });

  testWidgets('P4: a picked row of the recipe amount says "bereit", no '
      '"Im Rezept"', (tester) async {
    final v = await _open(tester);

    final texts = v.textsOf(v.row('reis'));
    expect(texts, contains('bereit'));
    expect(texts, isNot(contains('da')));
    expect(texts.where((text) => text.startsWith('Im Rezept')), isEmpty);
  });

  testWidgets('P4: a swapped row says "statt Spitzkohl" and "bereit"', (
    tester,
  ) async {
    final v = await _open(tester, run: _run().withSwap('kohl', 'Chinakohl'));

    final texts = v.textsOf(v.row('kohl'));
    expect(texts, contains('statt Spitzkohl'));
    expect(texts, contains('bereit'));
  });

  testWidgets('P4: the states "offen", "nicht gewogen", "weggelassen" and '
      '"im Einkauf"', (tester) async {
    final v = await _open(tester);

    expect(v.textsOf(v.row('zwiebel')), contains('offen'));
    expect(v.textsOf(v.row('paprika')), contains('nicht gewogen'));
    expect(v.textsOf(v.row('kuemmel')), contains('weggelassen'));
    expect(v.textsOf(v.row('hefe')), contains('im Einkauf'));
  });

  testWidgets('P4, P48: only the answered rows have an arrow on '
      '"Vorbereiten"', (tester) async {
    final v = await _open(tester);

    for (final id in ['hack', 'kohl', 'paprika', 'kuemmel']) {
      expect(find.byKey(rowArrowKey(id)), findsOneWidget, reason: id);
    }
    for (final id in ['zwiebel', 'honig']) {
      expect(find.byKey(rowArrowKey(id)), findsNothing, reason: id);
    }
    expect(v.row('hack'), findsOneWidget);
  });

  testWidgets('P4: a tap on an open row brings its line onto the card', (
    tester,
  ) async {
    final v = await _open(tester);
    expect(v.flat(v.card), contains('Zwiebel'));

    await v.tapRow('honig');

    expect(v.flat(v.card), contains('Honig'));
    expect(v.flat(v.card), isNot(contains('Zwiebel')));
  });

  testWidgets('P4: a tap on an answered row opens the sheet of the line', (
    tester,
  ) async {
    final v = await _open(tester);

    await v.tapRow('hack');

    expect(v.sheet, findsOneWidget);
    expect(
      find.descendant(of: v.sheet, matching: find.text('Auswahl zurücknehmen')),
      findsOneWidget,
    );
  });
}
