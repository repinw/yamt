import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_font_test_utils.dart';

import 'p13_pick_harness.dart';

// P32: with the keyboard open, the hits stay visible. A phone 360 x 640 dp,
// a keyboard of 280 dp. Needs the window of #940. The real keyboard with its
// suggestion bar is phone only.

const _keyboard = 280.0;
const _screen = 640.0;

Future<PickWindow> _open(
  WidgetTester tester,
  double scale, {
  PickSeams seams = const PickSeams(),
}) async {
  final w = await PickWindow.open(
    tester,
    run: oneLine('240 g Reis (roh)'),
    stock: [
      for (var i = 0; i < 12; i++) macroFood('c$i', 'Chinakohl $i', 100 + i),
      macroFood('lang', 'Langkornreis', 800),
    ],
    seams: seams,
    textScale: scale,
  );
  await w.tapCard('Hab ich');
  tester.view.physicalSize = const Size(360, _screen);
  tester.view.viewInsets = const FakeViewPadding(bottom: _keyboard);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  return w;
}

Rect _rect(WidgetTester tester, Finder f) => tester.getRect(f.first);

Future<void> _expectReachable(WidgetTester tester, Finder f) async {
  final list = find.descendant(
    of: find.byKey(pickListKey),
    matching: find.byType(Scrollable),
  );
  if (f.evaluate().isEmpty && list.evaluate().isNotEmpty) {
    await tester.scrollUntilVisible(f, 80, scrollable: list.first);
  }
  await tester.ensureVisible(f.first);
  await tester.pump();
  expect(
    _rect(tester, f).bottom,
    lessThanOrEqualTo(_screen - _keyboard + 0.01),
  );
  expect(_rect(tester, f).top, greaterThanOrEqualTo(0));
}

void main() {
  setUpAll(loadRealFonts);
  group('P32', () {
    testWidgets('P32: the sheet goes up to the top of the screen and the '
        'field stays visible', (tester) async {
      final w = await _open(tester, 1);

      expect(_rect(tester, w.sheet).top, lessThan(60));
      expect(
        _rect(tester, w.field).bottom,
        lessThanOrEqualTo(_screen - _keyboard),
      );
      expect(_rect(tester, w.field).top, greaterThanOrEqualTo(0));
    });

    testWidgets('P32: 1.0, a typed word with hits: the first hit stands whole '
        'above the keyboard', (tester) async {
      final w = await _open(tester, 1);
      await w.type('Chinakohl');

      final first = _rect(tester, w.pickRow('c0'));
      expect(first.bottom, lessThanOrEqualTo(_screen - _keyboard + 0.01));
      expect(first.top, greaterThanOrEqualTo(_rect(tester, w.field).bottom));
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets('P32: $scale, a typed word with hits: every hit, the last '
          'included, can be brought above the keyboard', (tester) async {
        final w = await _open(tester, scale);
        await w.type('Chinakohl');

        for (final id in ['c0', 'c5', 'c11']) {
          await _expectReachable(tester, w.pickRow(id));
        }
      });

      testWidgets('P32: $scale, the field empty: "Passt vielleicht", the '
          'rows and "Alles im Vorrat" can be brought above the keyboard', (
        tester,
      ) async {
        final w = await _open(tester, scale);

        await _expectReachable(tester, find.text('Passt vielleicht'));
        await _expectReachable(tester, w.pickRow('lang'));
        await _expectReachable(tester, find.text('Alles im Vorrat'));
        await _expectReachable(tester, w.pickRow('c11'));
      });

      testWidgets('P32: $scale, the offline text can be brought above the '
          'keyboard', (tester) async {
        final w = await _open(
          tester,
          scale,
          seams: const PickSeams(offline: true),
        );
        await w.type('Chinakohl');

        await _expectReachable(
          tester,
          find.textContaining('Ohne Verbindung keine Suche'),
        );
      });
    }

    testWidgets('P32: "Mit KI schätzen" and "Selbst eintragen" are back at '
        'the bottom when the keyboard closes', (tester) async {
      final w = await _open(tester, 1);
      await w.type('Chinakohl');

      tester.view.resetViewInsets();
      await tester.pump(const Duration(milliseconds: 400));

      final ai = find.descendant(
        of: w.sheet,
        matching: find.text('Mit KI schätzen'),
      );
      expect(_rect(tester, ai).bottom, lessThanOrEqualTo(_screen));
      expect(_rect(tester, ai).top, greaterThan(_screen / 2));
    });
  });
}
