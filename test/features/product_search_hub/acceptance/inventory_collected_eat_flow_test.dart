// The inventory eat flow of a collected food that fails to save, driven
// through the search page. It uses the scenarios of this feature, so it lives
// here and not under test/features/inventory.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_snack_bar_view.dart';

import 'collect_scenario.dart';
import 'search_hub_scenario.dart';

void _expectNoQuestion() {
  expect(find.byType(AlertDialog), findsNothing, reason: 'no question');
  expect(find.byType(BottomSheet), findsNothing, reason: 'no question');
  expect(find.text('Nein'), findsNothing);
}

void main() {
  searchTest('eating a found product fails: it is taken out of the Vorrat '
      'again, no question, the food stays collected', (tester) async {
    final app = await openCollecting(
      tester,
      essen,
      failDiaryAt: 1,
      hits: [
        hit(
          'Skyr',
          brand: 'Milbona',
          size: '500 g',
          serving: 150,
          nutrition: fullLabel(63),
        ),
      ],
    );
    await typeSearch(tester, 'Skyr');
    await collect(tester, 'Milbona');

    await tester.tap(find.text('Ins Tagebuch'));
    await settle(tester);

    expect(app.diary.entries, isEmpty);
    expect(
      app.vorrat.items,
      isEmpty,
      reason: 'the item made for the eat is removed again',
    );
    _expectNoQuestion();
    expect(find.byType(AppSnackBarView), findsOneWidget, reason: 'K32');
    expect(find.byKey(searchFieldKey), findsOneWidget, reason: 'stays open');
    expect(barOf(1), findsWidgets, reason: 'still collected');
  });

  searchTest('eating an own pack fails: the stock stays as it was', (
    tester,
  ) async {
    final app = await openCollecting(
      tester,
      essen,
      failDiaryAt: 1,
      vorrat: [vorratFood('Skyr', serving: 150)],
    );
    await typeSearch(tester, 'Skyr');
    await collect(tester, 'Skyr');

    await tester.tap(find.text('Ins Tagebuch'));
    await settle(tester);

    expect(app.diary.entries, isEmpty);
    expect(app.vorrat.items.single.currentAmount, 500);
    _expectNoQuestion();
    expect(barOf(1), findsWidgets);

    await tester.tap(find.text('Ins Tagebuch'));
    await settle(tester);
    expect(app.diary.entries.map((e) => e.name), ['Skyr']);
    expect(app.vorrat.items.single.currentAmount, 350);
  });

  searchTest('eating a found product: the diary has it once, and the Vorrat '
      'keeps no rest', (tester) async {
    final app = await openCollecting(
      tester,
      essen,
      hits: [
        hit(
          'Skyr',
          brand: 'Milbona',
          size: '500 g',
          serving: 150,
          nutrition: fullLabel(63),
        ),
      ],
    );
    await typeSearch(tester, 'Skyr');
    await collect(tester, 'Milbona');
    await tester.tap(find.text('Ins Tagebuch'));
    await settle(tester);

    expect(app.diary.entries.map((e) => (e.name, e.consumedAmount)), [
      ('Skyr', 150.0),
    ]);
    expect(app.vorrat.items.where((item) => item.currentAmount > 0), isEmpty);
    _expectNoQuestion();
  });
}
