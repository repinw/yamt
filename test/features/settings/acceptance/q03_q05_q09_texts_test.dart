import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';

typedef _T = ({String title, String intro, String notice});

const _T _de = (
  title: 'Quellen',
  intro:
      'Viele Produktdaten und Produktfotos kommen von Open Food Facts, einer '
      'freien Datenbank, an der alle mitschreiben können.',
  notice:
      'Enthält Informationen aus Open Food Facts, verfügbar unter der Open '
      'Database License (ODbL).',
);
const _T _en = (
  title: 'Sources',
  intro:
      'Many product details and product photos come from Open Food Facts, a '
      'free database that anyone can contribute to.',
  notice:
      'Contains information from Open Food Facts, which is made available '
      'here under the Open Database License (ODbL).',
);

const _licences = <String>[
  '', // row 1 shows only its name
  'Open Database License (ODbL) 1.0',
  'Database Contents License (DbCL) 1.0',
  'Creative Commons Attribution-ShareAlike 3.0 (CC BY-SA 3.0)',
];

Finder _sentence(String text) => find.text(text, findRichText: true);

Future<void> _check(
  WidgetTester tester, {
  required String locale,
  required _T t,
}) async {
  // Tall view: the whole page fits without scrolling, so every position
  // below is read at the same scroll offset and the order is a real one.
  await pumpSettings(
    tester,
    fake: FakeUrlLauncher(),
    locale: locale,
    size: const Size(360, 4000),
  );
  await openSources(tester, label: t.title);

  final intro = _sentence(t.intro);
  final notice = _sentence(t.notice);
  await reveal(tester, intro);
  expect(intro, findsOneWidget, reason: 'sentence of Q3');
  expect(notice, findsOneWidget, reason: 'notice of Q4');
  expect(
    tester.getTopLeft(notice).dy,
    greaterThan(tester.getTopLeft(intro).dy),
    reason: 'Q4 below Q3',
  );

  var previous = tester.getTopLeft(notice).dy;
  for (var i = 0; i < sourceRows.length; i++) {
    final title = locale == 'de' ? sourceRows[i].de : sourceRows[i].en;
    final titleFinder = find.text(title);
    await reveal(tester, titleFinder);
    expect(titleFinder, findsOneWidget, reason: 'row ${i + 1} $title');
    final y = tester.getTopLeft(titleFinder).dy;
    expect(
      y,
      greaterThan(previous),
      reason: 'row ${i + 1} below the one before',
    );
    previous = y;
    if (_licences[i].isNotEmpty) {
      expect(
        find.textContaining(_licences[i], findRichText: true),
        findsOneWidget,
        reason: 'full licence name of row ${i + 1}',
      );
    }
  }
  expect(find.textContaining('ODbL 1.0', findRichText: true), findsNothing);

  // Q12, Q13, Q14: second block, in this order, below the first block.
  final plain = _sentence(
    locale == 'de' ? plainFoodsSentence.de : plainFoodsSentence.en,
  );
  final change = _sentence(locale == 'de' ? changeNotice.de : changeNotice.en);
  await reveal(tester, plain);
  expect(plain, findsOneWidget, reason: 'sentence of Q12');
  expect(change, findsOneWidget, reason: 'notice of Q13');
  expect(
    tester.getTopLeft(plain).dy,
    greaterThan(previous),
    reason: 'Q12 below the last row of Q5',
  );
  expect(
    tester.getTopLeft(change).dy,
    greaterThan(tester.getTopLeft(plain).dy),
    reason: 'Q13 below Q12',
  );
  previous = tester.getTopLeft(change).dy;
  for (var i = 0; i < tableRows.length; i++) {
    final row = tableRows[i];
    final titleFinder = find.text(locale == 'de' ? row.de : row.en);
    await reveal(tester, titleFinder);
    expect(titleFinder, findsOneWidget, reason: 'Q14 row ${i + 1}');
    final y = tester.getTopLeft(titleFinder).dy;
    expect(
      y,
      greaterThan(previous),
      reason: 'Q14 row ${i + 1} below the one before',
    );
    previous = y;
    final credit = _sentence(row.detail);
    await reveal(tester, credit);
    expect(credit, findsOneWidget, reason: 'Q14 row ${i + 1} second line');
    expect(
      tester.getTopLeft(credit).dy,
      greaterThan(y),
      reason: 'Q14 row ${i + 1}: second line below the title',
    );
  }
  expect(
    find.textContaining('…', findRichText: true),
    findsNothing,
    reason: 'Q14: no credit cut with an ellipsis',
  );
  expect(
    find.textContaining(
      RegExp('yamt', caseSensitive: false),
      findRichText: true,
    ),
    findsNothing,
    reason: 'Q3: no app name',
  );
}

void main() {
  testWidgets('Q3, Q4, Q5: the page in German', (tester) async {
    await _check(tester, locale: 'de', t: _de);
  });

  testWidgets('Q9: the page in English', (tester) async {
    await _check(tester, locale: 'en', t: _en);
  });

  testWidgets('Q9: settings row and page title read "Sources" in English', (
    tester,
  ) async {
    await pumpSettings(tester, fake: FakeUrlLauncher(), locale: 'en');
    await openSources(tester, label: 'Sources');
    expect(find.text('Sources'), findsOneWidget);
  });
}
