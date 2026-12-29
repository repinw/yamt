// ZS1: every new estimate has the values of each ingredient line, and one
// portion is their sum divided by the portions. ZS5: an answer that is cut,
// has another number of lines, or lacks a value is not used at all.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/data/recipe_estimate_repository.dart';

import 'zs_fixtures.dart';

Map<String, Object?> _line(List<num> values) => {
  'amount': 100,
  'unit': 'g',
  'kcal': values[0],
  'fat': values[1],
  'carbs': values[2],
  'protein': values[3],
};

List<Map<String, Object?>> _example() => [
  for (final values in panLineValues) _line(values),
];

Future<RecipeEstimateAnswer> _load(
  String? answer, {
  List<String> lines = panLines,
  int portions = 4,
}) => RecipeEstimateRepository(templateClient: (_) async => answer)
    .loadEstimate(
      name: 'Hack-Spitzkohl-Pfanne mit Reis',
      portions: portions,
      lines: lines,
      now: DateTime.utc(2026, 12, 28),
    );

String _ok(List<Object?> lines) => jsonEncode({'status': 'ok', 'lines': lines});

void main() {
  test('ZS1: the template of the values per line is asked', () {
    expect(recipeEstimateTemplateId, 'recipe-estimate-lines-template');
  });

  for (final (portions, kcal, fat, carbs, protein) in [
    (4, 631, 29, 61, 30),
    (1, 2524, 116, 244, 120),
  ]) {
    test('ZS1: the example for $portions portions: $kcal kcal, the sum of its '
        'lines divided by the portions', () async {
      final estimate = (await _load(
        _ok(_example()),
        portions: portions,
      )).estimate;
      expect(estimate.kcal.round(), kcal);
      expect(estimate.fat.round(), fat);
      expect(estimate.carbs.round(), carbs);
      expect(estimate.protein.round(), protein);
      expect(estimate.lines, hasLength(9));
      expect(estimate.lines!.first.kcal, 1250);
      expect(estimate.lines!.first.fat, 100);
      expect(estimate.lines!.first.carbs, 0);
      expect(estimate.lines!.first.protein, 86);
    });
  }

  test('ZS1: 333, 333 and 334 kcal for 3 portions: 333 kcal', () async {
    final answer = await _load(
      _ok([
        _line([333, 0, 0, 0]),
        _line([333, 0, 0, 0]),
        _line([334, 0, 0, 0]),
      ]),
      lines: ['1 Apfel', '1 Birne', '1 Kiwi'],
      portions: 3,
    );
    expect(answer.estimate.kcal.round(), 333);
  });

  test('ZS1, ZS5: a line of 0 in every value counts as a value', () async {
    final answer = await _load(
      _ok([
        {
          ..._line([0, 0, 0, 0]),
          'amount': 0,
        },
        ..._example(),
      ]),
      lines: ['Für die Soße:', ...panLines],
    );
    expect(answer.estimate.kcal.round(), 631);
    expect(answer.estimate.lines!.first.kcal, 0);
    expect(answer.weights.first, isNull);
  });

  test('ZS1: only water and salt: a known 0', () async {
    final answer = await _load(
      _ok([
        _line([0, 0, 0, 0]),
        _line([0, 0, 0, 0]),
      ]),
      lines: ['500 ml Wasser', '1 TL Salz'],
      portions: 2,
    );
    expect(answer.estimate.kcal, 0);
  });

  final unusable = <String, String>{
    '8 lines': _ok(_example().take(8).toList()),
    '10 lines': _ok([
      ..._example(),
      _line([1, 0, 0, 0]),
    ]),
    'a line without fat': _ok(_example()..[3].remove('fat')),
    'a line with fat null': _ok(_example()..[3]['fat'] = null),
    'a line with a negative value': _ok(_example()..[3]['kcal'] = -1),
    'an answer cut off before its end': _ok(_example()).substring(0, 300),
    '"unclear"': jsonEncode({'status': 'unclear'}),
  };
  for (final MapEntry(key: name, value: answer) in unusable.entries) {
    test('ZS5: $name is not used', () {
      expect(_load(answer), throwsFormatException);
    });
  }
}
