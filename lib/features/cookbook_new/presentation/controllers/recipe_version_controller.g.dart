// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_version_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Keeps "Wie letztes Mal" of the recipe [recipeId] as a Fassung, deletes its
/// Fassungen, and brings them back.

@ProviderFor(RecipeVersionController)
final recipeVersionControllerProvider = RecipeVersionControllerFamily._();

/// Keeps "Wie letztes Mal" of the recipe [recipeId] as a Fassung, deletes its
/// Fassungen, and brings them back.
final class RecipeVersionControllerProvider
    extends $AsyncNotifierProvider<RecipeVersionController, void> {
  /// Keeps "Wie letztes Mal" of the recipe [recipeId] as a Fassung, deletes its
  /// Fassungen, and brings them back.
  RecipeVersionControllerProvider._({
    required RecipeVersionControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'recipeVersionControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recipeVersionControllerHash();

  @override
  String toString() {
    return r'recipeVersionControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  RecipeVersionController create() => RecipeVersionController();

  @override
  bool operator ==(Object other) {
    return other is RecipeVersionControllerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recipeVersionControllerHash() =>
    r'109978a80a72d54a43b3aecfbf3298e60f965651';

/// Keeps "Wie letztes Mal" of the recipe [recipeId] as a Fassung, deletes its
/// Fassungen, and brings them back.

final class RecipeVersionControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          RecipeVersionController,
          AsyncValue<void>,
          void,
          FutureOr<void>,
          String
        > {
  RecipeVersionControllerFamily._()
    : super(
        retry: null,
        name: r'recipeVersionControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Keeps "Wie letztes Mal" of the recipe [recipeId] as a Fassung, deletes its
  /// Fassungen, and brings them back.

  RecipeVersionControllerProvider call(String recipeId) =>
      RecipeVersionControllerProvider._(argument: recipeId, from: this);

  @override
  String toString() => r'recipeVersionControllerProvider';
}

/// Keeps "Wie letztes Mal" of the recipe [recipeId] as a Fassung, deletes its
/// Fassungen, and brings them back.

abstract class _$RecipeVersionController extends $AsyncNotifier<void> {
  late final _$args = ref.$arg as String;
  String get recipeId => _$args;

  FutureOr<void> build(String recipeId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, void>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
