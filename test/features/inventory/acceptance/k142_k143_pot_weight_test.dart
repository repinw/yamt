import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_label_table.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_page_plan_button.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_pot_weighing_section.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_handles.dart';
import 'eat_head_pages.dart' show phone;

// Source: K142 and K143 in lib/features/inventory/CRITERIA.md (#1062,
// findings 26 and 27): "Chili sin Carne" weighed in its pot, empty pot 646 g,
// the field "Topf auf der Waage" open. While I type no error shows; it shows
// after the done key, after leaving the field or after one second without a
// key. A weight not heavier than the pot is locked (main button and "Planen")
// before the error shows. "Planen" never vanishes while I type; the dock keeps
// its height. The field is a filled field with "g", the word is "Topf".

const _error = 'Nicht schwerer als der leere Topf';
const _reminder = 'Seit dem letzten Wiegen kann Wasser verdunstet sein.';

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

  testWidgets('K142: the error line takes the place of the reminder above '
      'the field: the reminder goes while the error shows and the dock does '
      'not grow', (tester) async {
    phone(tester);
    await openMealPage(tester, _pot());
    expect(
      find.textContaining(_reminder),
      findsOneWidget,
      reason: 'the reminder stands above the field first',
    );
    final height = _dockHeight(tester);
    await _type(tester, '500');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await dockSettle(tester);
    expect(find.text(_error), findsOneWidget);
    expect(find.textContaining(_reminder), findsNothing, reason: 'replaced');
    expect(
      _dockHeight(tester),
      lessThanOrEqualTo(height),
      reason: 'the dock does not grow for the error line',
    );
  });

  testWidgets('K142: 384 x 832, keyboard open, the error shows: "Fett", '
      '"Kohlenhydrate" and "Eiweiß" under the numbers stay readable, the '
      'table does not cover them', (tester) async {
    phone(tester, width: 384);
    tester.view.physicalSize = const Size(384, 832);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await openMealPage(tester, _pot());
    await _type(tester, '500');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await dockSettle(tester);
    expect(find.text(_error), findsOneWidget);
    final dock = tester.getRect(find.byKey(eatDockKey));
    for (final macro in macroWords.keys) {
      final word = find.byKey(eatHeadMacroWordKey(macro));
      expect(word, findsOneWidget, reason: macro);
      final rect = tester.getRect(word);
      for (final table in find.byType(EatLabelTable).evaluate()) {
        final tableRect = tester.getRect(find.byWidget(table.widget));
        expect(
          rect.overlaps(tableRect),
          isFalse,
          reason: 'the table $tableRect does not cover the word of $macro',
        );
      }
      expect(
        rect.bottom,
        lessThanOrEqualTo(dock.top + 1),
        reason: 'the dock does not cover the word of $macro',
      );
      expect(rect.top, greaterThanOrEqualTo(0));
    }
  });

  testWidgets('K142: after the error I empty the field: the error is gone, '
      'the page is as before the weighing, the main button and "Planen" can '
      'be tapped as with an empty field', (tester) async {
    phone(tester);
    await openMealPage(tester, _pot());
    bool planEnabled() =>
        tester
            .widget<FilledButton>(find.byKey(EatPagePlanButton.planKey))
            .onPressed !=
        null;
    final mainBefore = mainEnabled(tester);
    final planBefore = planEnabled();
    final heightBefore = _dockHeight(tester);
    await _type(tester, '500');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await dockSettle(tester);
    expect(find.text(_error), findsOneWidget);
    expect(mainEnabled(tester), isFalse);

    await _type(tester, '');
    await dockSettle(tester);

    expect(find.text(_error), findsNothing, reason: 'the error is gone');
    expect(
      mainEnabled(tester),
      mainBefore,
      reason: 'the main button as with an empty field',
    );
    _expectPlan(tester);
    expect(planEnabled(), planBefore, reason: '"Planen" as before');
    expect(_dockHeight(tester), heightBefore, reason: 'as before weighing');
  });
}
