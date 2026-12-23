// K95 (Look) of lib/features/shoppinglist/CRITERIA.md (user 2026-12-17, "A:
// ganz zeigen"; changed 2026-12-22, issue #1068): a note is never cut by "…",
// and an amount with its unit ("500 g") never splits across two lines. Names
// follow K104 now and are not tested here.
//
// The rows "Im Laden" and the tiles at a phone width, at text scale 1.0, 1.3
// and 2.0.
//
// The date: a plan more than a week ahead reads as a date (coordinator).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import 'acceptance_harness.dart';

const _longNote = 'die blaue ohne Minze und mit Fluorid für empfindliche Zähne';

final Finder _dateLine = paragraphWhere(
  (words) => words.contains('24. Dez.'),
  description: 'the line with the date',
);

final Finder _noteLine = paragraphWhere(
  (words) => words.contains('die blaue ohne Minze'),
  description: 'the line with the note',
);

Future<void> _pump(WidgetTester tester, double scale) => pumpListPage(
  tester,
  textScale: scale,
  stored: [
    storedEntry('Zahnpasta', note: _longNote),
    storedEntry('Hackfleisch', note: '500 g'),
    storedEntry('Kidneybohnen', quantity: 2, note: '400 g'),
    storedEntry(
      'Lasagne Bolognese',
      plannedFor: (day: DateTime(2026, 12, 24), mealType: MealType.dinner),
    ),
  ],
);

void main() {
  setUpAll(loadAppFonts);

  for (final scale in [1.0, 1.3, 2.0]) {
    testWidgets('K95: the note under the name Im Laden is not cut at text '
        'scale $scale', (tester) async {
      await _pump(tester, scale);
      await showShop(tester);

      expectShownInFull(tester, _noteLine);
    });

    testWidgets('K95: "500 g" and "400 g" never split Im Laden at text scale '
        '$scale', (tester) async {
      await _pump(tester, scale);
      await showShop(tester);

      final checked =
          expectPartsOnOneLine(
            tester,
            paragraphOf('500 g', within: shopRow('Hackfleisch')),
            ['500 g'],
          ) +
          expectPartsOnOneLine(
            tester,
            paragraphOf('2 × 400 g', within: shopRow('Kidneybohnen')),
            ['400 g'],
          );
      expect(checked, greaterThan(0), reason: 'a part fits and was checked');
    });

    testWidgets('K95: the date "24. Dez." of a far plan stays whole Im Laden '
        'at text scale $scale', (tester) async {
      await _pump(tester, scale);
      await showShop(tester);

      expectShownInFull(tester, _dateLine);
      final checked = expectPartsOnOneLine(tester, _dateLine, ['24. Dez.']);
      expect(checked, greaterThan(0), reason: 'the date fits and was checked');
    });

    testWidgets('K95: "500 g" and "400 g" never split on the tiles at text '
        'scale $scale', (tester) async {
      await _pump(tester, scale);

      final checked =
          expectPartsOnOneLine(
            tester,
            paragraphOf('500 g', within: homeTile('Hackfleisch')),
            ['500 g'],
          ) +
          expectPartsOnOneLine(
            tester,
            paragraphOf('2 × 400 g', within: homeTile('Kidneybohnen')),
            ['400 g'],
          );
      expect(checked, greaterThan(0), reason: 'a part fits and was checked');
    });
  }

  testWidgets('K9: at text size 2.0 the details sheet shows the picture above '
      'the name and breaks no word', (tester) async {
    const name = 'Eiweißbrot - Proteinkorn mit Leinsamen';
    await pumpListPage(
      tester,
      stored: [storedEntry(name)],
      width: 360,
      height: 780,
      textScale: 2,
    );
    await openEntrySheet(tester, name);
    final sheet = find.byType(BottomSheet);
    final title = paragraphOf(name, within: sheet);
    final picture = find.descendant(
      of: sheet,
      matching: find.byType(AppItemPicture),
    );

    expect(
      paintedLines(tester, title).map((line) => line.trim()).join(' '),
      name,
    );
    expect(
      tester.getRect(picture).bottom,
      lessThanOrEqualTo(tester.getRect(title).top),
    );
  });
}
