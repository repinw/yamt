import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_when_menu.dart';

import '../../../helpers/look_text_checks.dart';
import '../../diary/acceptance/am_harness.dart'
    show openPlan, plannedTodayHaferflocken;
import 'acceptance_harness.dart' show settle;
import 'k58_k59_support.dart';
import 'plan_days_support.dart';

// Source: K59 in lib/features/inventory/CRITERIA.md (#1062). The text size
// is 2.0. The day and the meal show whole; when the buttons do not fit beside
// them, they go right-aligned under them (decided, see
// k59_top_row_layout_test.dart).
const _scale = 2.0;

/// The day and the meal each show whole, on one line.
void expectWhenWhole(WidgetTester tester, List<String> words) {
  for (final word in words) {
    final text = paragraphOf(word, within: whenText);
    expect(text, findsOneWidget, reason: 'the top reads "$word"');
    expectShownInFull(tester, text);
    expectNotClipped(tester, text, word);
    expectPartsOnOneLine(tester, text, [word]);
  }
  expect(tester.takeException(), isNull);
}

/// The close button stays on screen, and "Planen" with its arrow too (where
/// the page has them).
void expectTopRowReachable(WidgetTester tester) {
  final screen = tester.view.physicalSize.width;
  for (final finder in [closeButton, whenPill, planPart, planArrow]) {
    if (finder.evaluate().isEmpty) continue;
    final rect = tester.getRect(finder);
    expect(rect.left, greaterThanOrEqualTo(0));
    expect(rect.right, lessThanOrEqualTo(screen + 0.5));
  }
  expect(closeButton, findsOneWidget);
}

Future<void> pickMealAndDay(WidgetTester tester) async {
  await tester.tap(whenPill);
  await settle(tester);
  await tester.tap(find.byKey(EatWhenMenu.mealKey(MealType.dinner)));
  await settle(tester);
  await tester.tap(whenPill);
  await settle(tester);
  await tester.tap(find.byKey(EatWhenMenu.pickDayKey));
  await settle(tester);
  await tester.tap(find.text('15').last);
  await settle(tester);
  await tester.tap(find.text('OK'));
  await settle(tester);
}

void main() {
  testWidgets('K59: plan page: "Heute" and "Mittagessen" show whole, no "…"', (
    tester,
  ) async {
    await openPlan(
      tester,
      plannedTodayHaferflocken().copyWith(mealType: MealType.lunch),
    );
    useScreen(tester, _scale);
    await settle(tester);

    expectWhenWhole(tester, ['Heute', 'Mittagessen']);
    expectTopRowReachable(tester);
  });

  testWidgets('K59: eat page "Aus Vorrat essen": "Heute" and '
      '"Mittagessen" show whole, no "…"', (tester) async {
    await openVorratEatPage(tester, _scale);
    await tester.tap(whenPill);
    await settle(tester);
    await tester.tap(find.byKey(EatWhenMenu.mealKey(MealType.lunch)));
    await settle(tester);

    expectWhenWhole(tester, ['Heute', 'Mittagessen']);
    expectTopRowReachable(tester);
    await tester.tap(planArrow);
    await settle(tester);
    expect(planSheetTitle, findsOneWidget, reason: '"Planen" arrow taps');
  });

  testWidgets('K59: eat page "Aus Vorrat essen", a later day: the date on '
      'one line, no meal (diary GP3), no "…"', (tester) async {
    await openVorratEatPage(tester, _scale);
    await pickMealAndDay(tester);

    expect(find.text('Heute'), findsNothing, reason: 'a later day is picked');
    expectWhenWhole(tester, ['15. Dez.']);
    expect(find.text('Abendessen'), findsNothing, reason: 'diary GP3');
    expectTopRowReachable(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('K59: the close button closes the page at text size 2.0', (
    tester,
  ) async {
    await openDetailsPage(tester, _scale);

    await tester.tap(closeButton);
    await settle(tester);
    expect(eatHeader, findsNothing, reason: 'the page closed');
  });
}
