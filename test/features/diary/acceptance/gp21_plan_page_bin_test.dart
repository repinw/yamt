import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/food_snack_bar_test_utils.dart';
import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import '../../inventory/acceptance/acceptance_harness.dart' show settle;
import 'am_harness.dart';

// Source: GP21 in lib/features/diary/CRITERIA.md (user 2026-12-31, "plan
// braucht mülleimer symbol neben "wie geplant essen""). German texts. The
// tests run on 12.12.2026.

final Finder _bin = find.byKey(eatDockBinKey);

/// The bin stands in the row of the main button, left of it, in full view and
/// ready to be tapped.
void _expectBin(WidgetTester tester) {
  expect(
    find.descendant(of: find.byKey(eatDockKey), matching: _bin),
    findsOneWidget,
  );
  final bin = tester.getRect(_bin);
  final main = tester.getRect(mainButton);
  expect(bin.right, lessThanOrEqualTo(main.left + 1));
  expect(bin.center.dy, closeTo(main.center.dy, 1));
  expect(bin.left, greaterThanOrEqualTo(0));
  expect(_bin.hitTestable(), findsOneWidget);
  expect(
    find.descendant(
      of: _bin,
      matching: find.byIcon(Icons.delete_outline_rounded),
    ),
    findsOneWidget,
  );
  expect(tester.widget<IconButton>(_bin).tooltip, 'Aus Plan entfernen');
}

void main() {
  setUpAll(loadAppFonts);

  for (final (day, plan, canEat) in [
    ('today', haferflocken(), true),
    ('tomorrow', plannedHaferflocken(), false),
  ]) {
    testWidgets('GP21: a plan for $day has the bin left of "Wie geplant '
        'gegessen"; a tap removes the plan without a question, "Rückgängig" '
        'brings it back', (tester) async {
      final account = await openPlan(tester, plan);
      expect(mainText(tester), 'Wie geplant gegessen');
      expect(mainEnabled(tester), canEat);
      _expectBin(tester);

      await tester.tap(_bin);
      await settle(tester);
      expect(questionIsOpen(), isFalse);
      expect(account.plans.plans, isEmpty);
      expect(account.log.entries, isEmpty);
      expect(find.byKey(eatDockKey), findsNothing);
      expectFoodSnackBar(
        tester,
        'Haferflocken aus dem Plan entfernt',
        'Haferflocken',
      );

      await tester.tap(find.text('Rückgängig'));
      await settle(tester);
      expect(account.plans.plans.single.toJson(), plan.toJson());
    });
  }

  testWidgets('GP21: with the keyboard open and another amount typed, the bin '
      'stands beside "Plan speichern" above the keyboard and removes the '
      'plan', (tester) async {
    final account = await openPlan(tester, plannedHaferflocken());
    await tapNumber(tester);
    const keyboard = 280.0;
    tester.view.viewInsets = FakeViewPadding(
      bottom: keyboard * tester.view.devicePixelRatio,
    );
    addTearDown(tester.view.resetViewInsets);
    await typeNumber(tester, '80');
    await settle(tester);

    expect(keyboardOpen(tester), isTrue);
    expect(mainText(tester), 'Plan speichern');
    _expectBin(tester);
    final screen =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    expect(tester.getRect(_bin).bottom, lessThanOrEqualTo(screen - keyboard));

    await tester.tap(_bin);
    await settle(tester);
    expect(questionIsOpen(), isFalse);
    expect(account.plans.plans, isEmpty);
  });

  testWidgets('GP21: at text size 2.0 the bin stands in full beside the main '
      'button', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openPlan(tester, haferflocken());
    // The width of a small phone.
    tester.view.physicalSize =
        const Size(360, 780) * tester.view.devicePixelRatio;
    await settle(tester);
    _expectBin(tester);
    expect(tester.getRect(mainButton).right, lessThanOrEqualTo(360));
    expect(tester.takeException(), isNull);
  });

  testWidgets('GP21: the card "Plan" holds only "Auch planen für…"', (
    tester,
  ) async {
    await openPlan(tester, plannedHaferflocken());
    expect(find.text('Auch planen für…'), findsOneWidget);
    expect(find.text('Aus Plan entfernen'), findsNothing);
  });
}
