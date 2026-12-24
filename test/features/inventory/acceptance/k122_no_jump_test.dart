import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show AsyncData;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/provider/app_version_provider.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../product_search_hub/acceptance/generic_scenario.dart'
    show serverFood;
import '../../product_search_hub/acceptance/search_hub_scenario.dart'
    show searchTest;
import 'acceptance_harness.dart' show pumpVorrat;
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_handles.dart';
import '../../../helpers/app_font_test_utils.dart';

// Source: K122 in lib/features/inventory/CRITERIA.md (#1062, phone test
// 2026-12-24, findings 1 and 6): the page shows its start amount from the
// FIRST frame, also while it slides in, and does not change it without a tap.
//
// The tests do not look at the settled page only. After the tap that opens
// the page they pump frame by frame (16 ms), let the remembered amount and the
// serving data of the fakes arrive late (`readDelay`), read the number, the
// closed portion field and the main button in EVERY frame in which the dock
// stands on the screen, and expect exactly one state.

/// How late the fakes answer: a slow moment, shorter than the slide-in.
const _late = Duration(milliseconds: 120);

/// What the dock shows in one frame.
typedef _Shown = ({String number, String field, String main, String head});

String _numberNow(WidgetTester tester) {
  final key = find.byKey(eatDockNumberKey);
  final inside = find.descendant(of: key, matching: find.byType(EditableText));
  return tester
      .widget<EditableText>(inside.evaluate().isNotEmpty ? inside.first : key)
      .controller
      .text;
}

_Shown _read(WidgetTester tester) {
  String underFinder(Finder at) {
    final texts = find.descendant(of: at, matching: find.byType(Text));
    return norm(
      [
        for (var i = 0; i < texts.evaluate().length; i++)
          plainOf(tester.widget<Text>(texts.at(i))),
      ].join(' '),
    );
  }

  String under(Key key) => underFinder(find.byKey(key));

  return (
    number: _numberNow(tester),
    field: under(eatDockPortionFieldKey),
    main: under(eatDockMainButtonKey),
    head: underFinder(eatHeadStrip),
  );
}

/// Pumps [frames] frames of 16 ms after a tap, giving the fakes that answer
/// in real time a moment in each, and returns what the dock showed in every
/// frame in which it stood on the screen.
Future<List<_Shown>> _sampleFrames(
  WidgetTester tester, {
  int frames = 90,
}) async {
  final shown = <_Shown>[];
  for (var i = 0; i < frames; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 2)),
    );
    await tester.pump(const Duration(milliseconds: 16));
    if (find.byKey(eatDockNumberKey).evaluate().isNotEmpty &&
        find.byKey(eatDockPortionFieldKey).evaluate().isNotEmpty) {
      shown.add(_read(tester));
    }
  }
  return shown;
}

/// Expects one single state in all [shown] frames: [number], [field] and a
/// main button with [kcal].
void _expectOneState(
  List<_Shown> shown, {
  required String number,
  required String field,
  String? kcal,
}) {
  expect(
    shown,
    isNotEmpty,
    reason: 'the page stood on the screen within 90 frames of the tap',
  );
  final states = shown.toSet();
  expect(
    states.map((s) => (s.number, s.field)).toSet(),
    {(number, field)},
    reason:
        'exactly one number and portion field in every frame, '
        'seen: ${states.map((s) => '${s.number} ${s.field}').toList()}',
  );
  if (kcal != null) {
    expect(
      states.every((s) => s.head.contains(kcal)),
      isTrue,
      reason:
          'the head shows $kcal in every frame, '
          'seen: ${states.map((s) => s.head).toSet().toList()}',
    );
  }
}

