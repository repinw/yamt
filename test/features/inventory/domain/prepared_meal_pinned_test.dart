import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

import '../../../support/prepared_meal_test_data.dart';

void main() {
  PreparedMeal readBack(PreparedMeal meal) => PreparedMeal.fromJson(
    jsonDecode(jsonEncode(meal.toJson())) as Map<String, dynamic>,
  );

  test('a pinned recipe keeps its pin through the stored form', () {
    final pinned = preparedMealTestData().copyWith(pinned: true);

    expect(pinned.toJson()['pinned'], isTrue);
    final read = readBack(pinned);
    expect(read.pinned, isTrue);
    expect(read.isPinned, isTrue);
  });

  test('a recipe that is not pinned stores no field', () {
    final meal = preparedMealTestData();

    expect(meal.toJson().containsKey('pinned'), isFalse);
    expect(meal.isPinned, isFalse);
  });

  test('an old document without the field reads as not pinned', () {
    final json = jsonDecode(
      jsonEncode(preparedMealTestData().toJson()),
    ) as Map<String, dynamic>..remove('pinned');

    final read = PreparedMeal.fromJson(json);

    expect(read.pinned, isNull);
    expect(read.isPinned, isFalse);
  });

  test('copyWith sets the pin, keeps it, and takes it off with null', () {
    final meal = preparedMealTestData();

    final pinned = meal.copyWith(pinned: true);
    expect(pinned.isPinned, isTrue);
    expect(pinned.copyWith(name: 'Other').isPinned, isTrue);
    expect(pinned.copyWith(pinned: null).pinned, isNull);
    expect(pinned.copyWith(pinned: null).isPinned, isFalse);
  });

  test('the pin is part of equality', () {
    final meal = preparedMealTestData();

    expect(meal.copyWith(pinned: true), isNot(meal));
    expect(meal.copyWith(pinned: true), meal.copyWith(pinned: true));
  });
}
