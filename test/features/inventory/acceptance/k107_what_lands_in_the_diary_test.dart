import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../product_search_hub/acceptance/search_hub_scenario.dart'
    show searchTest;
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_handles.dart';

// Source: K107 in lib/features/inventory/CRITERIA.md (#1062): number and
// portion decide what lands in the diary. "Apfel" from the search, 58 kcal
// per 100 g.

bool _kcal(WidgetTester tester, String kcal) =>
    RegExp('(^|\\s)$kcal kcal').hasMatch(stripText(tester, eatHeadStrip));

void main() {
  setUpAll(loadAppFonts);

  final rows = <(String, List<String>, String, double, double?)>[
    // number keys, kcal, saved grams, counted portion size
    ('1', ['1'], '52', 90, 90),
    ('2', ['2'], '104', 180, 90),
    ('1,5', ['1', ',', '5'], '78', 135, 90),
  ];
  for (final (label, keys, kcal, grams, portion) in rows) {
    searchTest('K107: "Klein (90 g)", $label: "Ins Tagebuch" with $kcal kcal, '
        'saved $grams g counted as ${label}x "Klein"', (tester) async {
      final app = await openApfelPage(tester);
      expectOpensReady(tester, number: '1');
      expect(portionFieldText(tester), 'Klein (90 g)');
      await pressKeys(tester, keys);

      expect(mainText(tester), contains('Ins Tagebuch'));
      expect(
        _kcal(tester, kcal),
        isTrue,
        reason: stripText(tester, eatHeadStrip),
      );
      expect(mainText(tester), isNot(contains('kcal')), reason: 'K139');
      await tapMain(tester);

      final entry = app.diary.entries.single;
      expect(entry.consumedAmount, grams);
      expect(entry.portionAmount, portion, reason: 'counted portion size');
      expect(entry.portionLabel?.toLowerCase(), contains('klein'));
    });
  }

  searchTest('K107: "Gramm", 250: "Ins Tagebuch" with 145 kcal, saved 250 g, '
      'no counted portion', (tester) async {
    final app = await openApfelPage(tester);
    expectDock(tester);
    await openPortionList(tester);
    await pickPortion(tester, 'Gramm');
    await pressKeys(tester, ['2', '5', '0']);

    expect(
      _kcal(tester, '145'),
      isTrue,
      reason: stripText(tester, eatHeadStrip),
    );
    await tapMain(tester);

    final entry = app.diary.entries.single;
    expect(entry.consumedAmount, 250);
    expect(entry.portionAmount, isNull);
  });

  for (final (label, keys) in [
    ('empty', ['delete']),
    ('0', ['delete', '0']),
  ]) {
    searchTest('K107: "Gramm", number $label: the main button cannot be '
        'tapped, no kcal, no red text', (tester) async {
      final app = await openApfelPage(tester);
      expectDock(tester);
      await openPortionList(tester);
      await pickPortion(tester, 'Gramm');
      await pressKeys(tester, keys);

      expect(mainEnabled(tester), isFalse);
      expect(mainText(tester), isNot(contains('kcal')));
      expect(
        find.textContaining('Bitte'),
        findsNothing,
        reason: 'no error text',
      );
      expect(find.textContaining('Nur noch'), findsNothing);
      expect(app.diary.entries, isEmpty);
    });
  }

  testWidgets('K107: an entry from the Vorrat takes the same grams from the '
      'stock', (tester) async {
    final world = await openItemPage(tester, magerquark());
    expectOpensReady(tester);
    await openPortionList(tester);
    await pickPortion(tester, 'Gramm');
    await pressKeys(tester, ['2', '0', '0']);
    await tapMain(tester);

    expect(world.diary.entries.single.consumedAmount, 200);
    expect(world.vorrat.items.single.currentAmount, 120);
  });

  testWidgets('K107: the grams go to the diary also when the keyboard is '
      'closed first', (tester) async {
    final world = await openItemPage(tester, magerquark());
    expectOpensReady(tester);
    await pressKeys(tester, ['2']);
    await closeKeyboard(tester);
    expect(find.byType(EditableText), findsWidgets);
    await tapMain(tester);

    expect(world.diary.entries.single.consumedAmount, 300);
  });
}
