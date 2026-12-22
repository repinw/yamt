import 'package:flutter_test/flutter_test.dart';

import '../support/fake_search_vorrat.dart';
import 'search_hub_scenario.dart';

const _code = '4056489123456';

Future<void> _search(
  WidgetTester tester, {
  required String? ownBarcode,
  required String hitBrand,
  required String hitCode,
}) async {
  await openSearch(
    tester,
    ways['Essen']!,
    vorrat: [
      vorratFood(
        'Haferflocken',
        brand: 'Crownfield',
        left: 450,
        barcode: ownBarcode,
      ),
    ],
    hits: [
      hit(
        'Haferflocken',
        brand: hitBrand,
        code: hitCode,
        nutrition: label(kcal: 372, fat: 7, carbs: 59, protein: 13.5),
      ),
    ],
  );
  await typeSearch(tester, 'Haferflocken');
}

void main() {
  searchTest('K17: a brand hit with the barcode of the own pack on top is not '
      'shown again', (tester) async {
    await _search(
      tester,
      ownBarcode: _code,
      hitBrand: 'Crownfield',
      hitCode: _code,
    );
    expect(rowOf('Crownfield'), findsOneWidget, reason: 'the own pack only');
    expect(rowText(tester, rowOf('Crownfield')), contains('450 g da'));
    expect(
      find.text('Bestimmte Marke'),
      findsNothing,
      reason: 'no brand hit is left under the heading',
    );
  });

  searchTest('K17: a brand hit with another barcode is shown', (tester) async {
    await _search(
      tester,
      ownBarcode: _code,
      hitBrand: 'Kölln',
      hitCode: '4000540000108',
    );
    expect(rowOf('Crownfield'), findsOneWidget);
    expect(rowOf('Kölln'), findsOneWidget);
  });

  searchTest('K17: an own pack without a barcode hides no brand hit', (
    tester,
  ) async {
    await _search(
      tester,
      ownBarcode: null,
      hitBrand: 'Crownfield',
      hitCode: _code,
    );
    expect(rowOf('Crownfield'), findsNWidgets(2));
  });
}
