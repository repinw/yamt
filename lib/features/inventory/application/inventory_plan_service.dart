import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/application/calorie_day_log_service.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_plan_days.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_calorie_bridge_flow.dart';
import 'package:yamt/features/inventory/domain/inventory_eat_outcome.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_policy.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';

part 'inventory_plan_service.g.dart';

/// The inventory plan service.
@riverpod
InventoryPlanService inventoryPlanService(Ref ref) {
  return InventoryPlanService(
    dayLog: ref.watch(calorieDayLogServiceProvider),
    userId: ref.watch(firebaseAuthProvider).currentUser?.uid,
    clock: ref.watch(clockProvider),
  );
}

/// Plans foods for a later day: saves a diary entry that takes no stock.
class InventoryPlanService {
  /// Creates the service.
  const new({
    required this._dayLog,
    required this._userId,
    required this._clock,
  });

  static const _uuid = Uuid();

  final CalorieDayLogService _dayLog;
  final String? _userId;
  final DateTime Function() _clock;

  /// Whether [request] becomes a plan: the user plans it, or its day lies
  /// after today.
  bool isPlan(InventoryItemEatRequest request) =>
      request.isPlan || _dayLog.plansOn(request.loggedAt);

  /// Saves [request] of [item] as a plan, or as one plan per day of
  /// [InventoryItemEatRequest.planDays] when it has some. The plans are saved
  /// together: when one fails, none stays. A plan belongs to no meal; that of
  /// [request] is only what versions without this state show.
  ///
  /// [item] is a Vorrat item, or a food that is not in the Vorrat when
  /// [inVorrat] is false, such as a search result; the plan then names no
  /// Vorrat item.
  Future<InventoryEatOutcome> plan({
    required InventoryItem item,
    required InventoryItemEatRequest request,
    bool inVorrat = true,
  }) async {
    final profile = InventoryCalorieBridgeFlow.buildProfileFromInventoryItem(
      item,
    );
    if (profile == null) {
      return const InventoryEatFailed(InventoryEatFailure.noNutrition);
    }
    if (!canDirectlySaveInventoryItemEatRequest(item, request)) {
      return const InventoryEatFailed(InventoryEatFailure.cannotPlan);
    }
    final userId = _userId;
    if (userId == null) {
      return const InventoryEatFailed(InventoryEatFailure.notSaved);
    }
    final now = _clock();
    final entries = [
      for (final onDay in [
        // A day before today plans today, as the single plan does.
        for (final day in planDaysFrom(request.planDays, now))
          request.copyWith(loggedAt: loggedAtOnDay(day, now: now)),
        if (request.planDays.isEmpty) request,
      ])
        InventoryCalorieBridgeFlow.buildCalorieEntry(
          id: _uuid.v4(),
          userId: userId,
          profile: profile,
          inventoryContext: InventoryCalorieBridgeFlow.buildInventoryContext(
            item: item,
            request: onDay,
          ),
          request: onDay,
          now: now,
          inVorrat: inVorrat,
          icon: item.icon,
        ).copyWith(withoutMeal: true),
    ];
    if (request.planDays.isEmpty) {
      await _dayLog.plan(entries.single);
    } else {
      await _dayLog.savePlans(entries);
    }
    return InventoryEatPlanned(entries);
  }

  /// Deletes [plans].
  Future<void> unplan(List<CalorieEntry> plans) => _dayLog.deletePlans(plans);
}
