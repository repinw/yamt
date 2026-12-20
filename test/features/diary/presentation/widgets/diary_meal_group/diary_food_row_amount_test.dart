// K59: the amount under the kcal of a food row stays whole on one line, the
// name gives way (the master test of K59 has no amount in its entries).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_food_row.dart';

import '../../../acceptance/name_in_full_harness.dart';

void main() {
  for (final scale in nameInFullScales) {
    testWidgets('K59: kcal and amount of a row stay whole on one line '
        '(text size $scale)', (tester) async {
      const amount = '250 g Port.';
      await pumpPhone(
        tester,
        DiaryFoodRow(
          thumb: const SizedBox.square(dimension: 32),
          name: 'Haferflocken mit Milch und Banane',
          kcalText: '90 kcal',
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
