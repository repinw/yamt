// K12 (S74): "Zuletzt" keeps its place at large text when the keyboard goes
// away and comes back, with and without the buttons at the end.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:yamt/core/theme/app_theme.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'collect_scenario.dart';
import 'search_hub_scenario.dart';

/// The offset of the scrolling list of the page: the one that can scroll most.
ScrollPosition _list(WidgetTester tester) {
  final positions =
      [
          for (final element in find.byType(Scrollable).evaluate())
            ((element as StatefulElement).state as ScrollableState).position,
        ].where((p) => p.axis == Axis.vertical).toList()
        ..sort((a, b) => b.maxScrollExtent.compareTo(a.maxScrollExtent));
  expect(positions, isNotEmpty, reason: 'a scrolling list');
  return positions.first;
}

Future<void> _keyboard(WidgetTester tester, {required double height}) async {
  tester.view.viewInsets = FakeViewPadding(bottom: height * 3);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  setUpAll(loadAppFonts);

  for (final collected in [false, true]) {
    searchTest('K12 (S74): text 2.0, 360 x 640 dp, '
        '${collected ? 'something' : 'nothing'} collected, many "Zuletzt" '
        'foods, scrolled down: the keyboard closes and opens, the place '
        'stays', (tester) async {
      await openCollecting(
        tester,
        essen,
        vorrat: [
          for (var i = 0; i < 30; i++)
            vorratFood(
              'Lebensmittel ${i.toString().padLeft(2, '0')}',
              manual: true,
            ),
        ],
        width: 360,
        textScale: 2,
        theme: AppTheme.light(),
      );
      tester.view.physicalSize = const Size(360 * 3, 640 * 3);
      addTearDown(tester.view.resetViewInsets);
      await tester.pump();
      if (collected) await collect(tester, 'Lebensmittel 00');
      await _keyboard(tester, height: 260);
      expect(find.text('Zuletzt'), findsWidgets, reason: 'the start page');

      _list(tester).jumpTo(500);
      await tester.pump();
      final before = _list(tester).pixels;
      expect(before, closeTo(500, 1), reason: 'scrolled down');

      await _keyboard(tester, height: 0);
      final closed = _list(tester);
      expect(
        closed.pixels,
        closeTo(before.clamp(0, closed.maxScrollExtent), 1),
        reason: 'keyboard closed: the place stays (apart from the clamp)',
      );
      final atClosed = closed.pixels;

      await _keyboard(tester, height: 260);
      expect(
        _list(tester).pixels,
        closeTo(atClosed, 1),
        reason: 'keyboard open again: the place stays',
      );
    });
  }
}
