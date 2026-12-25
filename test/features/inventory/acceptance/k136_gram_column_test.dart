import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_label_table.dart';

import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_pages.dart' show phone;

// Source: K136 in lib/features/inventory/CRITERIA.md (#1062; finding 22):
// counting a cooked meal in grams, the table names only the grams. "Chili sin
// Carne": 3 portions of 380 g.

String _header(WidgetTester tester) {
  final table = tester.widget<EatLabelTable>(find.byType(EatLabelTable));
  return norm(table.eatenHeader ?? '');
}

void main() {
  final rows = <(String, String, String)>[
    ('Gramm', '500', '500 g'),
    ('Gramm', '9', '9 g'),
    ('Portion (380 g)', '1', '1 Portion · 380 g'),
    ('Portion (380 g)', '2', '2 Portionen · 760 g'),
  ];
  for (final (field, number, header) in rows) {
    testWidgets('K136: "$field", $number: the column header reads "$header"', (
      tester,
    ) async {
      await openMealPage(tester, chili());
      expect(find.text('Chili sin Carne'), findsWidgets);
      if (field == 'Gramm') {
        await openPortionList(tester);
        await pickPortion(tester, 'Gramm');
      }
      await dockEnterNumber(tester, number);
      expect(portionFieldText(tester), field);
      expect(_header(tester), header);
      expect(_header(tester), isNot(contains('1,316')));
    });
  }

  // A header that needs two lines (changed 2026-12-25, finding 5, orchestrator
  // 2026-12-25): it breaks at the dot, and the dot goes away; each line stays
  // whole. Read from the rendered paragraph, line by line.
  for (final (number, one, first, second) in [
    ('1', '1 Portion · 380 g', '1 Portion', '380 g'),
    ('2', '2 Portionen · 760 g', '2 Portionen', '760 g'),
  ]) {
    for (final (scale, width) in [(1.0, 360.0), (1.6, 360.0), (2.0, 360.0)]) {
      testWidgets('K136: "$one" at text size $scale, $width wide: one line '
          'as it is, or two lines "$first" / "$second" without the dot', (
        tester,
      ) async {
        phone(tester, scale: scale, width: width);
        await openMealPage(tester, chili());
        await dockEnterNumber(tester, number);
        expect(portionFieldText(tester), 'Portion (380 g)');
        final lines = _headerLines(tester);
        expect(lines, isNotEmpty, reason: 'the table has the header');
        if (lines.length == 1) {
          expect(lines.single, one);
        } else {
          expect(lines, [first, second], reason: 'broken at the dot');
        }
        for (final line in lines) {
          expect(line.startsWith('·'), isFalse, reason: 'starts with a dot');
          expect(line.endsWith('·'), isFalse, reason: 'ends with a dot');
        }
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('K136: the narrowest case, "2 Portionen · 760 g" at text size '
      '2.0 on 360 wide, needs two lines and shows "2 Portionen" / "760 g"', (
    tester,
  ) async {
    phone(tester, scale: 2, width: 360);
    await openMealPage(tester, chili());
    await dockEnterNumber(tester, '2');
    expect(_headerLines(tester), ['2 Portionen', '760 g']);
  });
}

/// The lines of the column header "n Portion(en) · m g" as drawn, one string
/// per line, spaces normalised. Empty when the table has no such header.
List<String> _headerLines(WidgetTester tester) {
  final texts = find.descendant(
    of: find.byType(EatLabelTable),
    matching: find.byType(Text),
  );
  for (var i = 0; i < texts.evaluate().length; i++) {
    final text = tester.widget<Text>(texts.at(i));
    final plain = (text.data ?? text.textSpan?.toPlainText() ?? '');
    if (!RegExp(r'^\d+ Portion(en)?[\s·\u00A0\u202F]').hasMatch(norm(plain))) {
      continue;
    }
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(of: texts.at(i), matching: find.byType(RichText)).first,
    );
    final raw = paragraph.text.toPlainText();
    final rows = <int, StringBuffer>{};
    for (var c = 0; c < raw.length; c++) {
      final boxes = paragraph.getBoxesForSelection(
        TextSelection(baseOffset: c, extentOffset: c + 1),
      );
      if (boxes.isEmpty) continue;
      rows.putIfAbsent(boxes.first.top.round(), StringBuffer.new).write(raw[c]);
    }
    final keys = rows.keys.toList()..sort();
    return [
      for (final key in keys)
        if (norm(rows[key].toString()).isNotEmpty) norm(rows[key].toString()),
    ];
  }
  return const [];
}
