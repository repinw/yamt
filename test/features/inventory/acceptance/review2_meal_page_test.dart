import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_page_plan_button.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_pot_weighing_section.dart';

import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';

// Review 2 of #1062, findings M1, M3, M4, M5 and M6: the page of a cooked
// meal.

PreparedMeal _linsensuppe({num portions = 3}) =>
    chili(portions: portions).copyWith(
      id: 'suppe',
      name: 'Linsensuppe',
      totalPortions: 4,
      remainingPortions: portions,
      totalKcal: 800,
      finalNetWeight: null,
    );

Finder _line(String text) => find.byWidgetPredicate(
  (widget) => widget is Text && plainOf(widget) == text,
  description: 'the line "$text"',
);

bool _enabled(WidgetTester tester, Key key) {
  final button = find.byKey(key);
  expect(button, findsOneWidget, reason: '$key is on the page');
  final widget = tester.widget(button);
  if (widget is ButtonStyleButton) return widget.onPressed != null;
  return (widget as IconButton).onPressed != null;
}

void main() {
  testWidgets('M1: Linsensuppe, 3 portions left, 5 typed: the arrow beside '
      '"Planen" is locked like the button', (tester) async {
    await openMealPage(tester, _linsensuppe());
    await typeNumber(tester, '5');
    expect(
      _enabled(tester, EatPagePlanButton.planKey),
      isFalse,
      reason: '"Planen" is locked',
    );
    expect(
      _enabled(tester, EatPagePlanButton.planDaysKey),
      isFalse,
      reason: 'the arrow with the days is locked too',
    );
  });

  testWidgets('M3: Linsensuppe, 2,5 portions left: the list says "Alles 2,5 '
      'Portionen" and 3 typed gives "Nur noch 2,5 Portionen da"', (
    tester,
  ) async {
    await openMealPage(tester, _linsensuppe(portions: 2.5));
    final rows = await listOf(tester);
    expect(rows, contains('Alles (2,5 Portionen)'), reason: rows.join(' | '));
    await pickPortion(tester, 'Portion');
    await typeNumber(tester, '3');
    expect(_line('Nur noch 2,5 Portionen da'), findsOneWidget);
    expect(mainEnabled(tester), isFalse);
  });

  testWidgets('M4: Linsensuppe still in the pot, the field says "Topf", 2 '
      'typed: the line names the pot, not portions', (tester) async {
    await openMealPage(tester, _linsensuppe(portions: 1).copyWith(inPot: true));
    expect(portionFieldText(tester), 'Topf');
    await typeNumber(tester, '2');
    final line = find.textContaining('Nur noch ');
    expect(line, findsOneWidget, reason: 'the limit line');
    final text = plainOf(tester.widget<Text>(line));
    expect(text, contains('Topf'), reason: text);
    expect(text, isNot(contains('Portion')), reason: text);
  });

  group('M5: the limit line stands directly above the number, below what '
      'else stands over it', () {
    testWidgets('below the pot weight field', (tester) async {
      final pot = chili(portions: 2).copyWith(potTareWeight: 1180);
      await openMealPage(tester, pot);
      await dockEnterNumber(tester, '3');
      final line = find.textContaining('Nur noch ');
      expect(line, findsOneWidget);
      final gross = find.byKey(EatPotWeighingSection.grossKey);
      expect(
        tester.getTopLeft(line).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(gross).dy - 1),
        reason: 'below the weighing block',
      );
      expect(
        tester.getBottomLeft(line).dy,
        lessThanOrEqualTo(
          tester.getTopLeft(find.byKey(eatDockNumberKey)).dy + 1,
        ),
        reason: 'directly above the number',
      );
    });

    testWidgets('below the note of open recipe rows', (tester) async {
      await openMealPage(
        tester,
        _linsensuppe().copyWith(pendingRecipeIngredients: ['Möhren']),
      );
      await dockEnterNumber(tester, '5');
      final line = find.textContaining('Nur noch ');
      expect(line, findsOneWidget);
      final note = find.textContaining('Ein Plan zählt erst');
      expect(note, findsOneWidget);
      expect(
        tester.getTopLeft(line).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(note).dy - 1),
        reason: 'below the note',
      );
      expect(
        tester.getBottomLeft(line).dy,
        lessThanOrEqualTo(
          tester.getTopLeft(find.byKey(eatDockNumberKey)).dy + 1,
        ),
        reason: 'directly above the number',
      );
    });
  });

  testWidgets('M6: 4 portions, empty pot 155 g: the weight 1640 g typed digit '
      'by digit gives 371 g for one portion', (tester) async {
    final meal = chili(portions: 4).copyWith(
      id: 'suppe',
      name: 'Linsensuppe',
      totalPortions: 4,
      finalNetWeight: null,
      potTareWeight: 155,
    );
    await openMealPage(tester, meal);
    final gross = find.byKey(EatPotWeighingSection.grossKey);
    for (final typed in ['1', '16', '164', '1640']) {
      await tester.enterText(gross, typed);
      await dockSettle(tester);
    }
    expect(numberText(tester), '371');
  });
}
