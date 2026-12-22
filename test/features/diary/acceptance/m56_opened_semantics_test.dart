// M56 of lib/features/diary/CRITERIA.md (#1015 step 2): what a screen reader
// reads on an opened meal time in "Balken". The line "Gegessen" is one
// button that reads its word once and says it is expanded; with only plans
// the line "Geplant" does the same; "Alle essen" stays a button of its own
// that the reader reaches and that eats the plans.
import 'dart:ui' show SemanticsAction;

import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter/widgets.dart' show Key;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';

import 'acceptance_harness.dart';
import 'meal_views_harness.dart';

SemanticsNode _node(WidgetTester tester, Key key) =>
    tester.getSemantics(find.byKey(key));

void _expectOpenButton(SemanticsNode node, String word) {
  expect(node.label.trim(), word, reason: 'the line reads its word once');
  expect(
    node,
    isSemantics(
      isButton: true,
      hasExpandedState: true,
      isExpanded: true,
      hasTapAction: true,
    ),
  );
}

void main() {
  final plans = [
    food('p1', 'Skyr', MealType.lunch, kcal: 90),
    food('p2', 'Quark', MealType.lunch, kcal: 90),
  ];

  testWidgets('M56: the line "Gegessen" reads as one button with its word '
      'once, expanded; "Geplant" under it is no close button', (tester) async {
    final semantics = tester.ensureSemantics();
    final harness = await mealDay(
      eaten: [food('e1', 'Nudeln', MealType.lunch, kcal: 300)],
      planned: plans,
      view: FoodListView.bars,
    );
    await harness.pumpDiary(tester);
    await tapImageRow(tester, 'lunch');

    _expectOpenButton(
      _node(tester, MealBarKeys.openedEaten('lunch')),
      'Gegessen',
    );
    final planned = _node(tester, MealBarKeys.openedPlanned('lunch'));
    expect(planned.label, contains('Geplant'));
    expect(
      planned.getSemanticsData().hasAction(SemanticsAction.tap),
      isFalse,
      reason: 'the line "Geplant" does not close the meal time here',
    );
    semantics.dispose();
  });

  testWidgets('M56: with only plans the line "Geplant" reads its word once, '
      'as an expanded button, and closes the meal time', (tester) async {
    final semantics = tester.ensureSemantics();
    final harness = await mealDay(planned: plans, view: FoodListView.bars);
    await harness.pumpDiary(tester);
    await tapImageRow(tester, 'lunch');

    final line = _node(tester, MealBarKeys.openedPlanned('lunch'));
    expect(line.label, contains('Geplant'));
    expect(
      'Geplant'.allMatches(line.label).length,
      1,
      reason: 'the word is read once: "${line.label}"',
    );
    expect(
      line,
      isSemantics(
        isButton: true,
        hasExpandedState: true,
        isExpanded: true,
        hasTapAction: true,
      ),
    );

    line.owner!.performAction(line.id, SemanticsAction.tap);
    await settle(tester);

    expect(find.byKey(MealBarKeys.openedPlanned('lunch')), findsNothing);
    expect(find.byKey(MealBarKeys.imageRow('lunch')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('M56: "Alle essen" is a button of its own that the reader '
      'reaches and that eats the plans', (tester) async {
    final semantics = tester.ensureSemantics();
    final harness = await mealDay(planned: plans, view: FoodListView.bars);
    await harness.pumpDiary(tester);
    await tapImageRow(tester, 'lunch');

    final key = DiaryMealsSectionKeys.planAcceptAllButton(MealType.lunch);
    final button = _node(tester, key);
    expect(button.label, contains('Alle essen'));
    expect(button, isSemantics(isButton: true, hasTapAction: true));
    expect(
      button.getSemanticsData().flagsCollection.isHidden,
      isFalse,
      reason: 'not hidden from the reader',
    );

    button.owner!.performAction(button.id, SemanticsAction.tap);
    await settle(tester);

    expect(harness.plans.plans, isEmpty, reason: 'the plans were eaten');
    semantics.dispose();
  });
}
