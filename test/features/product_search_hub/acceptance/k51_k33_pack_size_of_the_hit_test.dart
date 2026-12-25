// K51 and K33: an own pack without a package size, found by its code, takes
// the size of the hit with that code for a new pack in the Vorrat. Found by a
// typed name, the plus asks first (K36).
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_search_vorrat.dart';
import 'collect_scenario.dart';
import 'k51_code_support.dart';
import 'search_hub_scenario.dart';

void main() {
  final values = label(kcal: 61, fat: 1, carbs: 10, protein: 5);

  searchTest('K51/K33: Vorrat, an own pack "Skyr Milbona" without a package '
      'size, found by its code, hit of 500 g: the plus adds 1 Packung, '
      '500 g and saves 500 g', (tester) async {
    final app = await openForCode(
      tester,
      ways['Vorrat']!,
      hits: [
        codeHit('Skyr', brand: 'Milbona', size: '500 g', nutrition: values),
      ],
      stock: [skyrPack(nutrition: values)],
    );
    await scanCode(tester);
    await collect(tester, 'Skyr Milbona');

    expect(textWithAnySpace('1 Packung, 500 g'), findsOneWidget);
    expect(
      find.textContaining('Wie viel'),
      findsNothing,
      reason: 'no question',
    );

    await tester.tap(find.text('In den Vorrat'));
    await settle(tester);
    final added = app.vorrat.items.where((item) => item.id != skyrPack().id);
    expect(added, hasLength(1), reason: 'one new pack in the Vorrat');
    expect(added.single.initialAmount, 500);
    expect(added.single.currentAmount, 500);
  });

  searchTest('K51/K33: the same, the hit differs in kcal: the plus of the own '
      'pack (the top row) adds 1 Packung, 500 g', (tester) async {
    await openForCode(
      tester,
      ways['Vorrat']!,
      hits: [
        codeHit(
          'Skyr',
          brand: 'Milbona',
          size: '500 g',
          nutrition: label(kcal: 65, fat: 1, carbs: 10, protein: 5),
        ),
      ],
      stock: [skyrPack(nutrition: values)],
    );
    await scanCode(tester);
    expect(searchRows, findsNWidgets(2));
    await tester.tap(find.bySemanticsLabel('Skyr Milbona dazunehmen').first);
    await settle(tester);

    expect(textWithAnySpace('1 Packung, 500 g'), findsOneWidget);
  });

  searchTest('K36/K33: the same own pack found by the typed word "Skyr": the '
      'plus asks first and adds no pack of 500 g', (tester) async {
    await openForCode(
      tester,
      ways['Vorrat']!,
      wordHits: [
        codeHit('Skyr', brand: 'Milbona', size: '500 g', nutrition: values),
      ],
      stock: [skyrPack(nutrition: values)],
    );
    await typeSearch(tester, 'Skyr');
    expect(searchRows, findsOneWidget);
    await tester.tap(find.bySemanticsLabel(RegExp('dazunehmen')));
    await settle(tester);

    expect(find.textContaining('Wie viel'), findsOneWidget);
    expect(textWithAnySpace('1 Packung, 500 g'), findsNothing);
    expect(
      barOf(1),
      findsNothing,
      reason: 'nothing collected before the answer',
    );
  });
}
