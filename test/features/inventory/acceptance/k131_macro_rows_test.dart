import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart' show settle;
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_handles.dart';
import 'eat_head_pages.dart';
import 'k58_k59_support.dart' show openDetailsPage;

// Source: K131 in lib/features/inventory/CRITERIA.md (#1062): at large text
// the macros stand in rows. The arrangement depends on text size and width
// only, never on the value; no word breaks inside, nothing overflows.

/// Whether the text of [key] stands on one line.
bool _oneLine(WidgetTester tester, Key key) {
  final text = textAt(tester, key);
  final box = tester.renderObject<RenderBox>(find.byKey(key));
  final lineHeight = (text.style?.fontSize ?? 14) * 1.0;
  return box.size.height < lineHeight * 2.2;
}

void main() {
  setUpAll(loadAppFonts);

  final rows = <(double, double, String)>[
    (1.0, 360, 'columns'),
    (1.0, 411, 'columns'),
    (1.6, 411, 'rows'),
    (2.0, 360, 'rows'),
  ];
  for (final (scale, width, expected) in rows) {
    testWidgets('K131: text size $scale, $width wide: the macros stand in '
        '$expected; no word breaks, nothing overflows; typing never switches '
        'it', (tester) async {
      phone(tester, scale: scale, width: width);
      await openItemPage(tester, speisequark(left: 1000));
      expect(find.text('Speisequark Magerstufe'), findsWidgets);
      expect(macroArrangement(tester), expected);
      if (expected == 'columns') {
        expect(eatHeadStrip, findsOneWidget, reason: 'strip');
        expect(find.byKey(eatHeadBrennwertKey), findsNothing);
      } else {
        expect(eatHeadStrip, findsNothing, reason: 'no strip');
        expect(find.byKey(eatHeadBrennwertKey), findsOneWidget);
        final image = tester.getRect(find.byKey(eatHeadImageKey));
        expect(image.width, closeTo(112, 1));
        expect(image.height, closeTo(116, 1), reason: '112 x 116');
      }
      for (final macro in macroWords.keys) {
        expect(_oneLine(tester, eatHeadMacroWordKey(macro)), isTrue);
        expect(_oneLine(tester, eatHeadMacroValueKey(macro)), isTrue);
      }
      if (expected == 'rows') {
        for (final macro in macroWords.keys) {
          final word = tester.getRect(find.byKey(eatHeadMacroWordKey(macro)));
          final value = tester.getRect(find.byKey(eatHeadMacroValueKey(macro)));
          expect(word.right, lessThanOrEqualTo(value.left + 1));
        }
      }
      await dockEnterAmount(tester, '1');
      await tapNumber(tester);
      for (final key in ['9', '9', '9', ',', '9']) {
        await pressKeys(tester, [key]);
        expect(macroArrangement(tester), expected);
      }
      expectMacrosFollowTable(tester);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('K131: text size 1.3, 411 wide: side by side or rows, whole '
      'words either way, and typing never switches it', (tester) async {
    phone(tester, scale: 1.3);
    await openItemPage(tester, speisequark(left: 1000));
    final start = macroArrangement(tester);
    await dockEnterAmount(tester, '999,9');
    expect(macroArrangement(tester), start);
    expect(_oneLine(tester, eatHeadMacroWordKey('carbs')), isTrue);
    expect(textOf(tester, eatHeadMacroWordKey('carbs')), 'Kohlenhydrate');
  });

  testWidgets('K131: in rows the kcal stand as the first row "Brennwert 170 '
      'kcal" above "Fett", no strip', (tester) async {
    phone(tester, scale: 1.6);
    await openItemPage(tester, speisequark());
    await dockEnterAmount(tester, '250');
    expect(eatHeadStrip, findsNothing);
    expect(brennwertText(tester), 'Brennwert 170 kcal');
    expect(
      tester.getRect(find.byKey(eatHeadBrennwertKey)).bottom,
      lessThanOrEqualTo(
        tester.getRect(find.byKey(eatHeadMacroKey('fat'))).top + 1,
      ),
    );
  });

  testWidgets('K131: text size 2.0, 360 wide, diary entry page: typing an '
      'amount whose values are wider ("7,5 g") breaks no word and keeps the '
      'head as high as it was', (tester) async {
    await openDetailsPage(tester, 2, theme: AppTheme.light());
    expect(macroArrangement(tester), 'rows');
    final before = tester.getRect(find.byKey(eatHeadMacrosKey)).height;
    for (final macro in macroWords.keys) {
      expect(
        _oneLine(tester, eatHeadMacroWordKey(macro)),
        isTrue,
        reason: macro,
      );
    }
    await dockEnterAmount(tester, '150');
    await settle(tester);
    expect(macroArrangement(tester), 'rows');
    for (final macro in macroWords.keys) {
      expect(
        _oneLine(tester, eatHeadMacroWordKey(macro)),
        isTrue,
        reason: '$macro stays on one line with the wider value',
      );
    }
    expect(
      tester.getRect(find.byKey(eatHeadMacrosKey)).height,
      closeTo(before, 1),
      reason: 'the head does not grow while I type',
    );
  });
}
