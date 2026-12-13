import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_item_eat_request.dart';

InventoryItemEatRequest _eatRequest({
  double? calorieAmount,
  ConsumedUnit? calorieUnit,
  double? portionBaseAmount,
  ConsumedUnit? portionBaseUnit,
  double? portionCount,
  String? portionLabel,
  DateTime? loggedAt,
  List<DateTime> planDays = const [],
}) {
  return InventoryItemEatRequest(
    inventoryAmount: 1,
    loggedAt: loggedAt ?? DateTime.parse('2026-04-06T12:30:00Z'),
    planDays: planDays,
    mealType: MealType.lunch,
    calorieAmount: calorieAmount,
    calorieUnit: calorieUnit,
    portionBaseAmount: portionBaseAmount,
    portionBaseUnit: portionBaseUnit,
    portionCount: portionCount,
    portionLabel: portionLabel,
  );
}

void main() {
  group('InventoryItemEatRequest', () {
    test('tracks manual calorie portions and portion learning metadata', () {
      final plainRequest = _eatRequest();
      final portionRequest = _eatRequest(
        calorieAmount: 250,
        calorieUnit: ConsumedUnit.grams,
        portionBaseAmount: 125,
        portionBaseUnit: ConsumedUnit.grams,
        portionCount: 2,
        portionLabel: '2 servings',
      );

      expect(plainRequest.hasManualCaloriePortion, isFalse);
      expect(plainRequest.hasPortionLearning, isFalse);
      expect(portionRequest.hasManualCaloriePortion, isTrue);
      expect(portionRequest.hasPortionLearning, isTrue);
      expect(portionRequest.portionLabel, '2 servings');
    });

    test('requires calorie amount and unit to be provided together', () {
      expect(
        () => _eatRequest(calorieAmount: 250),
        throwsA(isA<AssertionError>()),
      );
    });

    test('requires complete portion learning metadata', () {
      expect(
        () => _eatRequest(
          portionBaseAmount: 125,
          portionBaseUnit: ConsumedUnit.grams,
        ),
        throwsA(isA<AssertionError>()),
      );
    });
  });

  group('InventoryItemEatRequest.withCarriedDays', () {
    final first = DateTime(2026, 4, 13, 12);
    final carried = [
      first,
      DateTime(2026, 4, 14, 12),
      DateTime(2026, 4, 16, 12),
    ];

    test('plans the carried days while loggedAt is on the first of them', () {
      final request = _eatRequest(loggedAt: DateTime(2026, 4, 13, 18));

      expect(request.withCarriedDays(carried).planDays, carried);
    });

    test('the days the page picked itself win over the carried days', () {
      final own = [DateTime(2026, 4, 20, 12)];
      final request = _eatRequest(
        loggedAt: DateTime(2026, 4, 20, 12),
        planDays: own,
      );

      expect(request.withCarriedDays(carried).planDays, own);
    });

    test('a day changed on the page plans that day, not the carried ones', () {
      final request = _eatRequest(loggedAt: DateTime(2026, 4, 15, 12));

      final result = request.withCarriedDays(carried);

      expect(result.planDays, isEmpty);
      expect(result.loggedAt, DateTime(2026, 4, 15, 12));
    });

    test('empty carried days change nothing', () {
      final request = _eatRequest(loggedAt: first);

      final result = request.withCarriedDays(const []);

      expect(result.planDays, isEmpty);
      expect(result.loggedAt, first);
    });
  });
}
