import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_food_row.dart';

import '../../../../../helpers/app_font_test_utils.dart';
import '../../../acceptance/name_in_full_harness.dart';

void main() {
  // The test font is one em wide per glyph, far wider than the real one.
  setUpAll(loadRealFonts);

  for (final scale in nameInFullScales) {
    testWidgets('K59: kcal and amount of a row stay whole on one line '
        '(text size $scale)', (tester) async {
      const amount = '250 g Port.';
      await pumpPhone(
        tester,
        DiaryFoodRow(
          picture: const SizedBox.expand(),
          name: 'Haferflocken mit Milch und Banane',
          kcal: '90 kcal',
          amount: amount,
          onTap: () {},
        ),
        scale: scale,
      );

      expect(tester.takeException(), isNull);
      expectOneLine(tester, find.text('90 kcal'), 'the kcal');
      expectOneLine(tester, find.text(amount), 'the amount');
      expectShownInFull(
        tester,
        find.text('Haferflocken mit Milch und Banane'),
        'the name',
      );
    });
  }
}
