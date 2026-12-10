import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/calories/application/daily_tdee_provider.dart';
import 'package:yamt/features/calories/application/tdee_analytics_service.dart';
import 'package:yamt/features/calories/domain/tdee_analytics_goal_cycle.dart';
import 'package:yamt/features/calories/domain/tdee_analytics_models.dart';
import 'package:yamt/features/calories/domain/tdee_cycle_resolver.dart';

part 'tdee_analytics_provider.g.dart';

/// Immutable query parameter for TDEE analytics.
@immutable
class TdeeAnalyticsQuery {
  /// Creates an analytics query.
  const new({required this.cycleIds, this.confirmed = false});

  /// Selected cycle IDs. `all` expands to every individual cycle.
  final Set<String> cycleIds;

  /// Whether the diary entries come from the server
  /// ([confirmedDailyTdeeProvider]) instead of the live cache.
  final bool confirmed;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TdeeAnalyticsQuery &&
        other.confirmed == confirmed &&
        setEquals(other.cycleIds, cycleIds);
  }

  @override
  int get hashCode => Object.hash(confirmed, Object.hashAllUnordered(cycleIds));
}

/// Provides fully resolved TDEE analytics state for charts and insights.
@riverpod
Future<TdeeAnalyticsState> tdeeAnalytics(
  Ref ref,
  TdeeAnalyticsQuery query,
) async {
  final keepAliveLink = ref.keepAlive();
  try {
    final tdee = await ref.watch(
      query.confirmed
          ? confirmedDailyTdeeProvider.future
          : dailyTdeeProvider.future,
    );
    if (!ref.mounted) {
      throw StateError('TdeeAnalytics provider was disposed.');
    }
    final settings = tdee.settings;

    final availableCycles = TdeeCycleResolver.resolveGoalCycles(settings);
    final individualCycles = availableCycles
        .where((cycle) => !cycle.isAllGoals)
        .toList(growable: false);
    final selectedCycles = query.cycleIds.contains('all')
        ? individualCycles
        : individualCycles
              .where((cycle) => query.cycleIds.contains(cycle.id))
              .toList(growable: false);
    final effectiveSelectedCycles = selectedCycles.isEmpty
        ? <TdeeAnalyticsGoalCycle>[individualCycles.first]
        : selectedCycles;

    final now = ref.watch(clockProvider)();
    final window = TdeeAnalyticsService.resolveDateWindowForCycles(
      cycles: effectiveSelectedCycles,
      today: now,
    );

    final points = TdeeAnalyticsService.buildPoints(
      startDate: window.start,
      endDate: window.end,
      settings: settings,
      tdeeByDay: tdee.through(window.end),
      weights: tdee.weights,
    );

    return TdeeAnalyticsState(points: points);
  } finally {
    keepAliveLink.close();
  }
}
