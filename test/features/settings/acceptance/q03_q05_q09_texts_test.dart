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
  await pumpSettings(tester, fake: FakeUrlLauncher(), locale: locale);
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
