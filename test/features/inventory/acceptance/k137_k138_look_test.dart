import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/system_back_test_utils.dart';
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';

// Sources: K137 and K138 (Look) in lib/features/inventory/CRITERIA.md
// (#1062; phone test findings 18 and 7). The colours are compared by
// relation (locked against normal), never by code.

const _plan = Key('eat_page_plan_button');
const _planDays = Key('eat_page_plan_days_button');

/// The divider between "Planen" and its arrow (a key of the builder).
const _planDivider = Key('eat_page_plan_divider');

Color? _fill(Widget widget) => switch (widget) {
  ColoredBox(:final color) => color,
  VerticalDivider(:final color) => color,
  DecoratedBox(decoration: final BoxDecoration d) => d.color,
  _ => null,
};

/// The colours of the three parts of "Planen": the word, the divider and the
/// arrow.
List<Color?> _planColors(WidgetTester tester) {
  expect(find.byKey(_planDivider), findsOneWidget, reason: 'the divider');
  final word = tester.widget<Text>(
    find.descendant(of: find.byKey(_plan), matching: find.byType(Text)).first,
  );
  final divider =
      _fill(tester.widget(find.byKey(_planDivider))) ??
      find
          .descendant(
            of: find.byKey(_planDivider),
            matching: find.byWidgetPredicate((w) => _fill(w) != null),
          )
          .evaluate()
          .map((element) => _fill(element.widget))
          .firstOrNull;
  final arrow = tester.widget<Icon>(
    find.descendant(of: find.byKey(_planDays), matching: find.byType(Icon)),
  );
  return [word.style?.color, divider, arrow.color];
}

void main() {
  testWidgets('K137: "Skyr Natur" with 97 g, I type 1000: "Planen", the '
      'divider and the arrow all show the locked look; I type 90: all three '
      'the normal look again', (tester) async {
    await openItemPage(tester, skyr());
    await dockEnterAmount(tester, '90');
    await tapNumber(tester);
    final normal = _planColors(tester);
    await pressKeys(tester, ['delete', 'delete', '1', '0', '0', '0']);
    expect(numberText(tester), '1000');
    final locked = _planColors(tester);
    for (var part = 0; part < 3; part++) {
      expect(
        locked[part],
        isNot(normal[part]),
        reason: 'part $part (word, divider, arrow) is locked',
      );
    }
    await pressKeys(tester, ['delete', 'delete', 'delete', 'delete', '9', '0']);
    expect(numberText(tester), '90');
    expect(_planColors(tester), normal);
  });

  group('K138: with the keyboard closed the number looks at rest', () {
    Future<void> typedBanane(WidgetTester tester) async {
      await openItemPage(
        tester,
        stockFood('Banane', id: 'banane', left: 1000, initial: 1000, kcal: 89),
      );
      await dockEnterAmount(tester, '130');
      expect(numberText(tester), '130');
    }

    void expectAtRest(WidgetTester tester) {
      expect(numberText(tester), '130');
      expect(numberSelected(tester), isFalse, reason: 'not selected');
      expect(numberHasFocus(tester), isFalse, reason: 'no focus, no green');
    }

    testWidgets('K138: its done key', (tester) async {
      await typedBanane(tester);
      await closeKeyboard(tester);
      expectAtRest(tester);
    });

    testWidgets('K138: system back', (tester) async {
      await typedBanane(tester);
      await openTestKeyboard(tester);
      await pressSystemBack(tester);
      await dockSettle(tester);
      expect(find.byKey(eatDockKey), findsOneWidget, reason: 'page stays');
      expectAtRest(tester);
    });

    testWidgets('K138: system back with a hardware keyboard (the number has '
        'the focus, no keyboard on screen): the first back leaves the page', (
      tester,
    ) async {
      await typedBanane(tester);
      expect(
        tester.view.viewInsets.bottom,
        0,
        reason: 'no keyboard on screen',
      );
      await pressSystemBack(tester);
      await dockSettle(tester);
      expect(find.byKey(eatDockKey), findsNothing, reason: 'the page is left');
    });

    testWidgets('K138: a tap on the page outside the fields', (tester) async {
      await typedBanane(tester);
      await tester.tapAt(const Offset(40, 120));
      await dockSettle(tester);
      expect(keyboardOpen(tester), isFalse);
      expectAtRest(tester);
    });

    testWidgets('K138: I tap the number again: the keyboard opens, the whole '
        'number is selected, the focus line is green', (tester) async {
      await typedBanane(tester);
      await closeKeyboard(tester);
      await tapNumber(tester);
      expectOpensReady(tester, number: '130');
    });
  });
}
