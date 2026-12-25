import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/application/calorie_entry_saver.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/'
    'calorie_inventory_create_context.dart';
import 'package:yamt/features/calories/domain/calorie_product_lookup_models.dart';
import 'package:yamt/features/inventory/application/eaten_entry_icons.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_calorie_bridge_flow.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_pending_consumption_store.dart';
import 'package:yamt/features/inventory/application/inventory_plan_service.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_serving_suggestion_service.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_calorie_entry_commit_store.dart';
import 'package:yamt/features/inventory/domain/food_fingerprint.dart';
import 'package:yamt/features/inventory/domain/inventory_eat_outcome.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_policy.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/domain/inventory_stock_count.dart';
import 'package:yamt/features/inventory/domain/unweighed_piece_entry.dart';

part 'inventory_eat_service.g.dart';

/// The inventory eat service.
@riverpod
InventoryEatService inventoryEatService(Ref ref) {
  return InventoryEatService(
    saver: ref.watch(calorieEntrySaverProvider),
    commitStore: ref.watch(inventoryCalorieEntryCommitStoreProvider),
    pendings: ref.watch(inventoryPendingConsumptionStoreProvider),
    planner: ref.watch(inventoryPlanServiceProvider),
    servings: ref.watch(inventoryServingSuggestionServiceProvider),
    userId: ref.watch(firebaseAuthProvider).currentUser?.uid,
    followIcon: ref.watch(eatenEntryIconsProvider.notifier).follow,
    clock: ref.watch(clockProvider),
  );
}

/// Eats from the Vorrat into the diary: saves each diary entry together
/// with the stock it takes, in one write.
class InventoryEatService {
  /// Creates the service.
  const new({
    required this._saver,
    required this._commitStore,
    required this._pendings,
    required this._planner,
    required this._servings,
    required this._userId,
    required this._followIcon,
    required this._clock,
  });

  static const _uuid = Uuid();

  final CalorieEntrySaver _saver;
  final InventoryCalorieEntryCommitStore _commitStore;
  final InventoryPendingConsumptionStore _pendings;
  final InventoryPlanService _planner;
  final InventoryServingSuggestionService _servings;
  final String? _userId;
  final void Function(CalorieEntry entry) _followIcon;
  final DateTime Function() _clock;

  /// Saves [entry] and the stock of [pendings] in one write, then finalizes
  /// them. Every diary entry that takes stock is persisted here. Returns
  /// false when nothing was saved; [pendings] then stay reserved.
  Future<bool> commit(
    CalorieEntry entry,
    List<PendingInventoryConsumption> pendings,
  ) async {
    final results = await _commitStore.commitEntryAndInventoryItems(
      entry: entry,
      pendingConsumptions: pendings,
    );
    if (results == null) {
      return false;
    }
    for (final (index, result) in results.indexed) {
      _pendings.finalize(
        id: pendings[index].id,
        itemId: result.itemId,
        quantity: result.quantity,
        currentAmount: result.currentAmount,
        consumedAt: entry.loggedAt,
      );
    }
    return true;
  }

  /// Eats [request] of [item]: reserves its stock, then logs the diary
  /// entry with it, or plans it through [InventoryPlanService] when its day
  /// lies after today.
  ///
  /// The reservation is capped at the stock of [stock], the copy of [item]
  /// that the caller shows, and defaults to [item]. Fails with
  /// [InventoryEatFailure.noStock] when nothing can be reserved. Releases the
  /// reservation when the eat fails, throws, or plans. Keeps it for
  /// [InventoryEatNeedsEditor], which ends it.
  Future<InventoryEatOutcome> eat({
    required InventoryItem item,
    required InventoryItemEatRequest request,
    InventoryItem? stock,
  }) async {
    final pending = _pendings.stage(stock ?? item, request.inventoryAmount);
    if (pending == null) {
      return const InventoryEatFailed(InventoryEatFailure.noStock);
    }
    return await _releasingOnFailure(
      pending,
      () => _log(item, request, pending),
    );
  }

  /// Logs [entry] as the calorie editor returned it, with the [pending]
  /// stock, and adds the Vorrat source of [inventoryContext] to it. Fails
  /// when [pending] is gone. Releases it when the save fails or throws.
  Future<InventoryEatOutcome> _logEdited({
    required InventoryItem item,
    required CalorieEntry entry,
    required PendingInventoryConsumption pending,
    required CalorieInventoryCreateContext inventoryContext,
    CalorieScannedSourceRef? scannedSourceRef,
  }) async {
    if (_pendings.pendingConsumptionById(pending.id) == null) {
      return const InventoryEatFailed(InventoryEatFailure.notSaved);
    }
    return await _releasingOnFailure(
      pending,
      () => _save(
        InventoryCalorieBridgeFlow.withCountedPortion(
          entry.copyWith(
            sourceInventoryItemId: inventoryContext.inventoryItemId,
            sourceInventoryAmountToRestore:
                inventoryContext.inventoryAmountToRestore,
          ),
          inventoryContext,
        ),
        item: item,
        pending: pending,
        inventoryContext: inventoryContext,
        scannedSourceRef: scannedSourceRef,
      ),
    );
  }

