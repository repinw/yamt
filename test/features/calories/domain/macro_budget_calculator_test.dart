import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/domain/macro_budget_calculator.dart';

void main() {
  group('MacroBudgetCalculator.calculate', () {
    test('moves the excess above the cap to fat', () {
      final result = MacroBudgetCalculator.calculate(
        goalKcal: 2000,
        weightKg: 80,
        proteinGramsPerKg: 1.6,
        fatGramsPerKg: 0.8,
      );

      // 2000 - 512 - 576 = 912 kcal of carbs, 112 kcal above the cap.
      expect(result.carbs, closeTo(200, 0.001));
      expect(result.protein, closeTo(128, 0.001));
      expect(result.fat, closeTo(64 + 112 / 9, 0.001));
    });

    test('caps carbs at 40 % of the kcal', () {
      final result = MacroBudgetCalculator.calculate(
        goalKcal: 2500,
        weightKg: 80,
        proteinGramsPerKg: 1.6,
        fatGramsPerKg: 0.8,
      );

      expect(result.carbs, closeTo(250, 0.001));
      expect(result.protein, closeTo(128, 0.001));
      expect(result.fat, closeTo(64 + 412 / 9, 0.001));
    });

    test('gives carbs the rest when they stay below the cap', () {
      final result = MacroBudgetCalculator.calculate(
        goalKcal: 1800,
        weightKg: 80,
        proteinGramsPerKg: 1.6,
        fatGramsPerKg: 0.8,
      );

      expect(result.protein, closeTo(128, 0.001));
      expect(result.fat, closeTo(64, 0.001));
      expect(result.carbs, closeTo(178, 0.001));
    });

    test('keeps a high protein target as it is', () {
      final result = MacroBudgetCalculator.calculate(
        goalKcal: 3000,
        weightKg: 80,
        proteinGramsPerKg: 2.3,
        fatGramsPerKg: 0.8,
      );

      expect(result.carbs, closeTo(300, 0.001));
      expect(result.protein, closeTo(184, 0.001));
      // 3000 - 736 - 576 - 1200 = 488 kcal extra fat.
      expect(result.fat, closeTo(64 + 488 / 9, 0.001));
    });

    test('keeps the 100 g carb floor above the cap on tiny budgets', () {
      final result = MacroBudgetCalculator.calculate(
        goalKcal: 900,
        weightKg: 50,
        proteinGramsPerKg: 2,
        fatGramsPerKg: 0.2,
      );

      // The cap would be 90 g; the 100 g floor wins.
      expect(result.carbs, closeTo(100, 0.001));
      expect(result.protein, closeTo(100, 0.001));
      expect(result.fat, closeTo(10 + 10 / 9, 0.001));
    });
  });

  group('macroKcalPercents', () {
    // Grams (fat, carbs, protein) and the whole percents of the kcal.
    const rows = <(int, int, int, (int, int, int))>[
      (70, 209, 157, (30, 40, 30)),
      (63, 214, 160, (27, 42, 31)),
      (55, 180, 140, (28, 41, 31)),
      (40, 90, 90, (34, 33, 33)),
      (80, 0, 150, (55, 0, 45)),
      // 504 / 476 / 320 kcal: fat has the largest remainder, then carbs and
      // protein tie exactly at 800 and
      // the point goes to carbs.
      (56, 119, 80, (39, 37, 24)),
    ];

    for (final (fat, carbs, protein, expected) in rows) {
      test('$fat g fat, $carbs g carbs, $protein g protein', () {
        final result = macroKcalPercents(
          fatGrams: fat,
          carbsGrams: carbs,
          proteinGrams: protein,
        );

        expect((result.fat, result.carbs, result.protein), expected);
        expect(result.fat + result.carbs + result.protein, 100);
      });
    }

    test('no grams at all give zeros', () {
      final result = macroKcalPercents(
        fatGrams: 0,
        carbsGrams: 0,
        proteinGrams: 0,
      );

      expect((result.fat, result.carbs, result.protein), (0, 0, 0));
    });
  });
}
