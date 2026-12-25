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
    testWidgets('K121: text size $scale: label, number and "g" of the inedible '
        'share on one line', (tester) async {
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
      // The row of the field holds its label and its unit too.
      final row = find.ancestor(of: field, matching: find.byType(Row)).first;
      Finder inRow(Finder finder) => find.descendant(of: row, matching: finder);
      await tester.enterText(field, '20');
      await dockSettle(tester);

      final number = _baseline(tester, inRow(find.byType(EditableText)));
      final unit = _baseline(tester, inRow(find.text('g')));
      final texts = inRow(find.byType(Text));
      expect(texts, findsNWidgets(2), reason: 'the label and the unit');
      final label = _baseline(tester, texts.first);
      debugPrint('K121 $scale: label $label, number $number, unit $unit');
      expect(unit, moreOrLessEquals(number, epsilon: 0.5), reason: 'unit');
      expect(label, moreOrLessEquals(number, epsilon: 0.5), reason: 'label');
    });
  }
}
