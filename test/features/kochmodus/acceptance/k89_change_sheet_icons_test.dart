// K89 (Look): every answer of "Was hast du da?" has its icon in front, as the
// actions of the sheet of a row do; the texts and answers stay.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_change_sheet.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import 'after_phone_test_harness.dart';

const List<(KochmodusChange, IconData, String)> _rows = [
  (KochmodusChange.have, Icons.check_rounded, 'Hab ich'),
  (KochmodusChange.swap, Icons.swap_horiz_rounded, 'Austauschen'),
  (KochmodusChange.shop, Icons.shopping_cart_rounded, 'Kaufen'),
  (KochmodusChange.ignore, Icons.close_rounded, 'Weglassen'),
];

void main() {
  setUpAll(loadAppFonts);

  KochmodusChange? picked;

  Future<void> open(WidgetTester tester, {double textScale = 1}) {
    picked = null;
    return openSheetAlone(
      tester,
      (context) async => picked = await KochmodusChangeSheet.show(
        context,
        title: 'Was hast du da?',
        line: '200 g Rinderhackfleisch',
        answers: KochmodusChange.values,
      ),
      textScale: textScale,
    );
  }

  Finder row(KochmodusChange answer) =>
      find.byKey(KochmodusChangeSheet.answerKey(answer));

  testWidgets('K89: every answer has its icon before its name', (tester) async {
    await open(tester);

    for (final (answer, icon, name) in _rows) {
      final found = find.descendant(
        of: row(answer),
        matching: find.byIcon(icon),
      );
      expect(found, findsOneWidget, reason: 'the icon of "$name"');
      expect(
        tester.getRect(found).right,
        lessThanOrEqualTo(
          tester.getRect(paragraphOf(name, within: row(answer))).left,
        ),
      );
    }
  });

  for (final (answer, _, name) in _rows) {
    testWidgets('K89: "$name" still answers with itself', (tester) async {
      await open(tester);

      await tester.tap(row(answer));
      await tester.pumpAndSettle();

      expect(picked, answer);
    });
  }

  testWidgets('K89: at text size 2.0 nothing overflows and the last answer '
      'can be reached', (tester) async {
    await open(tester, textScale: 2);

    expect(tester.takeException(), isNull);
    await tester.ensureVisible(row(KochmodusChange.ignore));
    await tester.pumpAndSettle();
    await tester.tap(row(KochmodusChange.ignore));
    await tester.pumpAndSettle();
    expect(picked, KochmodusChange.ignore);
  });
}
