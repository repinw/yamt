import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';

/// Rows 1 to 3 of Q14: the plain title, the old proper name that must no
/// longer be a title, and the name and version the credit keeps.
typedef _Row = ({
  String de,
  String en,
  String properName,
  List<String> inCredit,
});

const _rows = <_Row>[
  (
    de: 'Deutsche Nährwerttabelle',
    en: 'German nutrition table',
    properName: 'Bundeslebensmittelschlüssel (BLS) 4.0',
    inCredit: ['Bundeslebensmittelschlüssel (BLS)', 'Version 4.0'],
  ),
  (
    de: 'Norwegische Portionsgrößen',
    en: 'Norwegian portion sizes',
    properName: 'Matvaretabellen',
    inCredit: ['Matvaretabellen'],
  ),
  (
    de: 'Niederländische Portionsgrößen',
    en: 'Dutch portion sizes',
    properName: 'Portie-online 2026/2.1',
    inCredit: ['Portie-online versie 2026/2.1'],
  ),
];

void main() {
  for (final (locale, pageTitle) in [('de', 'Quellen'), ('en', 'Sources')]) {
    testWidgets('Q16: the table rows have plain titles ($locale)', (
      tester,
    ) async {
      // Tall view: the whole page is built, so "finds nothing" means nothing.
      await pumpSettings(
        tester,
        fake: FakeUrlLauncher(),
        locale: locale,
        size: const Size(360, 4000),
      );
      await openSources(tester, label: pageTitle);

      for (final row in _rows) {
        final title = locale == 'de' ? row.de : row.en;
        expect(find.text(title), findsOneWidget, reason: 'title $title');
        expect(
          find.text(row.properName),
          findsNothing,
          reason: '${row.properName} is still a title',
        );
        // Once on the page: in the credit line, nowhere else.
        for (final part in row.inCredit) {
          expect(
            find.textContaining(part, findRichText: true),
            findsOneWidget,
            reason: 'credit of $title keeps "$part"',
          );
        }
        final credit = find.textContaining(
          row.inCredit.first,
          findRichText: true,
        );
        expect(
          tester.getTopLeft(credit).dy,
          greaterThan(tester.getTopLeft(find.text(title)).dy),
          reason: 'credit of $title below its title',
        );
      }
    });
  }
}
