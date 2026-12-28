// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_icon_requests_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Item icon requests repository provider.

@ProviderFor(itemIconRequestsRepository)
final itemIconRequestsRepositoryProvider =
    ItemIconRequestsRepositoryProvider._();

/// Item icon requests repository provider.

final class ItemIconRequestsRepositoryProvider
    extends
        $FunctionalProvider<
          ItemIconRequestsRepository,
          ItemIconRequestsRepository,
          ItemIconRequestsRepository
        >
    with $Provider<ItemIconRequestsRepository> {
  /// Item icon requests repository provider.
  ItemIconRequestsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'itemIconRequestsRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$itemIconRequestsRepositoryHash();

  @$internal
  @override
  $ProviderElement<ItemIconRequestsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ItemIconRequestsRepository create(Ref ref) {
    return itemIconRequestsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ItemIconRequestsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ItemIconRequestsRepository>(value),
    );
  }
}

String _$itemIconRequestsRepositoryHash() =>
    r'6a97abccb413301a4ed9647109638678e13020b6';
