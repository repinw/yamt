import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';

import '../../../helpers/direct_diary_eat_harness.dart';
import '../support/generic_food_ways_support.dart';

/// One row of the table of GF1.
typedef _Row = ({
  String entered,
  Map<String, Object?> server,
  String rowName,
  double amount,
  ConsumedUnit unit,
  String name,
  double kcal,
  double fat,
  double carbs,
  double protein,
  String icon,
});

const _rows = <_Row>[
  (
    entered: 'Apfel, 90 g',
    server: serverApfel,
    rowName: 'Apfel',
    amount: 90,
    unit: ConsumedUnit.grams,
    name: 'Apfel',
    kcal: 52.2,
    fat: 0.45,
    carbs: 10.53,
    protein: 0.378,
    icon: 'apfel',
  ),
  (
    entered: 'Apfel, "1 Stück, groß"',
    server: serverApfel,
    rowName: 'Apfel',
    amount: 165,
    unit: ConsumedUnit.grams,
    name: 'Apfel',
    kcal: 95.7,
    fat: 0.825,
    carbs: 19.305,
    protein: 0.693,
    icon: 'apfel',
  ),
  (
    entered: 'Reis, gekocht, 160 g',
    server: serverReisGekocht,
    rowName: 'Reis, gekocht',
    amount: 160,
    unit: ConsumedUnit.grams,
    name: 'Reis, gekocht',
    kcal: 187.2,
    fat: 0.56,
    carbs: 39.68,
    protein: 5.28,
    icon: 'reis',
  ),
  (
    entered: 'Milch, 3,5 % Fett, 200 ml',
    server: serverMilch,
    rowName: 'Milch, 3,5 % Fett',
    amount: 200,
    unit: ConsumedUnit.milliliters,
    name: 'Milch, 3,5 % Fett',
    kcal: 124,
    fat: 6.98,
    carbs: 8.06,
    protein: 7.1,
    icon: 'milch',
  ),
];

void main() {
  for (final row in _rows) {
    testWidgets('GF1: ${row.entered} is eaten into the diary as "${row.name}", '
        '${row.amount} ${row.unit.jsonValue}, ${row.kcal} kcal', (
      tester,
    ) async {
      final others = WhatOthersRead();
      final app = await pumpDirectDiaryEat(
        tester,
        extraOverrides: others.directOverrides,
      );

      await eatStraightIntoDiary(
        tester,
        await plainFoodEaten(row.server, name: row.rowName, grams: row.amount),
      );

      final entry = theEntry(app.diary.entries);
      expect(entry.name, row.name);
      expect(entry.consumedAmount, closeTo(row.amount, 0.0001));
      expect(entry.consumedUnit, row.unit);
      expect(entry.totalKcal, closeTo(row.kcal, 0.001));
      expect(entry.totalFat, closeTo(row.fat, 0.001));
      expect(entry.totalCarbs, closeTo(row.carbs, 0.001));
      expect(entry.totalProtein, closeTo(row.protein, 0.001));
      // Must not: a brand line, a photo.
      expect(entry.brand, isNull);
      expect(entry.imageUrl, isNull);
    });

    testWidgets('GF1: ${row.entered}: the entry shows the drawn icon of the '
        'hit, `${row.icon}`', (tester) async {
      final others = WhatOthersRead();
      final app = await pumpDirectDiaryEat(
        tester,
        extraOverrides: others.directOverrides,
      );

      await eatStraightIntoDiary(
        tester,
        await plainFoodEaten(row.server, name: row.rowName, grams: row.amount),
      );

      expect(theEntry(app.diary.entries).icon, ItemIcon.given(row.icon));
    });
  }

  testWidgets('GF1: the entry is not shown with a barcode question', (
    tester,
  ) async {
    final others = WhatOthersRead();
    final app = await pumpDirectDiaryEat(
      tester,
      extraOverrides: others.directOverrides,
    );

    await eatStraightIntoDiary(
      tester,
      await plainFoodEaten(serverApfel, name: 'Apfel', grams: 90),
    );

    expect(theEntry(app.diary.entries).name, 'Apfel');
    expect(find.byKey(barcodeQuestionKey), findsNothing);
  });

  testWidgets('GF1: a diary entry of a plain food whose amount changes keeps '
      'its values per 100 g: Apfel 90 g changed to 180 g shows 104,4 kcal', (
    tester,
  ) async {
    final others = WhatOthersRead();
    final app = await pumpDirectDiaryEat(
      tester,
      extraOverrides: others.directOverrides,
    );
    await eatStraightIntoDiary(
      tester,
      await plainFoodEaten(serverApfel, name: 'Apfel', grams: 90),
    );
    final eaten = theEntry(app.diary.entries);

    // The diary's own way of changing an amount: the entry keeps its values
    // per 100 g and takes the total from the new amount.
    final changed = eaten.copyWith(consumedAmount: 180).recalculateTotals();

    expect(changed.name, 'Apfel');
    expect(changed.per100Kcal, closeTo(58, 0.0001));
    expect(changed.totalKcal, closeTo(104.4, 0.001));
  });
}
