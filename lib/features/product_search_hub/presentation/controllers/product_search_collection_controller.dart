import 'dart:developer' show log;

import 'package:collection/collection.dart';
import 'package:meta/meta.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/provider/ref_while_alive.dart';
import 'package:yamt/features/inventory/application/inventory_same_food_service.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_plan_pack.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/collected_food.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_rules.dart';

part 'product_search_collection_controller.g.dart';

/// What the cook has collected in the open search.
@immutable
class ProductSearchCollection {
  /// Creates a collection.
  const new({
    this.foods = const [],
    this.loggedAt,
    this.mealType,
    this.isSaving = false,
    this.additions = 0,
    this.lastKey,
    this.isStockUnread = false,
    this.openLookups = 0,
  });

  /// The foods, in the order they were collected.
  final List<CollectedFood> foods;

  /// The day the foods go to; null is the day of the way in.
  final DateTime? loggedAt;

  /// The meal the foods go to; null is the meal of the way in.
  final MealType? mealType;

  /// Whether the foods are being saved.
  final bool isSaving;

  /// Counts the foods that joined, so the search can start over after each.
  final int additions;

  /// The key of the food collected last.
  final String? lastKey;

  /// Whether the Vorrat could not be read for a hit (S58).
  final bool isStockUnread;

  /// How many plus taps or row taps still look up their food in the Vorrat.
  final int openLookups;

  /// The food collected last, also when it stood in the list before (S62);
  /// the last of the list when that one was removed. Null when empty.
  CollectedFood? get latest =>
      foods.firstWhereOrNull((food) => food.key == lastKey) ?? foods.lastOrNull;

  /// Whether nothing is collected.
  bool get isEmpty => foods.isEmpty;

  /// Whether the food [key] is collected.
  bool contains(String key) => foods.any((food) => food.key == key);

  /// The key under which the food of [row] is collected, or null. A brand hit
  /// whose barcode lies in the Vorrat is collected as that own pack (S37), so
  /// its [ProductSearchRow.stockBarcode] finds it too.
  String? keyOf(ProductSearchRow row) => foods
      .firstWhereOrNull(
        (food) =>
            food.key == row.foodKey ||
            switch (food.source) {
              CollectedStockFood(:final packs) => inventoryPacksWithBarcode(
                row.stockBarcode,
                packs,
              ).isNotEmpty,
              CollectedNewFood() => false,
            },
      )
      ?.key;

  /// Whether the save button can be tapped (K30).
  bool get canSave => canPlan && foods.every((food) => food.isReady);

  /// Whether everything can be planned (K53): every food has an amount. A
  /// plan takes no stock, so the Vorrat sets no limit. Not while a food is
  /// still looked up, which would be lost (K30).
  bool get canPlan =>
      !isSaving &&
      openLookups == 0 &&
      foods.isNotEmpty &&
      foods.every((food) => !food.amount.isEmpty);

  /// This collection with the given changes.
  ProductSearchCollection copyWith({
    List<CollectedFood>? foods,
    DateTime? loggedAt,
    MealType? mealType,
    bool? isSaving,
    int? additions,
    String? lastKey,
    bool? isStockUnread,
    int? openLookups,
  }) => ProductSearchCollection(
    foods: foods ?? this.foods,
    loggedAt: loggedAt ?? this.loggedAt,
    mealType: mealType ?? this.mealType,
    isSaving: isSaving ?? this.isSaving,
    additions: additions ?? this.additions,
    lastKey: lastKey ?? this.lastKey,
    isStockUnread: isStockUnread ?? this.isStockUnread,
    openLookups: openLookups ?? this.openLookups,
  );
}

