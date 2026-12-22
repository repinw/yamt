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
///
/// While the Vorrat of the same household is read again, a meal it had stays
/// the data, so its page keeps its content until the new list says whether the
/// meal is still there. A meal of the household shown before is never kept: it
/// would look gone in the new list.

@ProviderFor(LivePreparedMeal)
final livePreparedMealProvider = LivePreparedMealFamily._();

/// The Vorrat meal [mealId] as it is stored now, or `null` while the Vorrat
/// has no meal with that id. Every meal page reads its meal here.
///
/// While the Vorrat of the same household is read again, a meal it had stays
/// the data, so its page keeps its content until the new list says whether the
/// meal is still there. A meal of the household shown before is never kept: it
/// would look gone in the new list.
final class LivePreparedMealProvider
    extends $NotifierProvider<LivePreparedMeal, AsyncValue<PreparedMeal?>> {
  /// The Vorrat meal [mealId] as it is stored now, or `null` while the Vorrat
  /// has no meal with that id. Every meal page reads its meal here.
  ///
  /// While the Vorrat of the same household is read again, a meal it had stays
  /// the data, so its page keeps its content until the new list says whether the
  /// meal is still there. A meal of the household shown before is never kept: it
  /// would look gone in the new list.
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
  LivePreparedMeal create() => LivePreparedMeal();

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

String _$livePreparedMealHash() => r'da4b3b8e96dc83038699838fa46440e58b18bcec';

/// The Vorrat meal [mealId] as it is stored now, or `null` while the Vorrat
/// has no meal with that id. Every meal page reads its meal here.
///
/// While the Vorrat of the same household is read again, a meal it had stays
/// the data, so its page keeps its content until the new list says whether the
/// meal is still there. A meal of the household shown before is never kept: it
/// would look gone in the new list.

final class LivePreparedMealFamily extends $Family
    with
        $ClassFamilyOverride<
          LivePreparedMeal,
          AsyncValue<PreparedMeal?>,
          AsyncValue<PreparedMeal?>,
          AsyncValue<PreparedMeal?>,
          String
        > {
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
  ///
  /// While the Vorrat of the same household is read again, a meal it had stays
  /// the data, so its page keeps its content until the new list says whether the
  /// meal is still there. A meal of the household shown before is never kept: it
  /// would look gone in the new list.

  LivePreparedMealProvider call(String mealId) =>
      LivePreparedMealProvider._(argument: mealId, from: this);

  @override
  String toString() => r'livePreparedMealProvider';
}

/// The Vorrat meal [mealId] as it is stored now, or `null` while the Vorrat
/// has no meal with that id. Every meal page reads its meal here.
///
/// While the Vorrat of the same household is read again, a meal it had stays
/// the data, so its page keeps its content until the new list says whether the
/// meal is still there. A meal of the household shown before is never kept: it
/// would look gone in the new list.

abstract class _$LivePreparedMeal extends $Notifier<AsyncValue<PreparedMeal?>> {
  late final _$args = ref.$arg as String;
  String get mealId => _$args;

  AsyncValue<PreparedMeal?> build(String mealId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<PreparedMeal?>, AsyncValue<PreparedMeal?>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<PreparedMeal?>, AsyncValue<PreparedMeal?>>,
              AsyncValue<PreparedMeal?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
