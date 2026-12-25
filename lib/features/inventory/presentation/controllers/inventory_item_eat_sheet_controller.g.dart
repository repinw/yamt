// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inventory_item_eat_sheet_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Holds the input of the eat page for one inventory item.

@ProviderFor(InventoryItemEatSheetController)
final inventoryItemEatSheetControllerProvider =
    InventoryItemEatSheetControllerFamily._();

/// Holds the input of the eat page for one inventory item.
final class InventoryItemEatSheetControllerProvider
    extends
        $NotifierProvider<
          InventoryItemEatSheetController,
          InventoryItemEatSheetState
        > {
  /// Holds the input of the eat page for one inventory item.
  InventoryItemEatSheetControllerProvider._({
    required InventoryItemEatSheetControllerFamily super.from,
    required ({
      InventoryItem item,
      EatPortionNames names,
      num? initialInventoryAmount,
      DateTime? initialLoggedAt,
      MealType? initialMealType,
      bool hasOpenStock,
    })
    super.argument,
  }) : super(
         retry: null,
         name: r'inventoryItemEatSheetControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$inventoryItemEatSheetControllerHash();

  @override
  String toString() {
    return r'inventoryItemEatSheetControllerProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  InventoryItemEatSheetController create() => InventoryItemEatSheetController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InventoryItemEatSheetState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InventoryItemEatSheetState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is InventoryItemEatSheetControllerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$inventoryItemEatSheetControllerHash() =>
    r'17ade7ae0a573c611e9559bba61f42996811f77c';

/// Holds the input of the eat page for one inventory item.

final class InventoryItemEatSheetControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          InventoryItemEatSheetController,
          InventoryItemEatSheetState,
          InventoryItemEatSheetState,
          InventoryItemEatSheetState,
          ({
            InventoryItem item,
            EatPortionNames names,
            num? initialInventoryAmount,
            DateTime? initialLoggedAt,
            MealType? initialMealType,
            bool hasOpenStock,
          })
        > {
  InventoryItemEatSheetControllerFamily._()
    : super(
        retry: null,
        name: r'inventoryItemEatSheetControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Holds the input of the eat page for one inventory item.

  InventoryItemEatSheetControllerProvider call({
    required InventoryItem item,
    required EatPortionNames names,
    num? initialInventoryAmount,
    DateTime? initialLoggedAt,
    MealType? initialMealType,
    bool hasOpenStock = false,
  }) => InventoryItemEatSheetControllerProvider._(
    argument: (
      item: item,
      names: names,
      initialInventoryAmount: initialInventoryAmount,
      initialLoggedAt: initialLoggedAt,
      initialMealType: initialMealType,
      hasOpenStock: hasOpenStock,
    ),
    from: this,
  );

  @override
  String toString() => r'inventoryItemEatSheetControllerProvider';
}

/// Holds the input of the eat page for one inventory item.

abstract class _$InventoryItemEatSheetController
    extends $Notifier<InventoryItemEatSheetState> {
  late final _$args =
      ref.$arg
          as ({
            InventoryItem item,
            EatPortionNames names,
            num? initialInventoryAmount,
            DateTime? initialLoggedAt,
            MealType? initialMealType,
            bool hasOpenStock,
          });
  InventoryItem get item => _$args.item;
  EatPortionNames get names => _$args.names;
  num? get initialInventoryAmount => _$args.initialInventoryAmount;
  DateTime? get initialLoggedAt => _$args.initialLoggedAt;
  MealType? get initialMealType => _$args.initialMealType;
  bool get hasOpenStock => _$args.hasOpenStock;

  InventoryItemEatSheetState build({
    required InventoryItem item,
    required EatPortionNames names,
    num? initialInventoryAmount,
    DateTime? initialLoggedAt,
    MealType? initialMealType,
    bool hasOpenStock = false,
  });
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<InventoryItemEatSheetState, InventoryItemEatSheetState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                InventoryItemEatSheetState,
                InventoryItemEatSheetState
              >,
              InventoryItemEatSheetState,
              Object?,
              Object?
            >;
    return element.handleCreate(
      ref,
      () => build(
        item: _$args.item,
        names: _$args.names,
        initialInventoryAmount: _$args.initialInventoryAmount,
        initialLoggedAt: _$args.initialLoggedAt,
        initialMealType: _$args.initialMealType,
        hasOpenStock: _$args.hasOpenStock,
      ),
    );
  }
}
