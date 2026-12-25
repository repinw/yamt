import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'k58_k59_support.dart' show useScreen;

// Source: K148 in lib/features/inventory/CRITERIA.md (#1062).

const _numbers = ['150', '1200', '12,5', '133,3'];

Finder get _editable => find.descendant(
  of: find.byKey(eatDockNumberKey),
  matching: find.byType(EditableText),
);

/// How far the number can be scrolled sideways: zero when all of it shows.
double _hidden(WidgetTester tester) => tester
    .state<ScrollableState>(
      find.descendant(of: _editable, matching: find.byType(Scrollable)),
    )
    .position
    .maxScrollExtent;

/// Whether the digits have the size the theme gives them.
bool _hasUsualSize(WidgetTester tester) =>
    tester.widget<EditableText>(_editable).style.fontSize ==
    Theme.of(tester.element(_editable)).textTheme.headlineMedium!.fontSize;

(Size, Size) _fieldSizes(WidgetTester tester) => (
  tester.getSize(find.byKey(eatDockNumberKey)),
  tester.getSize(find.byKey(eatDockPortionFieldKey)),
);

Future<void> _openPage(WidgetTester tester, double scale, double width) async {
  useScreen(tester, scale, width: width);
  await openItemPage(
    tester,
    stockFood(
      'Bio Magerquark Natur',
      id: 'quark',
      left: 5000,
      weight: '5000 g',
      serving: 150,
    ),
  );
  await dockEnterAmount(tester, '1');
}

void main() {
  setUpAll(loadAppFonts);

  for (final width in [320.0, 360.0]) {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets('K148: $width wide, text size $scale: numbers of up to 5 '
          'characters show whole and the fields keep their size', (
        tester,
      ) async {
        await _openPage(tester, scale, width);
        expect(_hasUsualSize(tester), isTrue, reason: 'a short number');
        final sizes = _fieldSizes(tester);

        for (final number in _numbers) {
          await dockEnterNumber(tester, number);
          expect(numberText(tester), number);
          expect(_hidden(tester), 0, reason: '"$number" shows whole');
          expect(_fieldSizes(tester), sizes, reason: 'fields with "$number"');
          // "133,3" does not fit 320 wide even at the usual text size.
          if (scale == 1.0 && (width == 360 || number != '133,3')) {
            expect(
              _hasUsualSize(tester),
              isTrue,
              reason: '"$number" as before at the usual text size',
            );
          }
        }
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('K148: smaller digits are typed as before: the cursor follows '
      'and a tap selects all', (tester) async {
    await _openPage(tester, 2, 320);
    await tapNumber(tester);

    await typeNumber(tester, '133,3');
    expect(numberText(tester), '133,3');
    expect(numberHasFocus(tester), isTrue);
    expect(
      tester.widget<EditableText>(_editable).controller.selection,
      const TextSelection.collapsed(offset: 5),
    );
    expect(_hidden(tester), 0);

    await tapNumber(tester);
    expect(numberSelected(tester), isTrue);
  });
}
