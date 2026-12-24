import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_pages.dart' show phone;

// Source: K141 in lib/features/inventory/CRITERIA.md (#1062, finding 13): a
// portion list with more rows than fit above the dock shows that it goes on:
// the last visible row is cut through about its middle, or the list fades
// out; never a strip of a few dp, never an end exactly at a row edge while
// more rows follow. A list that fits shows all rows whole, without fade.
// Phone only: whether one sees at once that the list goes on.

EatMemory _memoryWith(int own) {
  final memory = EatMemory();
  for (var i = 1; i <= own; i++) {
    memory.seedOwn(
      'Bio Magerquark Natur',
      label: 'Portion $i',
      weight: 10.0 * i,
    );
  }
  return memory;
}

/// How much of each row's text stands inside the open list, 0 to 1.
List<double> _visibleShares(WidgetTester tester) {
  final list = tester.getRect(find.byKey(eatDockPortionListKey));
  final texts = find.descendant(
    of: find.byKey(eatDockPortionListKey),
    matching: find.byType(Text),
  );
  return [
    for (var i = 0; i < texts.evaluate().length; i++)
      () {
        final box = tester.getRect(texts.at(i));
        final inside =
            box.bottom.clamp(list.top, list.bottom) -
            box.top.clamp(list.top, list.bottom);
        return inside / box.height;
      }(),
  ];
}

void main() {
  setUpAll(loadAppFonts);

  for (final (own, height) in [(14, 800.0), (9, 560.0)]) {
    testWidgets('K141: $own own portions on a screen 411 x $height: the '
        'list goes on: the last visible row is cut through or the list '
        'fades, no row with only a strip', (tester) async {
      phone(tester);
      tester.view.physicalSize = Size(411, height);
      await openItemPage(tester, magerquark(), memory: _memoryWith(own));
      await openPortionList(tester);
      final shares = _visibleShares(tester);
      final cut = shares.where((s) => s > 0 && s < 1).toList();
      final fades = find.byKey(eatDockPortionListFadeKey).evaluate().isNotEmpty;
      expect(
        cut.isNotEmpty || fades,
        isTrue,
        reason: 'the list shows that it goes on, shares: $shares',
      );
      for (final share in cut) {
        expect(
          share,
          inInclusiveRange(0.25, 0.75),
          reason: 'a row is cut through about its middle, not a strip',
        );
      }
    });
  }

  testWidgets('K141: a list that fits shows every row whole, without a '
      'fade', (tester) async {
    phone(tester);
    await openItemPage(tester, magerquark());
    await openPortionList(tester);
    expect(
      _visibleShares(tester).every((share) => share >= 0.99),
      isTrue,
      reason: 'all rows whole',
    );
    expect(find.byKey(eatDockPortionListFadeKey), findsNothing);
  });
}
