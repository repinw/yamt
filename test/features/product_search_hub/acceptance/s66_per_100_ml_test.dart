// S66 (K12, K17, K23): a brand hit whose values the server gave per 100 ml
// counts per 100 ml, also without a package size. Own file: needs
// `OffProductSearchResult.per100Ml` and does not compile before the builder
// adds it.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../support/fake_search_vorrat.dart';
import 'a2_support.dart';
import 'collect_scenario.dart';
import 'search_hub_scenario.dart';

var _count = 0;

/// A hit as the server sends it; [per100Ml] says its values are per 100 ml.
OffProductSearchResult _hit(
  String name, {
  required String brand,
  required GlobalFoodNutrition nutrition,
  required bool per100Ml,
  String? size,
}) => OffProductSearchResult(
  code: 's66-${_count++}',
  name: name,
  brand: brand,
  packageWeight: size,
  score: 1,
  nutrition: nutrition,
  per100Ml: per100Ml,
);

void main() {
  searchTest('S66 (A2): "Olivenöl", size "1unknown", values per 100 ml, '
      'shows no "ml" at the right end (K50)', (tester) async {
    await openSearch(
      tester,
      ways['Essen']!,
      hits: [
        _hit(
          'Olivenöl',
          brand: 'Bertolli',
          size: '1unknown',
          nutrition: label(kcal: 828, fat: 92, carbs: 0, protein: 0),
          per100Ml: true,
        ),
      ],
    );
    await typeSearch(tester, 'Olivenöl');
    final text = rowText(tester, rowOf('Bertolli'));
    expect(endOf(tester, rowOf('Bertolli'), ['Bertolli']), '100 ml');
    expect(text, isNot(contains('je 100')));
  });

  searchTest('S66 (A2): "Milch" without size, values per 100 ml, shows no '
      '"ml" (K50)', (tester) async {
    await openSearch(
      tester,
      ways['Essen']!,
      hits: [
        _hit(
          'Milch',
          brand: 'Weihenstephan',
          nutrition: label(kcal: 64, fat: 3.5, carbs: 4.8, protein: 3.4),
          per100Ml: true,
        ),
      ],
    );
    await typeSearch(tester, 'Milch');
    final text = rowText(tester, rowOf('Weihenstephan'));
    expect(endOf(tester, rowOf('Weihenstephan'), ['Weihenstephan']), '100 ml');
    expect(text, isNot(contains('je 100')));
  });

  searchTest('S66 (A2): "Orangensaft", size "1l", server values per 100 g, '
      'shows no "ml" and no size in Essen; it still counts per 100 ml, so the '
      'plus takes 100 ml (K50, K23)', (tester) async {
    await openCollecting(
      tester,
      essen,
      hits: [
        _hit(
          'Orangensaft',
          brand: 'Hohes C',
          size: '1l',
          nutrition: label(kcal: 41, fat: 0.1, carbs: 9, protein: 0.6),
          per100Ml: false,
        ),
      ],
    );
    await typeSearch(tester, 'Orangensaft');
    expectTitle(tester, rowOf('Hohes C'), ['Hohes C'], exact: 'Hohes C');
    expect(endOf(tester, rowOf('Hohes C'), ['Hohes C']), '100 ml');
    await collect(tester, 'Hohes C');
    expect(
      find.text(barText('Hohes C', '100 ml')),
      findsOneWidget,
      reason: 'it counts per 100 ml, S28',
    );
  });

  searchTest('S66: a hit without size and values per 100 g shows no basis of '
      'its own', (tester) async {
    await openSearch(
      tester,
      ways['Essen']!,
      hits: [
        _hit(
          'Quark',
          brand: 'Milbona',
          nutrition: label(kcal: 67, fat: 0.2, carbs: 4, protein: 12),
          per100Ml: false,
        ),
      ],
    );
    await typeSearch(tester, 'Quark');
    final text = rowText(tester, rowOf('Milbona'));
    expect(endOf(tester, rowOf('Milbona'), ['Milbona']), '100 g');
    expect(text, isNot(contains('je 100 ml')));
    expect(text, isNot(contains('je 100 g')));
  });

  searchTest('S66 (K23): in Essen the plus on "Milch" without size, values '
      'per 100 ml, takes 100 ml and the diary entry is in ml', (tester) async {
    final app = await openCollecting(
      tester,
      essen,
      hits: [
        _hit(
          'Milch',
          brand: 'Weihenstephan',
          nutrition: label(kcal: 64, fat: 3.5, carbs: 4.8, protein: 3.4),
          per100Ml: true,
        ),
      ],
    );
    await typeSearch(tester, 'Milch');
    expect(
      endOf(tester, rowOf('Weihenstephan'), ['Weihenstephan']),
      '100 ml',
      reason: 'the right end of line 2 is what the plus takes (K50, K23)',
    );
    await collect(tester, 'Weihenstephan');
    expect(
      find.text(barText('Weihenstephan', '100 ml')),
      findsOneWidget,
      reason: 'the bar names the row (S89)',
    );

    await tester.tap(find.text('Ins Tagebuch'));
    await settle(tester);

    expect(
      app.diary.entries.map((e) => (e.name, e.consumedAmount, e.consumedUnit)),
      [('Milch', 100, ConsumedUnit.milliliters)],
    );
  });

  searchTest('S66 (K36): in Vorrat the plus on "Milch" without size, values '
      'per 100 ml, asks "Wie viel Milch?" in ml and saves the item in ml', (
    tester,
  ) async {
    final app = await openCollecting(
      tester,
      ways['Vorrat']!,
      hits: [
        _hit(
          'Milch',
          brand: 'Weihenstephan',
          nutrition: label(kcal: 64, fat: 3.5, carbs: 4.8, protein: 3.4),
          per100Ml: true,
        ),
      ],
    );
    await typeSearch(tester, 'Milch');
    await tester.tap(plusOf('Weihenstephan'));
    await settle(tester);

    expect(find.text('Wie viel Milch?'), findsOneWidget);
    expect(find.text('500 ml'), findsOneWidget);
    expect(find.text('1 l'), findsOneWidget);
    expect(find.text('500 g'), findsNothing);

    // S84: a tap on a choice collects at once.
    await tester.tap(find.text('500 ml'));
    await settle(tester);
    await tester.tap(find.text('In den Vorrat'));
    await settle(tester);

    final saved = app.vorrat.items.where((item) => item.name == 'Milch');
    expect(saved, hasLength(1));
    expect(saved.single.amountUnit, InventoryAmountUnit.milliliter);
    expect(saved.single.currentAmount, 500);
  });
}
