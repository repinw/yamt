// The start of the diary when the daily TDEE cannot load, through the real
// chain (the harness' fixed TDEE is dropped; its inputs come from the fake
// repositories): the card leaves the phone's saved numbers soon after the
// first failure, a food logged during the retries shows, the error comes at
// the end, and nothing interim is saved over the copy (K151, E2, E3).
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/data/diary_day_dashboard_cache_repository.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_burn_week_card/diary_balance_card_keys.dart';
import 'package:yamt/features/health/application/weight_series_provider.dart';
import 'package:yamt/features/health/domain/health_weight_sample.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../acceptance/acceptance_harness.dart';
import '../acceptance/tdee_load_error_harness.dart';

/// The real chain; once [weightsFail] is set, the weights read fails (an
/// account without weights otherwise).
class _Harness extends TdeeLoadHarness {
  new();

  bool weightsFail = false;

  @override
  List<Override> overrides() => [
    ...super.overrides(),
    healthWeightSamplesProvider.overrideWith(
      (ref) => weightsFail
          ? Stream.error(Exception('weights failed'))
          : Stream.value(const <HealthWeightSample>[]),
    ),
  ];
}

CalorieEntry _entry(String id, double kcal) {
  final day = runDay(3);
  final at = DateTime(day.year, day.month, day.day, 13);
  return CalorieEntry.create(
    id: id,
    userId: 'user-1',
    name: 'Essen $id',
    mealType: MealType.dinner,
    consumedAmount: 100,
    consumedUnit: ConsumedUnit.grams,
    per100Kcal: kcal,
    per100Protein: kcal * 0.25 / 4,
    per100Carbs: kcal * 0.5 / 4,
    per100Fat: kcal * 0.25 / 9,
    loggedAt: at,
    createdAt: at,
    updatedAt: at,
  );
}

Map<String, dynamic>? _savedCopy(_Harness harness) =>
    const DiaryDayDashboardCacheRepository()
        .readSync(
          preferences: harness.preferences,
          userId: 'user-1',
          day: runDay(3),
        )
        ?.toJson();

Future<void> _pumpFor(WidgetTester tester, Duration total) async {
  const step = Duration(milliseconds: 500);
  for (var spent = Duration.zero; spent < total; spent += step) {
    await tester.pump(step);
  }
}

Future<void> _failsAfterTheCopy(
  WidgetTester tester, {
  required bool weightsFail,
}) async {
  final harness = _Harness();
  // The earlier run: everything loads, the phone saves its copy.
  await harness.pumpDiary(tester);
  expect(budgetKcalText(tester), de(2200), reason: 'setup: the saved day');
  final copy = _savedCopy(harness);
  expect(copy, isNotNull, reason: 'setup: the earlier run saved its copy');

  // Closed. Another phone logs 200 kcal; from now the read fails.
  await tester.pumpWidget(const SizedBox.shrink());
  await settle(tester);
  await tester.runAsync(() => harness.log.saveEntry(_entry('other', 200)));
  if (weightsFail) {
    harness.weightsFail = true;
  } else {
    harness.log.onWatchEntriesFrom = (_) =>
        Stream<List<CalorieEntry>>.error(Exception('entries failed'));
  }
  await harness.pumpDiary(tester);
  final l10n = await AppLocalizations.delegate.load(const Locale('de'));

  // Soon after the first failure the card has left the saved 2.200: the live
  // day with the budget from the stored goals, 200 kcal more eaten.
  await _pumpFor(tester, const Duration(seconds: 10));
  expect(budgetKcalText(tester), de(2000), reason: 'live day, stored goals');
  expect(find.text(l10n.diaryBalanceLoadFailed), findsNothing);

  // A food logged during the retries shows at once.
  await harness.eat(tester, runDay(3), 150);
  expect(budgetKcalText(tester), de(1850), reason: 'the logged food');

  // After the last attempt: the error, no budget.
  await _pumpFor(tester, const Duration(seconds: 130));
  expect(find.text(l10n.diaryBalanceLoadFailed), findsOneWidget);
  expect(find.byKey(DiaryBalanceCardKeys.retryButton), findsOneWidget);
  expect(find.byKey(DiaryBudgetCardKeys.kcalValue), findsNothing);

  // Nothing interim was saved over the copy of the earlier run.
  expect(_savedCopy(harness), copy);
}

void main() {
  testWidgets('the entries read fails after a saved copy: the card leaves '
      'the saved numbers, shows a logged food, ends in the error, saves '
      'nothing interim', (tester) async {
    await _failsAfterTheCopy(tester, weightsFail: false);
  });

  testWidgets('the weights read fails after a saved copy: the same', (
    tester,
  ) async {
    await _failsAfterTheCopy(tester, weightsFail: true);
  });
}
