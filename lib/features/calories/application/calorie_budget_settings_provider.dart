import 'package:flutter/foundation.dart';
import 'package:riverpod/riverpod.dart' show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/calories/application/calorie_goal_controller.dart';
import 'package:yamt/features/calories/application/daily_tdee_provider.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/calories/domain/calorie_goal_tdee_offsets.dart';

part 'calorie_budget_settings_provider.g.dart';

/// The goal settings that budgets read.
///
/// The stored settings, whose goals follow the daily TDEE once it is
/// computed; until then the stored goals stand, so a budget never waits.
@riverpod
Future<CalorieGoalSettings> calorieBudgetSettings(Ref ref) async {
  // Only a changed offset rebuilds the budget, and offsets of older settings
  // never reach newer ones.
  final offsets = ref.watch(
    goalTdeeOffsetsByDayProvider.select((state) => state.value),
  );
  final settings = await ref.watch(calorieGoalControllerProvider.future);
  return offsets == null ||
          offsets.byDay.isEmpty ||
          !identical(offsets.settings, settings)
      ? settings
      : settings.withGoalOffsets(offsets.byDay);
}

/// The daily TDEE goal offsets and the settings they belong to.
@immutable
class GoalTdeeOffsets {
  /// Creates the offsets [byDay] computed for [settings].
  const new({required this.settings, required this.byDay});

  /// The stored settings the offsets were computed for.
  final CalorieGoalSettings settings;

  /// Offset in kcal by diary day key.
  final Map<String, double> byDay;

  @override
  bool operator ==(Object other) =>
      other is GoalTdeeOffsets &&
      identical(other.settings, settings) &&
      mapEquals(other.byDay, byDay);

  @override
  int get hashCode => Object.hash(
    identityHashCode(settings),
    Object.hashAllUnordered(
      byDay.entries.map((e) => Object.hash(e.key, e.value)),
    ),
  );
}

/// How far each goal moves with the daily TDEE, through the running week.
@riverpod
Future<GoalTdeeOffsets> goalTdeeOffsetsByDay(Ref ref) async {
  final tdee = await ref.watch(dailyTdeeProvider.future);
  final startDay = tdee.startDay;
  return GoalTdeeOffsets(
    settings: tdee.settings,
    byDay: startDay == null
        ? const {}
        : goalTdeeOffsets(
            settings: tdee.settings,
            startDate: startDay,
            today: tdee.today,
            tdeeByDay: tdee.byDay,
          ),
  );
}
