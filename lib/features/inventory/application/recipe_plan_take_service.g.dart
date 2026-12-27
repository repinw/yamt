// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_plan_take_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The take service.

@ProviderFor(recipePlanTakeService)
final recipePlanTakeServiceProvider = RecipePlanTakeServiceProvider._();

/// The take service.

final class RecipePlanTakeServiceProvider
    extends
        $FunctionalProvider<
          RecipePlanTakeService,
          RecipePlanTakeService,
          RecipePlanTakeService
        >
    with $Provider<RecipePlanTakeService> {
  /// The take service.
  RecipePlanTakeServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipePlanTakeServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipePlanTakeServiceHash();

  @$internal
  @override
  $ProviderElement<RecipePlanTakeService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RecipePlanTakeService create(Ref ref) {
    return recipePlanTakeService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecipePlanTakeService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecipePlanTakeService>(value),
    );
  }
}

String _$recipePlanTakeServiceHash() =>
    r'82a6e0a94336e7042dd7b253dd768f1eb0b73eb6';
