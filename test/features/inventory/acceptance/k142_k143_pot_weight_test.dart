import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_page_plan_button.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_pot_weighing_section.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_pages.dart' show phone;

// Source: K142 and K143 in lib/features/inventory/CRITERIA.md (#1062,
// findings 26 and 27): "Chili sin Carne" weighed in its pot, empty pot 646 g,
// the field "Topf auf der Waage" open. While I type no error shows; it shows
// after the done key, after leaving the field or after one second without a
// key. A weight not heavier than the pot is locked (main button and "Planen")
// before the error shows. "Planen" never vanishes while I type; the dock keeps
// its height. The field is a filled field with "g", the word is "Topf".

const _error = 'Nicht schwerer als der leere Topf';

PreparedMeal _pot() => chili(portions: 2).copyWith(potTareWeight: 646);

final _pot646 = find.byKey(EatPotWeighingSection.grossKey);

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(_pot646, text);
  await tester.pump(const Duration(milliseconds: 50));
}

void _expectPlan(WidgetTester tester) => expect(
  find.byKey(EatPagePlanButton.planKey),
  findsOneWidget,
  reason: '"Planen" stays in its place',
);

double _dockHeight(WidgetTester tester) =>
    tester.getSize(find.byKey(eatDockKey)).height;

void main() {
  setUpAll(loadAppFonts);

  testWidgets('K142: type 7, then 79: no error line, "Planen" and the main '
      'button stay, locked, the dock keeps its height', (tester) async {
    phone(tester);
    await openMealPage(tester, _pot());
    expect(_pot646, findsOneWidget);
    final height = _dockHeight(tester);
    for (final typed in ['7', '79']) {
      await _type(tester, typed);
      expect(find.text(_error), findsNothing, reason: 'while typing $typed');
      expect(mainEnabled(tester), isFalse, reason: 'locked at $typed');
      _expectPlan(tester);
      expect(_dockHeight(tester), height, reason: 'no growing at $typed');
    }
  });

  testWidgets('K142: type 7, 9, 1 (791): no error, the main button can be '
      'tapped', (tester) async {
    phone(tester);
    await openMealPage(tester, _pot());
    for (final typed in ['7', '79', '791']) {
      await _type(tester, typed);
    }
    expect(find.text(_error), findsNothing);
    expect(mainEnabled(tester), isTrue);
    _expectPlan(tester);
  });

  testWidgets('K142: 500 and the keyboard\'s done key: the error shows, '
      'both stay locked', (tester) async {
    phone(tester);
    await openMealPage(tester, _pot());
    await _type(tester, '500');
    expect(find.text(_error), findsNothing, reason: 'not yet');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await dockSettle(tester);
    expect(find.text(_error), findsOneWidget);
    expect(mainEnabled(tester), isFalse);
    _expectPlan(tester);
  });

  testWidgets('K142: 500 and a tap on the number (leaving the field): the '
      'error shows', (tester) async {
    phone(tester);
    await openMealPage(tester, _pot());
    await _type(tester, '500');
    await tapNumber(tester);
    expect(find.text(_error), findsOneWidget);
    expect(mainEnabled(tester), isFalse);
  });

  testWidgets('K142: 500 and one second without a key: the error shows', (
    tester,
  ) async {
    phone(tester);
    await openMealPage(tester, _pot());
    await _type(tester, '500');
    expect(find.text(_error), findsNothing);
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(_error), findsOneWidget);
    expect(mainEnabled(tester), isFalse);
    _expectPlan(tester);
  });

  testWidgets('K142: after the error: 8, 0, 0 stay red until the weight is '
      'heavier than 646 g; at 800 it is gone and both can be tapped', (
    tester,
  ) async {
    phone(tester);
    await openMealPage(tester, _pot());
    await _type(tester, '500');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await dockSettle(tester);
    expect(find.text(_error), findsOneWidget);
    await _type(tester, '8');
    expect(find.text(_error), findsOneWidget, reason: 'stays at 8');
    expect(mainEnabled(tester), isFalse);
    await _type(tester, '80');
    expect(find.text(_error), findsOneWidget, reason: 'stays at 80');
    await _type(tester, '800');
    expect(find.text(_error), findsNothing, reason: 'gone at 800');
    expect(mainEnabled(tester), isTrue);
  });

  testWidgets('K143: the field is a filled field with "g" after the number, '
      'also when empty; the page says "Topf", never "Behälter"', (
    tester,
  ) async {
    phone(tester);
    await openMealPage(tester, _pot());
    final field = tester.widget<TextField>(_pot646);
    expect(field.decoration?.filled, isTrue, reason: 'a filled field (K119)');
    expect(
      find.descendant(of: _pot646, matching: find.text('g')),
      findsOneWidget,
      reason: '"g" stands there also when the field is empty',
    );
    await _type(tester, '500');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await dockSettle(tester);
    expect(find.text(_error), findsOneWidget);
    expect(find.textContaining('Behälter'), findsNothing);
  });

  testWidgets('K111: after the weighing the hint reads "Dann die Waage auf 0 '
      'stellen und die genommenen Gramm eintragen."', (tester) async {
    phone(tester);
    await openMealPage(tester, _pot());
    await _type(tester, '1180');
    await dockSettle(tester);
    expect(
      find.text(
        'Dann die Waage auf 0 stellen und die genommenen Gramm eintragen.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Tara'), findsNothing);
  });
}
