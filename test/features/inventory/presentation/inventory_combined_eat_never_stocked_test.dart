import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/direct_diary_eat_harness.dart';

void main() {
  testWidgets('Kombinieren eaten at once marks the found food neverStocked', (
    tester,
  ) async {
    final app = await pumpDirectDiaryEat(
      tester,
      items: [foundFood('Magerquark').copyWith(receiptId: 'receipt-1')],
    );
    final stored = (await app.vorrat.readAll()).single;

    await eatCombinedWithFoundFood(
      tester,
      app,
      stored.id,
      200,
      foundFood('Ketchup'),
      50,
    );

    final items = await app.vorrat.readAll();
    expect(items.firstWhere((i) => i.name == 'Ketchup').neverStocked, isTrue);
    expect(
      items.firstWhere((i) => i.name == 'Magerquark').neverStocked,
      isFalse,
    );
  });

  testWidgets('Kombinieren kept as a meal leaves the found food unmarked', (
    tester,
  ) async {
    final app = await pumpDirectDiaryEat(
      tester,
      items: [foundFood('Magerquark').copyWith(receiptId: 'receipt-1')],
    );
    final stored = (await app.vorrat.readAll()).single;

    await eatCombinedWithFoundFood(
      tester,
      app,
      stored.id,
      200,
      foundFood('Ketchup'),
      50,
      keepInStock: true,
    );

    expect(app.meals.meals, hasLength(1), reason: 'the meal is kept');
    final items = await app.vorrat.readAll();
    final ketchup = items.firstWhere((i) => i.name == 'Ketchup');
    expect(ketchup.neverStocked, isFalse);
  });
}
