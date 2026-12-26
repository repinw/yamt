// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_stock_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The repository that writes meals together with their stock.

@ProviderFor(mealStockRepository)
final mealStockRepositoryProvider = MealStockRepositoryProvider._();

/// The repository that writes meals together with their stock.

final class MealStockRepositoryProvider
    extends
        $FunctionalProvider<
          MealStockRepository,
          MealStockRepository,
          MealStockRepository
        >
    with $Provider<MealStockRepository> {
  /// The repository that writes meals together with their stock.
  MealStockRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mealStockRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mealStockRepositoryHash();

  @$internal
  @override
  $ProviderElement<MealStockRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MealStockRepository create(Ref ref) {
    return mealStockRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MealStockRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MealStockRepository>(value),
    );
  }
}

String _$mealStockRepositoryHash() =>
    r'7e2e892c937fe7012cbe96f1087c0881d4b5c723';
