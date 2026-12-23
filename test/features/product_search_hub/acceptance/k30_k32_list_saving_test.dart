// K30 (S83) and K32 (round 3 of #940): saving from the list. The list stays
// put while it saves, its button shows the saving, the search page and its
// keyboard never show in between, and the bar does not count down. A failure
// leaves the list open with the foods that were not saved.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_snack_bar_view.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';

import 'collect_scenario.dart';
import 'round3_harness.dart';
import 'search_hub_harness.dart';
import 'search_hub_scenario.dart';

List<Completer<void>> _gates(int n) => [
  for (var i = 0; i < n; i++) Completer<void>(),
];

final List<OffProductSearchResult> _threeHits = [
  hit('Apfel', brand: 'Vergro', nutrition: fullLabel(58)),
  hit('Reis', brand: 'Uncle', nutrition: fullLabel(117)),
  hit('Brot', brand: 'Lieken', nutrition: fullLabel(207)),
];

final List<OffProductSearchResult> _twoVorrat = [
  hit('Skyr', brand: 'Milbona', size: '500 g', nutrition: fullLabel(63)),
  hit('Quark', brand: 'Milbona', size: '250 g', nutrition: fullLabel(67)),
];

/// Expects that the list is what shows: no search page, no keyboard field,
/// no bar counting down.
void _expectListStays(WidgetTester tester, String when) {
  expect(
    find.bySemanticsLabel('Zurück zur Suche'),
    findsWidgets,
    reason: '$when: the list stays',
  );
  expect(find.byKey(searchFieldKey), findsNothing, reason: '$when: no search');
  expect(find.bySemanticsLabel(RegExp('Liste öffnen')), findsNothing);
  expect(find.byKey(openPageButtonKey), findsNothing, reason: '$when: open');
}

void main() {
  searchTest('K30 (S83): "Ins Tagebuch" in the list, 3 foods: the list stays '
      'and shows the saving, the search never shows, then the diary holds '
      'all three', (tester) async {
    final gates = _gates(3);
    final app = await openRound3(
      tester,
      essenSnack,
      diary: GatedDiary(gates),
      hits: _threeHits,
    );
    await typeAndCollect(tester, 'Apfel', 'Vergro');
    await typeAndCollect(tester, 'Reis', 'Uncle');
    await typeAndCollect(tester, 'Brot', 'Lieken');
    await openList(tester, 3);

    await tester.tap(find.textContaining('Ins Tagebuch'));
    await tester.pump(const Duration(milliseconds: 100));
    for (var saved = 0; saved < 3; saved++) {
      await settle(tester);
      _expectListStays(tester, '$saved saved');
      final button = find.textContaining('Ins Tagebuch');
      final showsSaving =
          find.byType(CircularProgressIndicator).evaluate().isNotEmpty ||
          button.evaluate().isEmpty ||
          !buttonEnabled(tester, button);
      expect(showsSaving, isTrue, reason: 'the button shows the saving');
      if (saved < 2) gates[saved].complete();
    }
    gates[2].complete();
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        find.byKey(searchFieldKey),
        findsNothing,
        reason: 'the search never shows in between (step $i)',
      );
    }
    await settle(tester);

    expect(app.diary.entries.map((e) => e.name).toList()..sort(), [
      'Apfel',
      'Brot',
      'Reis',
    ]);
    expect(find.byKey(openPageButtonKey), findsOneWidget, reason: 'closed');
    expect(find.byKey(searchFieldKey), findsNothing);
  });

  searchTest('K30 (S83): "In den Vorrat" in the list, 2 foods: the list '
      'stays and shows the saving, the search never shows, then the Vorrat '
      'holds both', (tester) async {
    final gates = _gates(1);
    final app = await openRound3(
      tester,
      ways['Vorrat']!,
      vorratRepo: GatedVorrat(const [], gates),
      hits: _twoVorrat,
    );
    await typeAndCollect(tester, 'Skyr', 'Milbona');
    await typeAndCollect(tester, 'Quark', 'Milbona');
    await openList(tester, 2);

    await tester.tap(find.text('In den Vorrat'));
    await tester.pump(const Duration(milliseconds: 100));
    await settle(tester);
    _expectListStays(tester, 'while saving');
    final button = find.textContaining('In den Vorrat');
    final showsSaving =
        find.byType(CircularProgressIndicator).evaluate().isNotEmpty ||
        button.evaluate().isEmpty ||
        !buttonEnabled(tester, button);
    expect(showsSaving, isTrue, reason: 'the button shows the saving');
    gates[0].complete();
    await settle(tester);

    expect(app.vorrat.items.map((i) => i.name).toList()..sort(), [
      'Quark',
      'Skyr',
    ]);
    expect(find.byKey(openPageButtonKey), findsOneWidget, reason: 'closed');
  });

  searchTest('K32 (S83): the second save fails from the list: a message, '
      'the list stays with the two foods that were not saved, a retry saves '
      'each once', (tester) async {
    final app = await openRound3(
      tester,
      essenSnack,
      diary: FlakyDiary(failAtEntry: 2),
      hits: _threeHits,
    );
    await typeAndCollect(tester, 'Apfel', 'Vergro');
    await typeAndCollect(tester, 'Reis', 'Uncle');
    await typeAndCollect(tester, 'Brot', 'Lieken');
    await openList(tester, 3);

    await tester.tap(find.textContaining('Ins Tagebuch'));
    await settle(tester);

    expect(find.byType(AppSnackBarView), findsOneWidget, reason: 'a message');
    expect(find.textContaining('StateError'), findsNothing, reason: 'no raw');
    _expectListStays(tester, 'after the failure');
    expect(app.diary.entries.map((e) => e.name), ['Apfel']);
    expect(find.text('Apfel'), findsNothing, reason: 'saved: left the list');
    expect(find.text('Reis'), findsOneWidget, reason: 'not saved: still there');
    expect(find.text('Brot'), findsOneWidget, reason: 'not saved: still there');

    await tester.tap(find.textContaining('Ins Tagebuch'));
    await settle(tester);
    expect(app.diary.entries.map((e) => e.name).toList()..sort(), [
      'Apfel',
      'Brot',
      'Reis',
    ], reason: 'each food once');
    expect(find.byKey(openPageButtonKey), findsOneWidget, reason: 'closed');
  });

  searchTest('K32 (S83): the second new food fails from the Vorrat list: a '
      'message, the list stays with the other food', (tester) async {
    final app = await openRound3(
      tester,
      ways['Vorrat']!,
      vorratRepo: FlakyVorrat(const [], failAtFood: 2),
      hits: _twoVorrat,
    );
    await typeAndCollect(tester, 'Skyr', 'Milbona');
    await typeAndCollect(tester, 'Quark', 'Milbona');
    await openList(tester, 2);

    await tester.tap(find.text('In den Vorrat'));
    await settle(tester);

    expect(find.byType(AppSnackBarView), findsOneWidget, reason: 'a message');
    _expectListStays(tester, 'after the failure');
    expect(app.vorrat.items.map((i) => i.name), ['Skyr']);
    expect(
      find.text('Quark'),
      findsOneWidget,
      reason: 'not saved: still there',
    );

    await tester.tap(find.text('In den Vorrat'));
    await settle(tester);
    expect(app.vorrat.items.map((i) => i.name).toList()..sort(), [
      'Quark',
      'Skyr',
    ], reason: 'each food once');
    expect(find.byKey(openPageButtonKey), findsOneWidget, reason: 'closed');
  });
}
