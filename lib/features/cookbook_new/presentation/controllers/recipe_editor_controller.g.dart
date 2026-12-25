// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_editor_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Holds the state of the open editor [editorId] of a new recipe.
///
/// Every editor has its own [editorId], so two of them never share a draft.

@ProviderFor(RecipeEditorController)
final recipeEditorControllerProvider = RecipeEditorControllerFamily._();

/// Holds the state of the open editor [editorId] of a new recipe.
///
/// Every editor has its own [editorId], so two of them never share a draft.
final class RecipeEditorControllerProvider
    extends $NotifierProvider<RecipeEditorController, RecipeEditorState> {
  /// Holds the state of the open editor [editorId] of a new recipe.
  ///
  /// Every editor has its own [editorId], so two of them never share a draft.
  RecipeEditorControllerProvider._({
    required RecipeEditorControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'recipeEditorControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recipeEditorControllerHash();

  @override
  String toString() {
    return r'recipeEditorControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  RecipeEditorController create() => RecipeEditorController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecipeEditorState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecipeEditorState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RecipeEditorControllerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recipeEditorControllerHash() =>
    r'e03115de3e223204977a12bab158d8802955ac69';

/// Holds the state of the open editor [editorId] of a new recipe.
///
/// Every editor has its own [editorId], so two of them never share a draft.

final class RecipeEditorControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          RecipeEditorController,
          RecipeEditorState,
          RecipeEditorState,
          RecipeEditorState,
          String
        > {
  RecipeEditorControllerFamily._()
    : super(
        retry: null,
        name: r'recipeEditorControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Holds the state of the open editor [editorId] of a new recipe.
  ///
  /// Every editor has its own [editorId], so two of them never share a draft.

  RecipeEditorControllerProvider call(String editorId) =>
      RecipeEditorControllerProvider._(argument: editorId, from: this);

  @override
  String toString() => r'recipeEditorControllerProvider';
}

/// Holds the state of the open editor [editorId] of a new recipe.
///
/// Every editor has its own [editorId], so two of them never share a draft.

abstract class _$RecipeEditorController extends $Notifier<RecipeEditorState> {
  late final _$args = ref.$arg as String;
  String get editorId => _$args;

  RecipeEditorState build(String editorId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RecipeEditorState, RecipeEditorState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RecipeEditorState, RecipeEditorState>,
              RecipeEditorState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
