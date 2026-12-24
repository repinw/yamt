// K12, S28 (review 2026-12-25, bug): a food counts per 100 ml when the Vorrat
// holds it in ml. When the Vorrat answers after the hits, the rows must count
// by it as soon as it arrives, without typing again; the plus then takes
// "100 ml". An answer for an old query must not bring old hits back.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../support/fake_product_search_sources.dart';
import '../support/fake_search_vorrat.dart';
import 'a2_support.dart';
import 'collect_scenario.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

/// A Vorrat whose stream delivers its first list only when [deliver] is
/// called, like a Vorrat that is read after the hits came.
class _LateVorrat extends FlakyVorrat {
  new(super.items);

  final _gate = Completer<void>();

  /// Lets the stream deliver the Vorrat.
  void deliver() => _gate.complete();

  @override
  Stream<List<InventoryItem>> watchAll() async* {
    await _gate.future;
    yield List.of(items);
  }
}

/// Answers each search with the hits whose name holds the query.
class _PerQueryOff extends FakeOffProductSearchRepository {
  new({required super.results});

  @override
  Future<List<OffProductSearchResult>> search({
    required String query,
    String? store,
    String? brand,
    String? weight,
    int limit = 15,
    bool isReceiptLine = false,
    String? readableName,
  }) async {
    searchedQueries.add(query);
    await Future<void>.delayed(Duration.zero);
    final word = query.toLowerCase().trim();
    return [
      for (final result in results)
        if (result.name.toLowerCase().contains(word)) result,
    ];
  }
}

final GlobalFoodNutrition _oilLabel = label(
  kcal: 828,
  fat: 92,
  carbs: 0,
  protein: 0,
);

InventoryItem _oilInMl() => vorratFood(
  'Olivenöl',
  brand: 'Bertolli',
  left: 600,
  initial: 750,
  unit: InventoryAmountUnit.milliliter,
  nutrition: _oilLabel,
);

OffProductSearchResult _oilHit() =>
    foodHit('Olivenöl', brand: 'Bertolli', nutrition: _oilLabel);

/// The row of the hit whose plus is labelled [name] (the nearest row widget).
Finder _rowOfPlus(String name) {
  final rows = find.ancestor(of: plusOf(name), matching: searchRows);
  return rows.evaluate().isEmpty
      ? rows
      : find.byWidget(rows.evaluate().first.widget);
}

void main() {
  searchTest('S28 (K12): the Vorrat comes after the hit: the hit "Olivenöl" '
      'counts per 100 ml without typing again, and its plus takes 100 ml', (
    tester,
  ) async {
    final vorrat = _LateVorrat([_oilInMl()]);
    await openCollecting(
      tester,
      essen,
      vorratOverride: vorrat,
      off: _PerQueryOff(results: [_oilHit()]),
    );
    await typeSearch(tester, 'Olivenöl');

    expect(plusOf('Bertolli'), findsOneWidget, reason: 'the hit shows');
    expect(
      endOf(tester, _rowOfPlus('Bertolli'), ['Olivenöl', 'Bertolli']),
      '100 g',
      reason: 'before the Vorrat comes it counts per 100 g (nothing is known)',
    );

    vorrat.deliver();
    await settle(tester);

    // The own pack of the Vorrat may now stand beside the hit, so every row
    // of "Bertolli" is read; none may keep counting per 100 g.
    final plus = plusOf('Bertolli');
    final ends = <String>[];
    for (var i = 0; i < plus.evaluate().length; i++) {
      final row = find.ancestor(of: plus.at(i), matching: searchRows);
      ends.add(
        endOf(tester, find.byWidget(row.evaluate().first.widget), [
          'Olivenöl',
          'Bertolli',
        ]),
      );
    }
    expect(ends, isNot(contains('100 g')), reason: 'no row counts per 100 g');
    final hitIndex = ends.indexOf('100 ml');
    expect(
      hitIndex,
      isNot(-1),
      reason: 'the hit counts per 100 ml now (S28), the ends are $ends',
    );
    await tester.tap(plus.at(hitIndex));
    await settle(tester);
    expect(
      find.text(barText('Bertolli', '100 ml')),
      findsOneWidget,
      reason: 'the plus takes 100 ml',
    );
  });

  searchTest('S28: the Vorrat comes after a second query: old hits do not '
      'come back, the hits of the new query count by the Vorrat', (
    tester,
  ) async {
    final vorrat = _LateVorrat([_oilInMl()]);
    await openCollecting(
      tester,
      essen,
      vorratOverride: vorrat,
      off: _PerQueryOff(
        results: [
          _oilHit(),
          foodHit(
            'Milch',
            brand: 'Weihenstephan',
            per100Ml: true,
            nutrition: label(kcal: 64, fat: 3.5, carbs: 4.8, protein: 3.4),
          ),
        ],
      ),
    );
    await typeSearch(tester, 'Olivenöl');
    expect(plusOf('Bertolli'), findsOneWidget);
    await typeSearch(tester, 'Milch');
    expect(plusOf('Weihenstephan'), findsOneWidget);

    vorrat.deliver();
    await settle(tester);

    expect(plusOf('Bertolli'), findsNothing, reason: 'the old hit stays gone');
    expect(plusOf('Weihenstephan'), findsOneWidget);
    expect(
      endOf(tester, _rowOfPlus('Weihenstephan'), ['Milch', 'Weihenstephan']),
      '100 ml',
    );
  });
}
