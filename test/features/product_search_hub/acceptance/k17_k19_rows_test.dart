import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';

import '../support/fake_search_vorrat.dart';
import 'search_hub_scenario.dart';

void _expectInOrder(String text, List<String> parts) {
  var from = 0;
  for (final part in parts) {
    final at = text.indexOf(part, from);
    expect(at, greaterThanOrEqualTo(0), reason: '"$part" in order in: $text');
    from = at + part.length;
  }
}

Future<void> _search(
  WidgetTester tester,
  String typed,
  List<OffProductSearchResult> hits,
) async {
  await openSearch(tester, ways['Essen']!, hits: hits);
  await typeSearch(tester, typed);
}

GlobalFoodNutrition get _apple =>
    label(kcal: 52, fat: 0.2, carbs: 11.4, protein: 0.3);

void main() {
  searchTest('K17: a brand hit shows kcal, F, KH, E in this order and its '
      'size', (tester) async {
    await _search(tester, 'Apfel', [
      hit('Apfel', brand: 'Vergro', size: '1 kg', nutrition: _apple),
    ]);
    final text = rowText(tester, rowOf('Vergro'));
    expect(text, contains('52 kcal'));
    _expectInOrder(text, ['F 0,2', 'KH 11,4', 'E 0,3']);
    expect(text, contains('1 kg'));
    expect(find.text('Nährwerte verifiziert'), findsNothing);
  });

  final names = <String, (String, String?, String, String)>{
    // (typed, name, brand) -> shown
    'name equals the typed word: only the brand': (
      'Apfel',
      'Vergro',
      'Apfel',
      'Vergro',
    ),
    'name equals the typed word, no brand: "Ohne Marke"': (
      'Apfel',
      null,
      'Apfel',
      'Ohne Marke',
    ),
    'other name: name followed by brand': (
      'Brot',
      'Golden Toast',
      'Toastbrot',
      'Toastbrot Golden Toast',
    ),
    'other name, no brand: the name': ('Brot', null, 'Toastbrot', 'Toastbrot'),
  };
  for (final entry in names.entries) {
    searchTest('K17: brand hit, ${entry.key}', (tester) async {
      final (typed, brand, name, shown) = entry.value;
      await _search(tester, typed, [
        hit(name, brand: brand, nutrition: _apple),
      ]);
      expect(rowOf(shown), findsOneWidget);
      expect(searchRows, findsOneWidget);
    });
  }

  searchTest('K17: a drink shows its size and "je 100 ml" at the right', (
    tester,
  ) async {
    await _search(tester, 'Saft', [
      hit('Apfelsaft', brand: 'Rio', size: '0.2 l', nutrition: label(kcal: 46)),
    ]);
    expect(
      rowText(tester, rowOf('Apfelsaft Rio')),
      contains('0,2 l · je 100 ml'),
    );
  });

  final nutrition = label(kcal: 241, fat: 2.7, carbs: 45, protein: 7.5);
  searchTest('K17: identical brand hits show once', (tester) async {
    await _search(tester, 'Haferflocken', [
      hit(
        'Haferflocken',
        brand: 'Gut & Günstig',
        size: '500 g',
        nutrition: nutrition,
      ),
      hit(
        'Haferflocken',
        brand: 'Gut & Günstig',
        size: '500 g',
        nutrition: nutrition,
      ),
    ]);
    expect(rowOf('Gut & Günstig'), findsOneWidget);
  });

  searchTest('K17: the same, but one has 380 g: two rows', (tester) async {
    await _search(tester, 'Haferflocken', [
      hit(
        'Haferflocken',
        brand: 'Gut & Günstig',
        size: '500 g',
        nutrition: nutrition,
      ),
      hit(
        'Haferflocken',
        brand: 'Gut & Günstig',
        size: '380 g',
        nutrition: nutrition,
      ),
    ]);
    expect(rowOf('Gut & Günstig'), findsNWidgets(2));
  });

  searchTest('K17: the same, but one has 229 kcal: two rows', (tester) async {
    await _search(tester, 'Haferflocken', [
      hit(
        'Haferflocken',
        brand: 'Gut & Günstig',
        size: '500 g',
        nutrition: nutrition,
      ),
      hit(
        'Haferflocken',
        brand: 'Gut & Günstig',
        size: '500 g',
        nutrition: label(kcal: 229, fat: 2.7, carbs: 45, protein: 7.5),
      ),
    ]);
    expect(rowOf('Gut & Günstig'), findsNWidgets(2));
  });

  final sizes = <String, String?>{
    '500g': '500 g',
    '500 g': '500 g',
    '0380 g': '380 g',
    '1000 g': '1000 g',
    '1 kg': '1 kg',
    '0.2 l': '0,2 l',
    '1pcs': null,
    '': null,
  };
  for (final entry in sizes.entries) {
    final shown = entry.value;
    searchTest('K18: size "${entry.key}" shows ${shown ?? 'nothing'}', (
      tester,
    ) async {
      await _search(tester, 'Apfel', [
        hit(
          'Apfel',
          brand: 'Vergro',
          size: entry.key.isEmpty ? null : entry.key,
          nutrition: _apple,
        ),
      ]);
      final text = rowText(tester, rowOf('Vergro'));
      expect(text, contains('52 kcal'), reason: 'the new row shows');
      if (shown != null) {
        expect(text, contains(shown));
        expect(text, isNot(contains(entry.key == shown ? '#' : entry.key)));
      } else {
        expect(text, isNot(contains('pcs')));
        expect(text, isNot(contains('Stück')));
        expect(RegExp(r'\d+ ?(g|kg|ml|l)\b').hasMatch(text), isFalse);
      }
    });
  }

  final missing = <String, (GlobalFoodNutrition, List<String>)>{
    'fat 0 g shows "F 0"': (
      label(kcal: 100, fat: 0, carbs: 10, protein: 5),
      ['F 0', 'KH 10', 'E 5'],
    ),
    'no fat value shows "F –"': (
      label(kcal: 100, carbs: 10, protein: 5),
      ['F –', 'KH 10', 'E 5'],
    ),
    'no carbs and no protein show "–"': (
      label(kcal: 100, fat: 3),
      ['F 3', 'KH –', 'E –'],
    ),
    'no kcal value shows "– kcal"': (
      label(fat: 3, carbs: 10, protein: 5),
      ['– kcal', 'F 3', 'KH 10'],
    ),
  };
  for (final entry in missing.entries) {
    searchTest('K19: ${entry.key}', (tester) async {
      await _search(tester, 'Apfel', [
        hit('Apfel', brand: 'Vergro', nutrition: entry.value.$1),
      ]);
      _expectInOrder(rowText(tester, rowOf('Vergro')), entry.value.$2);
    });
  }

  searchTest('K19: a row with "– kcal" has no plus, a row with kcal has', (
    tester,
  ) async {
    await _search(tester, 'Apfel', [
      hit('Apfel', brand: 'Vergro', nutrition: _apple),
      hit('Apfel', brand: 'Edeka', nutrition: label(fat: 1)),
    ]);
    expect(rowText(tester, rowOf('Edeka')), contains('– kcal'));
    expect(plusOf('Vergro'), findsOneWidget);
    expect(plusOf('Edeka'), findsNothing);
  });
}
