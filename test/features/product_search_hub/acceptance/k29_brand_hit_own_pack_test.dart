// K29 (S39): while collecting, a tap on the row of a brand hit whose barcode
// lies in the Vorrat joins as the own pack, as the plus does (S37, K30).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../inventory/acceptance/eat_dock_handles.dart';
import 'collect_scenario.dart';
import 'search_hub_scenario.dart';

const Key _confirmKey = eatDockMainButtonKey;
const Key _amountFieldKey = eatDockNumberKey;
const _diaryButtonKey = Key('eat_page_diary_button');

void main() {
  searchTest('K29 (S39): the row of a brand hit with the barcode of Skyr, '
      '500 g in the Vorrat, joins as the own pack: Skyr 150 g, the Vorrat '
      'says "350 g", no second Skyr', (tester) async {
    const code = '4000000000017';
    final app = await openCollecting(
      tester,
      essen,
      vorrat: [vorratFood('Skyr', barcode: code, serving: 150)],
      hits: [
        hit('Apfel', brand: 'Vergro', serving: 90, nutrition: fullLabel(58)),
        hit(
          'Skyr Natur',
          brand: 'Milbona',
          code: code,
          size: '500 g',
          serving: 150,
          nutrition: fullLabel(63),
        ),
      ],
    );
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    await typeSearch(tester, 'natur');
    final row = rowOf('Skyr Natur Milbona');
    expect(row, findsOneWidget, reason: 'the brand hit stands there');
    await tester.tap(row);
    await settle(tester);

    expect(find.byKey(_amountFieldKey), findsOneWidget);
    await dockEnterAmount(tester, '150');
    await tester.pump(const Duration(milliseconds: 200));
    final confirm = find.byKey(_confirmKey).evaluate().isNotEmpty
        ? find.byKey(_confirmKey)
        : find.byKey(_diaryButtonKey);
    expect(confirm, findsOneWidget, reason: 'the page has its button');
    await tester.tap(confirm);
    await settle(tester);

    expect(barOf(2), findsWidgets, reason: 'Apfel and Skyr are collected');
    await tester.tap(find.text('Ins Tagebuch'));
    await settle(tester);

    final skyr = app.vorrat.items.where((i) => i.name == 'Skyr').toList();
    expect(skyr, hasLength(1), reason: 'no second Skyr in the Vorrat');
    expect(skyr.single.currentAmount, 350, reason: 'the own pack gave 150 g');
    expect(
      app.diary.entries.map((e) => e.name),
      unorderedEquals(['Apfel', 'Skyr']),
    );
  });
}
