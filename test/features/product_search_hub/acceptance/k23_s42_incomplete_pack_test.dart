// K23 (S42): a Vorrat pack that lacks kcal, fat, carbs or protein does not
// count as the own pack of a brand hit. The plus collects the hit as a new
// product, and the pack in the Vorrat stays as it is.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../support/fake_search_vorrat.dart';
import 'collect_scenario.dart';
import 'search_hub_scenario.dart';

const _code = '4000000000001';

/// The Skyr that Open Food Facts finds, with every value known.
final OffProductSearchResult _skyrHit = hit(
  'Skyr',
  brand: 'Milbona',
  code: _code,
  serving: 150,
  size: '500 g',
  nutrition: fullLabel(63),
);

/// The pack in the Vorrat with the same barcode and [nutrition].
InventoryItem _pack(GlobalFoodNutrition nutrition) => vorratFood(
  'Skyr',
  brand: 'Milbona',
  barcode: _code,
  serving: 150,
  nutrition: nutrition,
);

void main() {
  final missing = <String, GlobalFoodNutrition>{
    'fat': label(kcal: 63, carbs: 4, protein: 11),
    'carbs': label(kcal: 63, fat: 0.2, protein: 11),
    'protein': label(kcal: 63, fat: 0.2, carbs: 4),
    'kcal': label(fat: 0.2, carbs: 4, protein: 11),
  };
  for (final entry in missing.entries) {
    searchTest('K23 (S42): in Essen the plus on the hit "Skyr", all values '
        'known, takes 150 g as a new product when the pack in the Vorrat '
        'has no ${entry.key} value', (tester) async {
      final app = await openCollecting(
        tester,
        essen,
        vorrat: [_pack(entry.value)],
        hits: [_skyrHit],
      );
      // "Quark" keeps the pack from standing on top as an own pack.
      await typeSearch(tester, 'Quark');
      await collect(tester, 'Skyr Milbona');
      expect(
        find.text(barText('Skyr Milbona', '150 g')),
        findsOneWidget,
        reason: 'the bar',
      );

      await tester.tap(find.text('Ins Tagebuch'));
      await settle(tester);

      expect(app.diary.entries.map((e) => (e.name, e.consumedAmount)), [
        ('Skyr', 150),
      ]);
      expect(
        [
          for (final item in app.vorrat.items)
            if (item.currentAmount > 0) item.currentAmount,
        ],
        [500],
        reason: 'nothing was taken from the pack in the Vorrat',
      );
    });
  }

  searchTest('K23 (S42): the same hit with a complete pack does take from '
      'the Vorrat (the rule only skips incomplete packs)', (tester) async {
    final app = await openCollecting(
      tester,
      essen,
      vorrat: [_pack(fullLabel(63))],
      hits: [_skyrHit],
    );
    await typeSearch(tester, 'Quark');
    await collect(tester, 'Skyr Milbona');
    await tester.tap(find.text('Ins Tagebuch'));
    await settle(tester);

    expect(
      [
        for (final item in app.vorrat.items)
          if (item.currentAmount > 0) item.currentAmount,
      ],
      [350],
    );
  });
}