/// Opens the search page of the food [row] that the server [server] gives and
/// pumps frame by frame after the tap on its row.
Future<List<_Shown>> _searchFrames(
  WidgetTester tester, {
  required Map<String, Object?> server,
  required EatMemory memory,
  required String typed,
  required String row,
}) async {
  memory.readDelay = _late;
  await openCollecting(
    tester,
    essen,
    moreOverrides: [memory.provide],
    theme: AppTheme.light(),
    off: await serverWith(eaten: [server], perWord: true),
  );
  tester.testTextInput.register();
  await typeSearch(tester, typed);
  expect(rowOf(row), findsWidgets);
  await tester.tap(
    find.descendant(of: rowOf(row), matching: find.text(row)).first,
  );
  return await _sampleFrames(tester);
}

void main() {
  setUpAll(loadAppFonts);

  searchTest('K122: search "Banane" (Stück 120 g), eaten 130 g last time: 130, '
      '"Gramm", 103 kcal in every frame; never 1, "Stück (120 g)", 95 kcal', (
    tester,
  ) async {
    final banane = serverFood(
      id: 'banane',
      name: 'Banane',
      note: 'roh',
      icon: 'banane',
      kcal: 79.2,
      fat: 0.3,
      carbs: 20,
      protein: 1,
      portions: const [('piece', '1 Stück', 120.0, true)],
    );
    final memory = EatMemory(before: [ateBefore('Banane', amount: 130)]);
    final shown = await _searchFrames(
      tester,
      server: banane,
      memory: memory,
      typed: 'Banane',
      row: 'Banane',
    );

    _expectOneState(shown, number: '130', field: 'Gramm', kcal: '103 kcal');
    expect(shown.any((s) => s.head.contains('95 kcal')), isFalse);
  });

  searchTest('K122: search "Apfel" (Mittel 125 g), eaten 125 g in grams last '
      'time: 125, "Gramm" in every frame; never 1, "Mittel (125 g)"', (
    tester,
  ) async {
    final memory = EatMemory(before: [ateBefore('Apfel', amount: 125)]);
    final shown = await _searchFrames(
      tester,
      server: serverApfel,
      memory: memory,
      typed: 'Apfel',
      row: 'Apfel',
    );

    _expectOneState(shown, number: '125', field: 'Gramm');
  });

  searchTest('K122: search "Apfel", never eaten: 1, "Klein (90 g)" in every '
      'frame, no other number or field', (tester) async {
    final shown = await _searchFrames(
      tester,
      server: serverApfel,
      memory: EatMemory(),
      typed: 'Apfel',
      row: 'Apfel',
    );

    _expectOneState(shown, number: '1', field: 'Klein (90 g)');
  });

  testWidgets('K122: Vorrat "Bio Magerquark Natur" (Portion 150 g), eaten '
      '250 g last time: 250, "Gramm" in every frame; never 1, '
      '"Portion (150 g)"', (tester) async {
    final memory = EatMemory(
      before: [ateBefore('Bio Magerquark Natur', amount: 250)],
    )..readDelay = _late;
    final InventoryItem item = magerquark();
    await pumpVorrat(
      tester,
      items: [item],
      openItemId: item.id,
      extraOverrides: [
        memory.provide,
        appVersionProvider.overrideWithValue(const AsyncData('1.0.0+1')),
      ],
    );
    await tester.tap(find.byKey(const Key('inventory_acceptance_open_item')));
    final shown = await _sampleFrames(tester);

    _expectOneState(shown, number: '250', field: 'Gramm');
  });

  testWidgets('K122: after the page has settled nothing changed by itself: '
      'the whole number is still selected, the keyboard still open', (
    tester,
  ) async {
    final memory = EatMemory(
      before: [ateBefore('Bio Magerquark Natur', amount: 250)],
    )..readDelay = _late;
    final InventoryItem item = magerquark();
    await pumpVorrat(
      tester,
      items: [item],
      openItemId: item.id,
      extraOverrides: [
        memory.provide,
        appVersionProvider.overrideWithValue(const AsyncData('1.0.0+1')),
      ],
    );
    await tester.tap(find.byKey(const Key('inventory_acceptance_open_item')));
    final shown = await _sampleFrames(tester);
    await dockSettle(tester);

    _expectOneState(shown, number: '250', field: 'Gramm');
    expectOpensReady(tester, number: '250');
  });
}
