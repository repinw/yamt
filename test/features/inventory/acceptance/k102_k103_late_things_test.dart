import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';

// Source: K102 and K103 in lib/features/inventory/CRITERIA.md (#1062): the
// page opens ready (focus, whole number selected, keyboard) and typing
// replaces the selected number. On a phone the keyboard inset appears after
// the focus, and the amount eaten last time arrives late from the memory;
// "250" must still be selected when it is there.

final EatenBefore _last = ateBefore('Bio Magerquark Natur', amount: 250);

/// A phone: 384 x 891 dp.
void _phone(WidgetTester tester) {
  tester.view
    ..devicePixelRatio = 2
    ..physicalSize = const Size(384 * 2, 891 * 2)
    ..padding = const FakeViewPadding(top: 72, bottom: 48)
    ..viewPadding = const FakeViewPadding(top: 72, bottom: 48);
  addTearDown(tester.view.reset);
}

void main() {
  for (final late in [false, true]) {
    final how = late
        ? 'the amount arrives late'
        : 'the amount is there at once';
    testWidgets('K102: 384 x 891, the keyboard inset appears after the '
        'focus, $how: "250" is selected and typing 1, 8, 0 gives 180', (
      tester,
    ) async {
      _phone(tester);
      final memory = EatMemory(before: [_last]);
      if (late) memory.readDelay = const Duration(milliseconds: 600);
      await openItemPage(tester, magerquark(), memory: memory);
      // The keyboard comes up after the focus: first 0, then 384 dp.
      tester.view.viewInsets = const FakeViewPadding(bottom: 768);
      await dockSettle(tester);

      expectOpensReady(tester, number: '250');
      await pressKeys(tester, ['1', '8', '0']);
      expect(numberText(tester), '180');
    });
  }
}
