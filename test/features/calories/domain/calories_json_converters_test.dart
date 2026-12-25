import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/calories/domain/calorie_nutrient_details.dart';
import 'package:yamt/features/calories/domain/calories_json_converters.dart';

void main() {
  group('NullableCalorieNutrientDetailsConverter', () {
    const converter = NullableCalorieNutrientDetailsConverter();

    test('keeps the values that are only a minimum through a round trip', () {
      const details = CalorieNutrientDetails(
        per100SaturatedFat: 0.7,
        per100Sugar: 4.5,
        per100Fiber: 5,
        per100Salt: 0.1,
        atLeast: {Nutrient.fiber, Nutrient.salt},
      );

      final loaded = converter.fromJson(converter.toJson(details))!;

      expect(loaded.atLeast, {Nutrient.fiber, Nutrient.salt});
      expect(loaded.per100Fiber, 5);
      expect(loaded.per100SaturatedFat, 0.7);
      expect(loaded.per100Sugar, 4.5);
    });

    test('throws on an unknown key in at_least (strict parsing)', () {
      expect(
        () => converter.fromJson(<String, dynamic>{
          'per_100_sugar': 4.0,
          'at_least': ['per_100_sugar', 'per_100_unknown'],
        }),
        throwsA(isA<Object>()),
      );
    });

    test('writes no at_least key when no value is a minimum', () {
      const details = CalorieNutrientDetails(per100Sugar: 4.5);

      final json = converter.toJson(details)! as Map<String, Object?>;

      expect(json.containsKey('at_least'), isFalse);
      expect(converter.fromJson(json)!.atLeast, isEmpty);
    });
  });

  group('FlexibleDoubleConverter', () {
    const converter = FlexibleDoubleConverter();

    test('parses decimal strings with comma and dot', () {
      expect(converter.fromJson('1,5'), 1.5);
      expect(converter.fromJson('1.5'), 1.5);
    });

    test('parses numeric values', () {
      expect(converter.fromJson(1.5), 1.5);
      expect(converter.fromJson(1), 1.0);
    });

    test('throws FormatException for invalid values', () {
      expect(() => converter.fromJson('abc'), throwsA(isA<FormatException>()));
    });
  });

  group('FlexibleDateTimeConverter', () {
    const converter = FlexibleDateTimeConverter();

    test('parses unix timestamp in milliseconds', () {
      const milliseconds = 1_771_980_800_000;
      final expected = DateTime.fromMillisecondsSinceEpoch(milliseconds);
      expect(converter.fromJson(milliseconds), expected);
    });

    test('parses ISO date strings', () {
      final parsed = converter.fromJson('2026-02-25T12:00:00.000');
      expect(parsed, DateTime(2026, 2, 25, 12));
    });

    test('returns native DateTime values', () {
      final value = DateTime(2026, 2, 25, 12, 30);
      expect(converter.fromJson(value), value);
    });
  });
}
