// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_ai_picture_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The service that gets one recipe its AI picture. It holds what it writes
/// to, so a picture under way ends in the household it started in.

@ProviderFor(recipeAiPictureService)
final recipeAiPictureServiceProvider = RecipeAiPictureServiceProvider._();

/// The service that gets one recipe its AI picture. It holds what it writes
/// to, so a picture under way ends in the household it started in.

final class RecipeAiPictureServiceProvider
    extends
        $FunctionalProvider<
          RecipeAiPictureService,
          RecipeAiPictureService,
          RecipeAiPictureService
        >
    with $Provider<RecipeAiPictureService> {
  /// The service that gets one recipe its AI picture. It holds what it writes
  /// to, so a picture under way ends in the household it started in.
  RecipeAiPictureServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipeAiPictureServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipeAiPictureServiceHash();

  @$internal
  @override
  $ProviderElement<RecipeAiPictureService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RecipeAiPictureService create(Ref ref) {
    return recipeAiPictureService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecipeAiPictureService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecipeAiPictureService>(value),
    );
  }
}

String _$recipeAiPictureServiceHash() =>
    r'fcf4d3155dce2657bc3bb552bba46707aafefccf';
