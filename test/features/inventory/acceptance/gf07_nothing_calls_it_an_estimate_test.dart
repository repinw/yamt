import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/data_export/application/data_export_labels.dart';
import 'package:yamt/features/inventory/domain/food_estimate.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_food_estimate_section.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/direct_diary_eat_harness.dart';
import '../support/generic_food_ways_support.dart';
import 'acceptance_harness.dart';

Future<InventoryItem> _plainReis() async => (await plainFoodResult(
  serverReisRoh,
  name: 'Reis, roh',
  amount: const GenericFoodMeasure(1000),
)).item.copyWith(id: 'reis-1');

/// An AI estimate "Teller Nudeln" in the Vorrat, as the AI page saves it.
InventoryItem _aiFood() {
  const estimate = FoodEstimate(
    name: 'Teller Nudeln',
    portionGrams: 400,
    kcalLean: 500,
    kcalRich: 900,
    per100: GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
      per100Kcal: 160,
      per100Protein: 5,
      per100Carbs: 25,
      per100Fat: 4,
    ),
    ingredients: [],
  );
  final item = InventoryItem.create(
    id: 'ai-1',
    name: 'Teller Nudeln',
    entryDate: DateTime.utc(2026, 11),
    storeName: 'Manual',
    quantity: 1,
    initialAmount: 400,
    currentAmount: 400,
    amountUnit: InventoryAmountUnit.gram,
    weight: '400 g',
    nutrition: estimate.per100,
    aiEstimated: true,
  );
  return item.copyWith(
    productSnapshot: item.productSnapshot.copyWith(
      aiEstimate: const SavedFoodEstimate(
        estimate: estimate,
        level: FoodEstimateLevel.normal,
        description: '',
      ),
    ),
  );
}

void _expectEstimateLook({required bool shown}) {
  final matcher = shown ? findsWidgets : findsNothing;
  expect(textWords('KI-Schätzung'), matcher, reason: 'overline');
  expect(textWords('Neu analysieren'), matcher, reason: 'action');
  for (final level in FoodEstimateLevel.values) {
    expect(
      find.byKey(EatFoodEstimateHeader.levelKey(level)),
      matcher,
      reason: 'choice ${level.name}',
    );
  }
  for (final word in ['mager', 'normal', 'reichhaltig']) {
    expect(textWords(word), matcher, reason: 'choice "$word"');
  }
}

void main() {
  final l10n = lookupAppLocalizations(const Locale('de'));

  testWidgets('GF7: the eat page of a plain food has no "KI-Schätzung", no '
      'choice mager, normal, reichhaltig, no "Neu analysieren"', (
    tester,
  ) async {
    await pumpVorrat(tester, items: [await _plainReis()], openItemId: 'reis-1');

    await openEatPage(tester);

    expect(textWords('Reis, roh'), findsWidgets, reason: 'the page is open');
    _expectEstimateLook(shown: false);
  });

  testWidgets('GF7: counter-check, the eat page of an AI estimate keeps '
      '"KI-Schätzung", the three choices and "Neu analysieren"', (
    tester,
  ) async {
    await pumpVorrat(tester, items: [_aiFood()], openItemId: 'ai-1');

    await openEatPage(tester);

    expect(textWords('Teller Nudeln'), findsWidgets);
    _expectEstimateLook(shown: true);
  });

  testWidgets('GF7: a plain food eaten into the diary is no estimate in the '
      'diary entry and not in the data export', (tester) async {
    final others = WhatOthersRead();
    final app = await pumpDirectDiaryEat(
      tester,
      extraOverrides: others.directOverrides,
    );

    await eatStraightIntoDiary(
      tester,
      await plainFoodEaten(serverReisRoh, name: 'Reis, roh', grams: 100),
    );

    final entry = theEntry(app.diary.entries);
    // The diary shows "≈ Nährwerte geschätzt" exactly for these entries.
    expect(entry.nutritionEstimated, isFalse);
    expect(entry.nutritionPending, isFalse);
    expect(DataExportLabels(l10n, 'de').foodName(entry), 'Reis, roh');
  });

  testWidgets('GF7: counter-check, an estimated entry keeps "≈ Nährwerte '
      'geschätzt" in the diary and "· Nährwerte geschätzt" in the export', (
    tester,
  ) async {
    final others = WhatOthersRead();
    final app = await pumpDirectDiaryEat(
      tester,
      extraOverrides: others.directOverrides,
    );
    await eatStraightIntoDiary(
      tester,
      await plainFoodEaten(serverReisRoh, name: 'Reis, roh', grams: 100),
    );
    final estimated = theEntry(app.diary.entries)
        .copyWith(nutritionEstimated: true);

    expect(estimated.nutritionEstimated, isTrue);
    expect(l10n.diaryEntryNutritionEstimated, '≈ Nährwerte geschätzt');
    expect(
      DataExportLabels(l10n, 'de').foodName(estimated),
      'Reis, roh · Nährwerte geschätzt',
    );
  });
}
