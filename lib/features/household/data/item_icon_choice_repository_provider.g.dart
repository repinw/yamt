// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_icon_choice_repository_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The own icon choices of the current household and user. It is not beside
/// the class, because `lib/core` cannot read the keys of the two.

@ProviderFor(itemIconChoiceRepository)
final itemIconChoiceRepositoryProvider = ItemIconChoiceRepositoryProvider._();

/// The own icon choices of the current household and user. It is not beside
/// the class, because `lib/core` cannot read the keys of the two.

final class ItemIconChoiceRepositoryProvider
    extends
        $FunctionalProvider<
          ItemIconChoiceRepository,
          ItemIconChoiceRepository,
          ItemIconChoiceRepository
        >
    with $Provider<ItemIconChoiceRepository> {
  /// The own icon choices of the current household and user. It is not beside
  /// the class, because `lib/core` cannot read the keys of the two.
  ItemIconChoiceRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'itemIconChoiceRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$itemIconChoiceRepositoryHash();

  @$internal
  @override
  $ProviderElement<ItemIconChoiceRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ItemIconChoiceRepository create(Ref ref) {
    return itemIconChoiceRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ItemIconChoiceRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ItemIconChoiceRepository>(value),
    );
  }
}

String _$itemIconChoiceRepositoryHash() =>
    r'b3bb34eb7b9552d332b1e985fd3fa9a9089f40ce';
