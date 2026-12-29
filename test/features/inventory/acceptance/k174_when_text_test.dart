import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_when_menu.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import '../../../support/prepared_meal_test_data.dart';
import 'acceptance_harness.dart' show openMealEatPage, pack, pumpVorrat, settle;
import 'eat_dock_handles.dart';
import 'k58_k59_support.dart';
import 'plan_days_support.dart';

// Source: K174 in lib/features/inventory/CRITERIA.md (user 2026-12-29, #1061,
// "alle ähnliche seiten umbauen"). Today is 12.12.2026.

Finder _colourOf(Finder button) =>
    find.descendant(of: button, matching: find.byType(DecoratedBox)).first;

Future<void> _pickLunch(WidgetTester tester) async {
  await tester.tap(whenPill);
  await settle(tester);
  // The choice covers neither the day and the meal nor the button.
  final choice = tester.getRect(
    find.byKey(EatWhenMenu.mealKey(MealType.sectionOrder.first)),
  );
  expect(choice.top, greaterThanOrEqualTo(tester.getRect(whenText).bottom));
  expect(
    choice.top,
    greaterThanOrEqualTo(tester.getRect(_colourOf(whenPill)).bottom),
  );
  await tester.tap(find.byKey(EatWhenMenu.mealKey(MealType.lunch)));
  await settle(tester);
}

/// X, "Heute" above "Mittagessen", "Ändern", "Planen" with its arrow.
void _expectTopRow(WidgetTester tester) {
  expect(textsUnder(tester, whenText), ['Heute', 'Mittagessen']);
  expect(textsUnder(tester, whenPill), ['Ändern']);
  expect(find.text('Heute · Mittagessen'), findsNothing);
  final lefts = [
    for (final part in [whenPill, planPart, planArrow])
      tester.getTopLeft(part).dx,
  ];
  expect(lefts, [...lefts]..sort());
  final text = tester.getRect(whenText);
  expect(tester.getRect(closeButton).right, lessThanOrEqualTo(text.left));
  // Beside the text, or together under it where they do not fit (K59).
  expect(
    lefts.first >= text.right ||
        tester.getRect(whenPill).top >= text.bottom - 0.5,
    isTrue,
    reason: 'the buttons stand right of the text or under it',
  );
  expect(
    tester.getCenter(whenPill).dy,
    closeTo(tester.getCenter(planPart).dy, 0.5),
    reason: 'the buttons stay together in one row',
  );
}

void main() {
  setUpAll(loadAppFonts);

  for (final scale in [1.0, 2.0]) {
    testWidgets('K174: eat page of a food, text size $scale: day and meal as '
        'text, "Ändern" beside "Planen"', (tester) async {
      await openVorratEatPage(tester, scale);
      await _pickLunch(tester);
      _expectTopRow(tester);
      // Both buttons grow with their word.
      final change = tester.getRect(_colourOf(whenPill));
      final plan = tester.getRect(
        find.descendant(of: planPart, matching: find.byType(Material)).first,
      );
      expect(change.height, closeTo(plan.height, 0.5));
      for (final (word, button, pill) in [
        ('Ändern', whenPill, change),
        ('Planen', planPart, plan),
      ]) {
        final text = tester.getRect(paragraphOf(word, within: button));
        expect(text.top - pill.top, greaterThanOrEqualTo(4 - 0.01));
        expect(pill.bottom - text.bottom, greaterThanOrEqualTo(4 - 0.01));
      }

      await tester.tap(whenText, warnIfMissed: false);
      await settle(tester);
      expect(find.byKey(EatWhenMenu.pickDayKey), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('K174: eat page of a cooked meal', (tester) async {
    useScreen(tester, 1);
    final meal = preparedMealTestData(name: 'Linsencurry');
    final account = await pumpVorrat(
      tester,
      items: [pack('long-1', 500, name: k57Name)],
      now: k57Now,
      openItemId: 'long-1',
      preparedMeals: [meal],
      openMealId: meal.id,
    );
    await openMealEatPage(tester);
    await _pickLunch(tester);
    _expectTopRow(tester);
    expect(account.diary.entries, isEmpty, reason: 'a pick saves nothing');
    expect(account.plans.plans, isEmpty);
  });

  testWidgets('K174: a later day: the text names it, "Einplanen", no '
      '"Planen"; "Ändern" stays alone', (tester) async {
    await openVorratEatPage(tester, 1);
    await _pickLunch(tester);
    await tester.tap(whenPill);
    await settle(tester);
    await tester.tap(find.byKey(EatWhenMenu.pickDayKey));
    await settle(tester);
    await tester.tap(find.text('15').last);
    await tester.tap(find.text('OK'));
    await settle(tester);

    expect(textsUnder(tester, whenText), ['15. Dez.', 'Mittagessen']);
    expect(mainText(tester), 'Einplanen');
    expect(find.text('Planen'), findsNothing);
    expect(textsUnder(tester, whenPill), ['Ändern']);
  });
}