  Future<InventoryEatOutcome> _releasingOnFailure(
    PendingInventoryConsumption pending,
    Future<InventoryEatOutcome> Function() eat,
  ) async {
    try {
      final outcome = await eat();
      if (outcome is InventoryEatFailed || outcome is InventoryEatPlanned) {
        await _pendings.discard(pending.id);
      }
      return outcome;
    } on Object {
      await _pendings.discard(pending.id);
      rethrow;
    }
  }

  Future<InventoryEatOutcome> _log(
    InventoryItem item,
    InventoryItemEatRequest request,
    PendingInventoryConsumption pending,
  ) async {
    if (_planner.isPlan(request)) {
      return await _planner.plan(item: item, request: request);
    }
    final profile = InventoryCalorieBridgeFlow.buildProfileFromInventoryItem(
      item,
    );
    if (profile == null) {
      return const InventoryEatFailed(InventoryEatFailure.noNutrition);
    }
    final inventoryContext = InventoryCalorieBridgeFlow.buildInventoryContext(
      item: item,
      request: request,
      stagedAmount: pending.amount,
    );
    final scannedSourceRef = InventoryCalorieBridgeFlow.buildScannedSourceRef(
      item: item,
      profile: profile,
    );
    if (!canDirectlySaveInventoryItemEatRequest(item, request)) {
      return InventoryEatNeedsEditor(
        profile: profile,
        inventoryContext: inventoryContext,
        confirm: (edited) => _logEdited(
          item: item,
          entry: edited.copyWith(icon: item.icon),
          pending: pending,
          inventoryContext: inventoryContext,
          scannedSourceRef: scannedSourceRef,
        ),
        cancel: () async {
          await _pendings.discard(pending.id);
        },
      );
    }

    final userId = _userId;
    if (userId == null) {
      return const InventoryEatFailed(InventoryEatFailure.notSaved);
    }
    final entry = InventoryCalorieBridgeFlow.buildCalorieEntry(
      id: _uuid.v4(),
      userId: userId,
      profile: profile,
      inventoryContext: inventoryContext,
      request: request,
      now: _clock(),
      icon: item.icon,
    );
    return await _save(
      entry,
      item: item,
      pending: pending,
      inventoryContext: inventoryContext,
      scannedSourceRef: scannedSourceRef,
    );
  }

  Future<InventoryEatOutcome> _save(
    CalorieEntry entry, {
    required InventoryItem item,
    required PendingInventoryConsumption pending,
    required CalorieInventoryCreateContext inventoryContext,
    required CalorieScannedSourceRef? scannedSourceRef,
  }) async {
    final saved = await _saver(
      entry,
      scannedSourceRef: scannedSourceRef,
      persistEntry: (entry) => commit(entry, [pending]),
    );
    if (!saved) {
      return const InventoryEatFailed(InventoryEatFailure.notSaved);
    }
    _followIcon(entry);
    recordEaten(entry, item: item);
    return InventoryEatLogged(entry, takenAmount: pending.amount);
  }

  /// Remembers [entry], a food saved as eaten, as what the user ate of it
  /// last time, with the portion it was counted in. Every way of eating a
  /// food records it here, in the background; a failure is logged and never
  /// fails the eat. A meal, a recipe, a quick entry, and pieces of an
  /// unknown weight are not remembered.
  ///
  /// The food is told by [item], else by the name and brand of [entry]. With
  /// [item], other users learn the weight of one piece of it, unless the food
  /// stays private.
  void recordEaten(CalorieEntry entry, {InventoryItem? item}) {
    if (entry.consumedAmount <= 0 ||
        entry.isQuickEntry ||
        entry.isBundle ||
        entry.bundleConsumedPortions != null ||
        entry.bundleSourceTemplateId != null ||
        isUnweighedPieceEntry(entry)) {
      return;
    }
    final portionAmount = entry.portionAmount;
    unawaited(
      _servings.recordSelection(
        foodFingerprint:
            item?.resolvedFoodFingerprint ??
            computeFoodFingerprint(name: entry.name, brand: entry.brand),
        globalFoodItemId: item?.globalFoodItemId,
        amount: portionAmount ?? entry.consumedAmount,
        totalAmount: entry.consumedAmount,
        unit: entry.consumedUnit,
        label: portionAmount == null ? null : entry.portionLabel,
        selectedAt: _clock(),
        // Others read a shared amount as the weight of one piece.
        share:
            item != null &&
            !item.staysPrivate &&
            portionAmount != null &&
            isOnePieceOf(item, portionAmount),
      ),
    );
  }
}
