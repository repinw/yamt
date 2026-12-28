// N11 of lib/features/settings/CRITERIA.md (#1064): the three percents of the
// preview add up to exactly 100. The sheet is swept over goals, weights and
// slider values; the expected percents come from the grams that the preview
// shows, by the rule of the criterion (share of the kcal of the three gram
// values, fat 9 kcal per gram, carbs and protein 4, a leftover point to the
// largest remainder, a tie in the order fat, carbs, protein).
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/domain/calorie_calculator_profile.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';

import 'macro_goals_harness.dart';

/// Percents of [grams] (fat, carbs, protein) by the largest remainder rule,
/// with whole numbers only: the remainders of two shares can tie exactly.
List<int> _largestRemainder(List<int> grams) {
  final kcal = [grams[0] * 9, grams[1] * 4, grams[2] * 4];
  final total = kcal.reduce((a, b) => a + b);
  final result = [for (final k in kcal) k * 100 ~/ total];
  final remainder = [for (final k in kcal) k * 100 % total];
  var left = 100 - result.reduce((a, b) => a + b);
  final order = [0, 1, 2]
    ..sort((a, b) {
      final byRemainder = remainder[b].compareTo(remainder[a]);
      return byRemainder != 0 ? byRemainder : a.compareTo(b);
    });
  for (final index in order) {
    if (left == 0) break;
    result[index] += 1;
    left -= 1;
  }
  return result;
}

/// The account of the sweep: a profile of [weightKg] at 180 cm, the goal.
DiaryAcceptanceHarness _account(double goalKcal, double weightKg) {
  final account = DiaryAcceptanceHarness(
    now: morningOf(runDay(0)),
    goalKcal: goalKcal,
  );
  unawaited(
    account.settings.saveSettings(
      CalorieGoalSettings.single(
        dailyKcalGoal: goalKcal,
        calculatorProfile: CalorieCalculatorProfile(
          sex: CalorieCalculatorSex.male,
          weightKg: weightKg,
          heightCm: 180,
          ageYears: 30,
          activityLevel: 1.2,
          goalMode: CalorieGoalMode.lose,
          goalSpeedKgPerWeek: 0.5,
          trainingDayKcalOffset: 250,
        ),
        effectiveDate: runMonday,
        countingStartDate: runMonday,
        trainingWeekdays: const [],
        trainingDayKcalOffset: 250,
        pauseDayKeys: const [],
      ),
    ),
  );
  return account;
}

const _proteins = [0.8, 1.0, 1.3, 1.6, 2.0, 2.3, 2.7, 3.0];
const _fats = [0.5, 0.7, 0.8, 1.0, 1.2, 1.5, 1.8, 2.0];

void main() {
  for (final goal in [1300.0, 1800.0, 2480.0, 3200.0]) {
    testWidgets('N11: base goal ${goal.round()}: fat, carbs and protein '
        'percent add up to 100 for every weight and slider value', (
      tester,
    ) async {
      var states = 0;
      var naiveWrong = 0;
      for (final weight in [55.0, 80.0, 105.0]) {
        final account = _account(goal, weight);
        await openSettings(tester, account);
        await openSheet(tester);
        if (weight < 100) {
          expect(
            previewTexts(tester).join(' '),
            contains('${weight.round()} kg'),
            reason: 'fixture: the sheet counts with ${weight.round()} kg',
          );
        }
        for (final protein in _proteins) {
          await setProtein(tester, protein);
          for (final fat in _fats) {
            await setFat(tester, fat);
            final preview = readPreview(tester);
            final grams = preview.grams;
            final at =
                'goal ${goal.round()}, ${weight.round()} kg, protein '
                '$protein, fat $fat: grams $grams, percents '
                '${preview.percents}';
            states += 1;

            expect(
              preview.percents.reduce((a, b) => a + b),
              100,
              reason: 'the percents add up to 100: $at',
            );
            final kcal = [grams[0] * 9, grams[1] * 4, grams[2] * 4];
            final total = kcal.reduce((a, b) => a + b);
            for (var i = 0; i < 3; i += 1) {
              expect(
                (preview.percents[i] - kcal[i] * 100 / total).abs(),
                lessThan(1),
                reason: 'each percent is within 1 point of its share: $at',
              );
            }
            expect(
              preview.percents,
              _largestRemainder(grams),
              reason: 'a leftover point goes to the largest remainder: $at',
            );
            final naive = [for (final k in kcal) (k * 100 / total).round()]
                .reduce((a, b) => a + b);
            if (naive != 100) naiveWrong += 1;
          }
        }
        await tester.pumpWidget(const SizedBox.shrink());
      }
      expect(states, 3 * _proteins.length * _fats.length);
      expect(
        naiveWrong,
        greaterThan(0),
        reason:
            'fixture: some states give 99 or 101 when each share is rounded '
            'alone, else the sweep proves nothing',
      );
    });
  }
}
