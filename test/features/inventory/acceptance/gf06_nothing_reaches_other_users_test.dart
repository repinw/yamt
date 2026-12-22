import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_plan_accept_service.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';

import '../../../helpers/direct_diary_eat_harness.dart';
import '../support/generic_food_ways_support.dart';

/// "Reis, roh" in the Vorrat, 1000 g, as a plain food saved earlier.
Future<InventoryItem> _reisInVorrat({
  String id = 'reis-1',
  String name = 'Reis, roh',
  Map<String, Object?> server = serverReisRoh,
}) async {
  final result = await plainFoodResult(
    server,
    name: name,
    amount: const GenericFoodMeasure(1000),
  );
  return result.item.copyWith(id: id);
}

/// What no way may do, after the way did its step.
void _expectNoQuestionAndNothingShared(WhatOthersRead others) {
  expect(
    find.byKey(barcodeQuestionKey),
    findsNothing,
    reason: 'no question for a barcode',
  );
  others.expectNothing();
}

void main() {
  group('GF6 the rig sees sharing (controls with a brand product)', () {
    testWidgets('GF6: a brand product with a barcode, eaten at once, reaches '
        'the catalog and the barcode records', (tester) async {
      final others = WhatOthersRead();
      final app = await pumpDirectDiaryEat(
        tester,
        extraOverrides: others.directOverrides,
      );

      await eatStraightIntoDiary(tester, brandProductEaten());

      expect(theEntry(app.diary.entries).name, 'Vollmilch');
      others.expectBrandProductShared();
    });

    testWidgets('GF6: a brand product without a barcode asks for one', (
      tester,
    ) async {
      final others = WhatOthersRead();
      await pumpDirectDiaryEat(tester, extraOverrides: others.directOverrides);

      await startEatingStraightIntoDiary(
        tester,
        brandProductEaten(barcode: null, skipsBarcodeQuestion: false),
      );

      expect(find.byKey(barcodeQuestionKey), findsOneWidget);
    });
  });

  group('GF6 nothing of a plain food reaches other users', () {
    testWidgets('GF6: eaten at once (diary search, the page of that one '
        'food, or the plus and "Ins Tagebuch")', (tester) async {
      final others = WhatOthersRead();
      final app = await pumpDirectDiaryEat(
        tester,
        extraOverrides: others.directOverrides,
      );

      await eatStraightIntoDiary(
        tester,
        await plainFoodEaten(serverReisRoh, name: 'Reis, roh', grams: 100),
      );

      expect(theEntry(app.diary.entries).name, 'Reis, roh');
      _expectNoQuestionAndNothingShared(others);
    });

    testWidgets('GF6: planned, and the plan later accepted', (tester) async {
      final others = WhatOthersRead();
      final app = await pumpDirectDiaryEat(
        tester,
        extraOverrides: others.directOverrides,
      );
      final tomorrow = DateTime.now().add(const Duration(days: 1));

      await eatStraightIntoDiary(
        tester,
        await plainFoodResult(
          serverReisRoh,
          name: 'Reis, roh',
          amount: const GenericFoodMeasure(100),
          action: InventoryReceiptManualProductAction.eatNow,
          eatRequest: eatRequestOf(100, plannedFor: tomorrow),
        ),
      );

      expect(plansOf(app).plans.map((plan) => plan.name), [
        'Reis, roh',
      ], reason: 'the plan is saved');
      expect(app.diary.entries, isEmpty, reason: 'nothing eaten yet');
      _expectNoQuestionAndNothingShared(others);

      await app.container
          .read(inventoryPlanAcceptServiceProvider)
          .accept(plansOf(app).plans.single, items: const [], meals: const []);
      await settleDirectEat(tester);

      expect(theEntry(app.diary.entries).name, 'Reis, roh');
      _expectNoQuestionAndNothingShared(others);
    });

    testWidgets('GF6: put into the Vorrat ("In den Vorrat", or the page of '
        'that one food)', (tester) async {
      final others = WhatOthersRead();
      final app = await pumpDirectDiaryEat(
        tester,
        extraOverrides: others.directOverrides,
      );

      await putIntoVorrat(
        tester,
        await plainFoodResult(
          serverReisRoh,
          name: 'Reis, roh',
          amount: const GenericFoodMeasure(1000),
        ),
      );

      expect(app.vorrat.items.map((item) => item.name), ['Reis, roh']);
      expect(app.vorrat.items.single.genericFood, isNotNull);
      _expectNoQuestionAndNothingShared(others);
    });

    testWidgets('GF6: a food of a meal (the meal eaten at once with '
        '"Kombinieren")', (tester) async {
      final others = WhatOthersRead();
      final anchor = await _reisInVorrat(
        id: 'gekocht-1',
        name: 'Reis, gekocht',
        server: serverReisGekocht,
      );
      final app = await pumpDirectDiaryEat(
        tester,
        items: [anchor],
        extraOverrides: others.directOverrides,
      );
      final found = (await plainFoodResult(
        serverApfel,
        name: 'Apfel',
        amount: const GenericFoodMeasure(90),
      )).item.copyWith(id: 'apfel-1');

      await eatCombinedWithFoundFood(tester, app, 'gekocht-1', 100, found, 90);

      expect(app.diary.entries, isNotEmpty, reason: 'the meal is eaten');
      _expectNoQuestionAndNothingShared(others);
    });

    testWidgets('GF6: eaten later from the Vorrat', (tester) async {
      final others = WhatOthersRead();
      final app = await pumpDirectDiaryEat(
        tester,
        items: [await _reisInVorrat()],
        extraOverrides: others.directOverrides,
      );

      await eatFromVorrat(tester, app, 'reis-1', 200);

      final entry = theEntry(app.diary.entries);
      expect(entry.name, 'Reis, roh');
      expect(entry.consumedAmount, closeTo(200, 0.0001));
      _expectNoQuestionAndNothingShared(others);
    });

    testWidgets('GF6: picked again from "Zuletzt" (taken from what the item '
        'keeps, without the server)', (tester) async {
      final others = WhatOthersRead();
      final app = await pumpDirectDiaryEat(
        tester,
        extraOverrides: others.directOverrides,
      );
      await putIntoVorrat(
        tester,
        await plainFoodResult(
          serverReisRoh,
          name: 'Reis, roh',
          amount: const GenericFoodMeasure(1000),
        ),
      );
      final kept = app.vorrat.items.single.asGenericFood;
      expect(kept, isNotNull, reason: 'the item keeps its plain food');

      await eatStraightIntoDiary(
        tester,
        genericFoodResult(
          baseItem: plainFoodBase(),
          food: kept!,
          name: kept.name,
          amount: const GenericFoodMeasure(150),
          action: InventoryReceiptManualProductAction.eatNow,
          eatRequest: eatRequestOf(150),
        ),
      );

      final entry = theEntry(app.diary.entries);
      expect(entry.name, 'Reis, roh');
      expect(entry.consumedAmount, closeTo(150, 0.0001));
      expect(entry.totalKcal, closeTo(526.5, 0.001));
      _expectNoQuestionAndNothingShared(others);
    });
  });
}
