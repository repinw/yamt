import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';

// Source: K121 in lib/features/inventory/CRITERIA.md (#1062): the unit of the
// inedible share stands on the line of the number. Measured with the app fonts.

double _baseline(WidgetTester tester, Finder finder) {
  final box = tester.renderObject<RenderBox>(finder);
  return box.localToGlobal(Offset.zero).dy +
      box.getDryBaseline(box.constraints, TextBaseline.alphabetic)!;
}

void main() {
  setUpAll(loadAppFonts);

  for (final scale in [1.0, 2.0]) {
    testWidgets('K121: text size $scale: number and "g" of the inedible '
        'share on one line, the label above', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await openItemPage(tester, magerquark());
      final link = find.text('Nicht essbaren Anteil abziehen');
      await tester.ensureVisible(link);
      await tester.tap(link);
      await dockSettle(tester);

      final field = find.descendant(
        of: find.byKey(eatPageScrollKey),
        matching: find.byType(TextField),
      );
      expect(field, findsOneWidget, reason: 'the field of the inedible share');
      Finder inField(Finder finder) =>
          find.descendant(of: field, matching: finder);
      // Theme F3 and F11: empty, the label stands inside and "–" has its unit.
      expect(inField(find.text('Nicht essbarer Anteil')), findsOneWidget);
      expect(
        inField(find.textContaining('– g', findRichText: true)),
        findsOneWidget,
      );
      await tester.enterText(field, '20');
      await dockSettle(tester);

      final number = _baseline(tester, inField(find.byType(EditableText)));
      final unit = _baseline(tester, inField(find.text('g')));
      debugPrint('K121 $scale: number $number, unit $unit');
      expect(unit, moreOrLessEquals(number, epsilon: 0.5), reason: 'unit');
      // Theme F11: the unit stands directly behind the number.
      expect(
        tester.getRect(inField(find.text('g'))).left -
            tester.getRect(inField(find.byType(EditableText))).right,
        inInclusiveRange(0.5, 12 * scale),
        reason: 'the unit stands directly behind the number',
      );
      // Theme F3 (K121, changed 2026-12-27): the label stands small at the
      // top inside the field, above the number.
      final label = inField(find.text('Nicht essbarer Anteil'));
      expect(label, findsOneWidget, reason: 'the label inside the field');
      expect(
        tester.getRect(label).bottom,
        lessThanOrEqualTo(
          tester.getRect(inField(find.byType(EditableText))).top + 2,
        ),
        reason: 'the label stands above the number',
      );
    });
  }
}
