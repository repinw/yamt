// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_photo_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Takes a photo of the recipe [recipeId] and saves it as its picture.

@ProviderFor(RecipePhotoController)
final recipePhotoControllerProvider = RecipePhotoControllerFamily._();

/// Takes a photo of the recipe [recipeId] and saves it as its picture.
final class RecipePhotoControllerProvider
    extends $NotifierProvider<RecipePhotoController, RecipePhotoStatus> {
  /// Takes a photo of the recipe [recipeId] and saves it as its picture.
  RecipePhotoControllerProvider._({
    required RecipePhotoControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'recipePhotoControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recipePhotoControllerHash();

  @override
  String toString() {
    return r'recipePhotoControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  RecipePhotoController create() => RecipePhotoController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecipePhotoStatus value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecipePhotoStatus>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RecipePhotoControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recipePhotoControllerHash() =>
    r'd60cb08859b353c81cb0552e00a7305a3ac0cb38';

/// Takes a photo of the recipe [recipeId] and saves it as its picture.

final class RecipePhotoControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          RecipePhotoController,
          RecipePhotoStatus,
          RecipePhotoStatus,
          RecipePhotoStatus,
          String
        > {
  RecipePhotoControllerFamily._()
    : super(
        retry: null,
        name: r'recipePhotoControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Takes a photo of the recipe [recipeId] and saves it as its picture.

  RecipePhotoControllerProvider call(String recipeId) =>
      RecipePhotoControllerProvider._(argument: recipeId, from: this);

  @override
  String toString() => r'recipePhotoControllerProvider';
}

/// Takes a photo of the recipe [recipeId] and saves it as its picture.

abstract class _$RecipePhotoController extends $Notifier<RecipePhotoStatus> {
  late final _$args = ref.$arg as String;
  String get recipeId => _$args;

  RecipePhotoStatus build(String recipeId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RecipePhotoStatus, RecipePhotoStatus>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RecipePhotoStatus, RecipePhotoStatus>,
              RecipePhotoStatus,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
