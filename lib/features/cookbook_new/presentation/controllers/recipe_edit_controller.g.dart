// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_edit_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Holds "Bearbeiten" of the saved recipe [recipeId], starting from its
/// Fassung [versionId] or from the Original. The state is `null` when the
/// recipe is gone.

@ProviderFor(RecipeEditController)
final recipeEditControllerProvider = RecipeEditControllerFamily._();

/// Holds "Bearbeiten" of the saved recipe [recipeId], starting from its
/// Fassung [versionId] or from the Original. The state is `null` when the
/// recipe is gone.
final class RecipeEditControllerProvider
    extends $AsyncNotifierProvider<RecipeEditController, RecipeEditState?> {
  /// Holds "Bearbeiten" of the saved recipe [recipeId], starting from its
  /// Fassung [versionId] or from the Original. The state is `null` when the
  /// recipe is gone.
  RecipeEditControllerProvider._({
    required RecipeEditControllerFamily super.from,
    required (String, String?) super.argument,
  }) : super(
         retry: null,
         name: r'recipeEditControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recipeEditControllerHash();

  @override
  String toString() {
    return r'recipeEditControllerProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  RecipeEditController create() => RecipeEditController();

  @override
  bool operator ==(Object other) {
    return other is RecipeEditControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recipeEditControllerHash() =>
    r'7f17149fec7d55e7926a44122bd652a4940095eb';

/// Holds "Bearbeiten" of the saved recipe [recipeId], starting from its
/// Fassung [versionId] or from the Original. The state is `null` when the
/// recipe is gone.

final class RecipeEditControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          RecipeEditController,
          AsyncValue<RecipeEditState?>,
          RecipeEditState?,
          FutureOr<RecipeEditState?>,
          (String, String?)
        > {
  RecipeEditControllerFamily._()
    : super(
        retry: null,
        name: r'recipeEditControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Holds "Bearbeiten" of the saved recipe [recipeId], starting from its
  /// Fassung [versionId] or from the Original. The state is `null` when the
  /// recipe is gone.

  RecipeEditControllerProvider call(String recipeId, String? versionId) =>
      RecipeEditControllerProvider._(
        argument: (recipeId, versionId),
        from: this,
      );

  @override
  String toString() => r'recipeEditControllerProvider';
}

/// Holds "Bearbeiten" of the saved recipe [recipeId], starting from its
/// Fassung [versionId] or from the Original. The state is `null` when the
/// recipe is gone.

abstract class _$RecipeEditController extends $AsyncNotifier<RecipeEditState?> {
  late final _$args = ref.$arg as (String, String?);
  String get recipeId => _$args.$1;
  String? get versionId => _$args.$2;

  FutureOr<RecipeEditState?> build(String recipeId, String? versionId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<RecipeEditState?>, RecipeEditState?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<RecipeEditState?>, RecipeEditState?>,
              AsyncValue<RecipeEditState?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}
