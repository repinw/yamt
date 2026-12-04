// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_draft_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Recipe draft service.

@ProviderFor(recipeDraftService)
final recipeDraftServiceProvider = RecipeDraftServiceProvider._();

/// Recipe draft service.

final class RecipeDraftServiceProvider
    extends
        $FunctionalProvider<
          RecipeDraftService,
          RecipeDraftService,
          RecipeDraftService
        >
    with $Provider<RecipeDraftService> {
  /// Recipe draft service.
  RecipeDraftServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipeDraftServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipeDraftServiceHash();

  @$internal
  @override
  $ProviderElement<RecipeDraftService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RecipeDraftService create(Ref ref) {
    return recipeDraftService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecipeDraftService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecipeDraftService>(value),
    );
  }
}

String _$recipeDraftServiceHash() =>
    r'950e0a551668c4b8bae908b981b6befdba21e1d1';
