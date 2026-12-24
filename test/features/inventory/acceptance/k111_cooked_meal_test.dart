import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_pot_weighing_section.dart';

import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_handles.dart';

// Source: K111 in lib/features/inventory/CRITERIA.md (#1062): a cooked meal,
// number and portion list. Not tested: every "Anders teilen" (K82 to K87 come
// with #321), so the lists are compared without that last row.

PreparedMeal _linsensuppe({int portions = 4}) =>
    chili(portions: portions).copyWith(
      id: 'suppe',
      name: 'Linsensuppe',
      totalPortions: 4,
      remainingPortions: portions,
      totalKcal: 800,
      finalNetWeight: null,
    );

List<String> _withoutSplit(List<String> rows) =>
    rows.where((row) => row != 'Anders teilen').toList();

void main() {
  testWidgets('K111: Chili, 3 portions of 380 g, all there: "1", "Portion (380 '
      'g)", "Ins Tagebuch" with 460 kcal', (tester) async {
    await openMealPage(tester, chili());
    expectOpensReady(tester, number: '1');
    expect(portionFieldText(tester), 'Portion (380 g)');
    expect(mainText(tester), contains('Ins Tagebuch'));
    expect(mainText(tester), isNot(contains('kcal')), reason: 'K139');
    expect(stripText(tester, eatHeadStrip), '460 kcal');
    expect(_withoutSplit(await listOf(tester)), [
      'Gramm',
      'Portion (380 g)',
      'Alles (1140 g)',
    ]);
  });

  testWidgets('K111: Chili, 1 of 3 portions eaten: Gramm, Portion 380 g, Alles '
      '760 g', (tester) async {
    await openMealPage(tester, chili(portions: 2));
    expectDock(tester);
    expect(portionFieldText(tester), 'Portion (380 g)');
    expect(await listOf(tester), ['Gramm', 'Portion (380 g)', 'Alles (760 g)']);
  });

  testWidgets(
    'K111: Linsensuppe, never weighed, all 4 portions: Portion, Alles '
    '4 Portionen, no "Gramm"',
    (tester) async {
      await openMealPage(tester, _linsensuppe());
      expectDock(tester);
      expect(portionFieldText(tester), 'Portion');
      expect(_withoutSplit(await listOf(tester)), [
        'Portion',
        'Alles (4 Portionen)',
      ]);
    },
  );

  testWidgets('K111: Pizza served in 8 pieces: Stück, Alles 8 Stück, no '
      '"Anders teilen"', (tester) async {
    await openMealPage(
      tester,
      _linsensuppe(portions: 8)
          .copyWith(name: 'Pizza', totalPortions: 8, servedInPieces: true),
    );
    expectDock(tester);
    expect(portionFieldText(tester), 'Stück');
    expect(await listOf(tester), ['Stück', 'Alles (8 Stück)']);
  });

  testWidgets('K111: a meal still in the pot: the list is "Topf", no '
      '"Gramm", no "Anders teilen"', (tester) async {
    await openMealPage(tester, _linsensuppe().copyWith(inPot: true));
    expectDock(tester);
    expect(portionFieldText(tester), 'Topf');
    expect(await listOf(tester), ['Topf']);
  });

  testWidgets('K111: Linsensuppe with 1 recipe row open: no "Anders teilen", '
      'the note stays in the dock above the number', (tester) async {
    await openMealPage(
      tester,
      _linsensuppe().copyWith(pendingRecipeIngredients: ['Möhren']),
    );
    expectDock(tester);
    expect(await listOf(tester), ['Portion', 'Alles (4 Portionen)']);
    const note =
        'Ein Plan zählt erst, wenn alle Zeilen gefüllt sind. Bis dahin ist er '
        'eine Erinnerung ohne kcal.';
    final line = find.textContaining(note);
    expect(line, findsOneWidget);
    expect(
      find.descendant(of: find.byKey(eatDockKey), matching: line),
      findsOneWidget,
      reason: 'the note is in the dock',
    );
    expect(
      tester.getBottomLeft(line).dy,
      lessThanOrEqualTo(tester.getTopLeft(find.byKey(eatDockNumberKey)).dy + 1),
      reason: 'directly above the number',
    );
  });

  group('K111: a meal with a pot weight to weigh against', () {
    // Weighed in its pot at "Gekocht", 1 of 3 portions eaten since: the pot
    // must be weighed today.
    PreparedMeal potMeal() => chili(portions: 2).copyWith(potTareWeight: 1180);

    Finder potField() => find.byKey(EatPotWeighingSection.grossKey);

    testWidgets('K111: the field for the pot weight stands in the dock '
        'directly above the number and has the keyboard first', (tester) async {
      await openMealPage(tester, potMeal());
      expectDock(tester);
      final dock = find.byKey(eatDockKey);
      expect(
        find.descendant(of: dock, matching: potField()),
        findsOneWidget,
        reason: 'the pot weight field is in the dock',
      );
      expect(
        tester.getBottomLeft(potField()).dy,
        lessThanOrEqualTo(
          tester.getTopLeft(find.byKey(eatDockNumberKey)).dy + 1,
        ),
        reason: 'directly above the number',
      );
      expect(keyboardOpen(tester), isTrue);
      final editable = tester.widget<EditableText>(
        find.descendant(of: potField(), matching: find.byType(EditableText)),
      );
      expect(editable.focusNode.hasFocus, isTrue, reason: 'it has the focus');
      expect(numberHasFocus(tester), isFalse, reason: 'not the number yet');
    });

    testWidgets('K111: "Rest" stands in place of "Alles"; picked, the note '
        '"Rest nimmt alles, was im Topf ist. So stimmt die Summe auch ohne '
        'Waage." shows', (tester) async {
      await openMealPage(tester, potMeal());
      expectDock(tester);
      const note =
          'Rest nimmt alles, was im Topf ist. So stimmt die Summe auch ohne '
          'Waage.';
      expect(find.text(note), findsNothing);
      final rows = await listOf(tester);
      expect(rows.where((row) => row.startsWith('Alles')), isEmpty);
      final rest = rows.where((row) => row.startsWith('Rest')).toList();
      expect(rest, hasLength(1), reason: rows.join(' | '));
      await pickPortion(tester, rest.single);
      expect(find.text(note), findsOneWidget);
    });
  });

  final saved = <(String, List<String>, String, double)>[
    // field pick, keys, kcal, portions left after saving
    ('Portion (380 g)', ['1'], '460', 2),
    ('Portion (380 g)', ['2'], '920', 1),
    ('Gramm', ['5', '0', '0'], '605', 3 - 500 / 380),
  ];
  for (final (pick, keys, kcal, left) in saved) {
    testWidgets('K111: "$pick" with ${keys.join()}: $kcal kcal, the meal keeps '
        '$left portions', (tester) async {
      final world = await openMealPage(tester, chili());
      expectOpensReady(tester);
      await openPortionList(tester);
      await pickPortion(tester, pick);
      await pressKeys(tester, ['delete', ...keys]);
      expect(
        RegExp('(^|\\s)$kcal kcal').hasMatch(stripText(tester, eatHeadStrip)),
        isTrue,
        reason: stripText(tester, eatHeadStrip),
      );
      await tapMain(tester);

      expect(world.diary.entries, hasLength(1));
      expect(
        world.diary.entries.single.totalKcal,
        closeTo(double.parse(kcal), 1),
      );
      expect(world.meals.meals.single.remainingPortions, closeTo(left, 0.01));
    });
  }

  testWidgets('K111: the cards "Zutaten" and "Mahlzeit" stand under the table, '
      'not in the dock; no "+ Neue Portion", no bin', (tester) async {
    await openMealPage(tester, chili());
    expectDock(tester);
    final dock = find.byKey(eatDockKey);
    for (final key in ['eat_meal_action_edit', 'eat_meal_action_throw_away']) {
      expect(find.byKey(Key(key)), findsOneWidget, reason: key);
      expect(
        find.descendant(of: dock, matching: find.byKey(Key(key))),
        findsNothing,
      );
    }
    expect(await listOf(tester), isNot(contains('+ Neue Portion')));
    expect(
      find.byKey(eatDockBinKey),
      findsNothing,
      reason: 'no bin for a meal',
    );
  });
}
