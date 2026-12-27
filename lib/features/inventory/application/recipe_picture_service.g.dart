// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_picture_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The service that puts pictures onto recipes.

@ProviderFor(recipePictureService)
final recipePictureServiceProvider = RecipePictureServiceProvider._();

/// The service that puts pictures onto recipes.

final class RecipePictureServiceProvider
    extends
        $FunctionalProvider<
          RecipePictureService,
          RecipePictureService,
          RecipePictureService
        >
    with $Provider<RecipePictureService> {
  /// The service that puts pictures onto recipes.
  RecipePictureServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipePictureServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipePictureServiceHash();

  @$internal
  @override
  $ProviderElement<RecipePictureService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RecipePictureService create(Ref ref) {
    return recipePictureService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecipePictureService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecipePictureService>(value),
    );
  }
}

String _$recipePictureServiceHash() =>
    r'f1721c8df2ae3bbcd1b0a5776c65e2d410c1ac24';