/// The collection of the open search (#940). One per search: it goes when the
/// search closes.
@riverpod
class ProductSearchCollectionController
    extends _$ProductSearchCollectionController {
  @override
  ProductSearchCollection build() => const ProductSearchCollection();

  /// Adds [food]; a food collected before takes its new amount in place.
  void collect(CollectedFood food) {
    state = state.copyWith(
      foods: state.contains(food.key)
          ? _replaced(food.key, (_) => food)
          : [...state.foods, food],
      additions: state.additions + 1,
      lastKey: food.key,
    );
  }

  /// Names the food collected last as the row that took it (S89).
  void nameLatest(String rowName) {
    final food = state.latest;
    if (food == null) return;
    state = state.copyWith(
      foods: _replaced(food.key, (food) => food.named(rowName)),
    );
  }

  /// The Vorrat packs the food of [row] is taken from in the diary, the one to
  /// eat from first: those of the row, or for a brand hit those with its
  /// barcode (S37) that have all the values the plus needs (S42). A hit that is
  /// a product of its own has none (K51). A Vorrat that cannot be read gives
  /// none, so the hit is taken as a new food, and
  /// [ProductSearchCollection.isStockUnread] says so (S58).
  Future<List<InventoryItem>> stockPacks(ProductSearchRow row) async {
    final barcode = row.stockBarcode;
    if (barcode == null) return row.packs;
    state = state.copyWith(openLookups: state.openLookups + 1);
    try {
      final packs = await ref.whileAlive(
        inventorySameFoodServiceProvider,
        (service) => service.loadPacksWithBarcode(barcode),
      );
      return [
        for (final pack in packs)
          if (hasProductSearchPlusValues(pack.nutrition)) pack,
      ];
    } on Object catch (error, stackTrace) {
      log(
        'Failed to read the Vorrat packs of $barcode.',
        name: 'ProductSearchCollectionController',
        error: error,
        stackTrace: stackTrace,
      );
      if (ref.mounted) state = state.copyWith(isStockUnread: true);
      return const [];
    } finally {
      if (ref.mounted) {
        state = state.copyWith(openLookups: state.openLookups - 1);
      }
    }
  }

  /// Takes the food [key] out.
  void remove(String key) {
    state = state.copyWith(
      foods: [
        for (final food in state.foods)
          if (food.key != key) food,
      ],
    );
  }

  /// Sets the amount of the food [key].
  void changeAmount(String key, CollectedAmount amount) {
    state = state.copyWith(
      foods: _replaced(key, (food) => food.withAmount(amount)),
    );
  }

  /// Sets the day or the meal all foods go to.
  void changeWhen({DateTime? loggedAt, MealType? mealType}) {
    state = state.copyWith(loggedAt: loggedAt, mealType: mealType);
  }

  /// Saves the foods one by one with [saveFood]. A saved food leaves the
  /// collection at once; the first one that fails stops the save, so it and
  /// the rest stay collected (K32).
  ///
  /// With [asPlan] the foods are planned, which the Vorrat does not limit.
  ///
  /// Returns whether all were saved, or null when nothing was started.
  Future<bool?> save(
    Future<bool> Function(CollectedFood food) saveFood, {
    bool asPlan = false,
  }) async {
    if (!(asPlan ? state.canPlan : state.canSave)) return null;
    // The search may close while a save runs.
    final link = ref.keepAlive();
    try {
      state = state.copyWith(isSaving: true);
      for (final food in state.foods) {
        var saved = false;
        try {
          saved = await saveFood(food);
        } on Object catch (error, stackTrace) {
          log(
            'Failed to save the collected food ${food.key}.',
            name: 'ProductSearchCollectionController',
            error: error,
            stackTrace: stackTrace,
          );
        }
        if (!ref.mounted) return false;
        if (!saved) return false;
        remove(food.key);
      }
      return true;
    } finally {
      if (ref.mounted) state = state.copyWith(isSaving: false);
      link.close();
    }
  }

  List<CollectedFood> _replaced(
    String key,
    CollectedFood Function(CollectedFood food) change,
  ) => [
    for (final food in state.foods)
      if (food.key == key) change(food) else food,
  ];
}
