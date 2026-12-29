import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';

// Source: K120 in lib/features/inventory/CRITERIA.md (#1062): the unit of a
// new portion stands on the line of the number. Measured with the app fonts.

final Finder _amountField = find.byKey(eatDockNewPortionAmountKey);
final Finder _number = find.descendant(
  of: _amountField,
  matching: find.byType(EditableText),
);
final Finder _unit = find.descendant(
  of: _amountField,
  matching: find.text('g'),
);

double _baseline(WidgetTester tester, Finder finder) {
  final box = tester.renderObject<RenderBox>(finder);
  return box.localToGlobal(Offset.zero).dy +
      box.getDryBaseline(box.constraints, TextBaseline.alphabetic)!;
}

/// Whether the unit is painted: no ancestor hides it.
bool _unitShows(WidgetTester tester) => tester
    .widgetList<AnimatedOpacity>(
      find.ancestor(of: _unit, matching: find.byType(AnimatedOpacity)),
    )
    .every((widget) => widget.opacity == 1);

void main() {
  setUpAll(loadAppFonts);

  for (final scale in [1.0, 2.0]) {
    for (final (state, amount, focused) in [
      ('without focus', 250, false),
      ('with focus', 250, true),
      ('empty without focus', null, false),
    ]) {
      testWidgets('K120: text size $scale, "Menge" $state: "g" on the line of '
          'the number, directly behind it', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await openItemPage(
          tester,
          magerquark(),
          before: [
            if (amount != null)
              ateBefore('Bio Magerquark Natur', amount: amount.toDouble()),
          ],
        );
        await openPortionList(tester);
        await pickPortion(tester, '+ Neue Portion');
        if (focused) {
          await tester.tap(_amountField);
          await dockSettle(tester);
        }
        final number = tester.widget<EditableText>(_number);
        expect(number.controller.text, amount == null ? '' : '$amount');
        expect(number.focusNode.hasFocus, focused);

        expect(_unit, findsOneWidget);
        expect(_unitShows(tester), isTrue, reason: 'the unit is painted');
        final field = tester.getRect(_amountField);
        final unit = tester.getRect(_unit);
        debugPrint(
          'K120 $scale $state: number ${_baseline(tester, _number)}, '
          'unit ${_baseline(tester, _unit)}, height ${field.height}, '
          'right gap ${field.right - unit.right}',
        );
        final numberBox = tester.getRect(_number);
        expect(
          unit.left - numberBox.right,
          amount == null
              ? inInclusiveRange(-4, 0)
              : inInclusiveRange(0.5, 12 * scale),
          reason: 'the unit stands directly behind the number (F11)',
        );
        expect(
          field.right - unit.right,
          greaterThan(field.width / 2),
          reason: 'not at the right end of the field',
        );
        expect(
          field.height,
          tester.getSize(find.byKey(eatDockNewPortionNameKey)).height,
          reason: 'as high as "Name"',
        );
        expect(
          _baseline(tester, _unit),
          moreOrLessEquals(_baseline(tester, _number), epsilon: 0.5),
          reason: 'the unit stands on the baseline of the number',
        );
      });
    }
  }
}
