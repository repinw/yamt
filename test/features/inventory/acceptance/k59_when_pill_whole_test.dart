import 'package:flutter/widgets.dart';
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
// is 2.0. The pill shows whole; when it does not fit beside "Planen", "Planen"
// goes right-aligned under it (decided, see k59_top_row_layout_test.dart).
const _scale = 2.0;

void expectPillWhole(WidgetTester tester, String words, List<String> parts) {
  final pill = paragraphOf(words, within: whenPill);
  expect(pill, findsOneWidget, reason: 'the pill reads "$words"');
  expectShownInFull(tester, pill);
  expectNotClipped(tester, pill, 'the pill');
  expectPartsOnOneLine(tester, pill, parts);
  expect(tester.takeException(), isNull);
}

/// The close button stays on screen, and "Planen" with its arrow too (where
/// the page has them).
void expectTopRowReachable(WidgetTester tester) {
  final screen = tester.view.physicalSize.width;
  for (final finder in [closeButton, planPart, planArrow]) {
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
  testWidgets('K59: plan page: "Heute · Mittagessen" shows whole, no "…"', (
    tester,
  ) async {
    await openPlan(
      tester,
      plannedTodayHaferflocken().copyWith(mealType: MealType.lunch),
    );
    useScreen(tester, _scale);
    await settle(tester);

    expectPillWhole(tester, 'Heute · Mittagessen', ['Heute']);
    expectTopRowReachable(tester);
  });

  testWidgets('K59: eat page "Aus Vorrat essen": "Heute · Mittagessen" '
      'shows whole, no "…"', (tester) async {
    await openVorratEatPage(tester, _scale);
    await tester.tap(whenPill);
    await settle(tester);
    await tester.tap(find.byKey(EatWhenMenu.mealKey(MealType.lunch)));
    await settle(tester);

    expectPillWhole(tester, 'Heute · Mittagessen', ['Heute']);
    expectTopRowReachable(tester);
    await tester.tap(planArrow);
    await settle(tester);
    expect(planSheetTitle, findsOneWidget, reason: '"Planen" arrow taps');
  });

  testWidgets('K59: eat page "Aus Vorrat essen", a later day: the date on '
      'one line, "Abendessen" whole, no "…"', (tester) async {
    await openVorratEatPage(tester, _scale);
    await pickMealAndDay(tester);

    final pill = paragraphWhere(
      (words) => words.endsWith('· Abendessen') && !words.startsWith('Heute'),
      within: whenPill,
      description: 'the pill with a date and "Abendessen"',
    );
    expect(pill, findsOneWidget, reason: 'a later day is picked');
    expectShownInFull(tester, pill);
    expectNotClipped(tester, pill, 'the pill');
    final words = plainWords(tester.widget<RichText>(pill).text.toPlainText());
    final date = words.substring(0, words.indexOf(' · '));
    expect(date, contains('Dez'), reason: 'the date reads "$date"');
    expectPartsOnOneLine(tester, pill, [date, 'Abendessen']);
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
