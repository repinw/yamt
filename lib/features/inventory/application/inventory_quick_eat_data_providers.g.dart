// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inventory_quick_eat_data_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Loads live inventory data for quick-eat pickers.

@ProviderFor(inventoryQuickEatInventory)
final inventoryQuickEatInventoryProvider =
    InventoryQuickEatInventoryProvider._();

/// Loads live inventory data for quick-eat pickers.

final class InventoryQuickEatInventoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<InventoryQuickEatInventoryData>,
          InventoryQuickEatInventoryData,
          FutureOr<InventoryQuickEatInventoryData>
        >
    with
        $FutureModifier<InventoryQuickEatInventoryData>,
        $FutureProvider<InventoryQuickEatInventoryData> {
  /// Loads live inventory data for quick-eat pickers.
  InventoryQuickEatInventoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inventoryQuickEatInventoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inventoryQuickEatInventoryHash();

  @$internal
  @override
  $FutureProviderElement<InventoryQuickEatInventoryData> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<InventoryQuickEatInventoryData> create(Ref ref) {
    return inventoryQuickEatInventory(ref);
  }
}

String _$inventoryQuickEatInventoryHash() =>
    r'75b7156188f836d772754bbfc4dcdae0b9e11482';

/// The Vorrat meal [mealId] as it is stored now, or `null` while the Vorrat
/// has no meal with that id. Every meal page reads its meal here.

@ProviderFor(livePreparedMeal)
final livePreparedMealProvider = LivePreparedMealFamily._();

/// The Vorrat meal [mealId] as it is stored now, or `null` while the Vorrat
/// has no meal with that id. Every meal page reads its meal here.

final class LivePreparedMealProvider
    extends
        $FunctionalProvider<
          AsyncValue<PreparedMeal?>,
          AsyncValue<PreparedMeal?>,
          AsyncValue<PreparedMeal?>
        >
    with $Provider<AsyncValue<PreparedMeal?>> {
  /// The Vorrat meal [mealId] as it is stored now, or `null` while the Vorrat
  /// has no meal with that id. Every meal page reads its meal here.
  LivePreparedMealProvider._({
    required LivePreparedMealFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'livePreparedMealProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$livePreparedMealHash();

  @override
  String toString() {
    return r'livePreparedMealProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<PreparedMeal?>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<PreparedMeal?> create(Ref ref) {
    final argument = this.argument as String;
    return livePreparedMeal(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<PreparedMeal?> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<PreparedMeal?>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LivePreparedMealProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$livePreparedMealHash() => r'd9948404e673c931aeb610bfaa483bd94c441d7d';

/// The Vorrat meal [mealId] as it is stored now, or `null` while the Vorrat
/// has no meal with that id. Every meal page reads its meal here.

final class LivePreparedMealFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<PreparedMeal?>, String> {
  LivePreparedMealFamily._()
    : super(
        retry: null,
        name: r'livePreparedMealProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The Vorrat meal [mealId] as it is stored now, or `null` while the Vorrat
  /// has no meal with that id. Every meal page reads its meal here.

  LivePreparedMealProvider call(String mealId) =>
      LivePreparedMealProvider._(argument: mealId, from: this);

  @override
  String toString() => r'livePreparedMealProvider';
}
