// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prepared_meal_template_save_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Writes what a Vorrat meal gives the cookbook: saves it as a template, undoes
/// that save, and shares its photo with its recipe.

@ProviderFor(PreparedMealTemplateSaveController)
final preparedMealTemplateSaveControllerProvider =
    PreparedMealTemplateSaveControllerProvider._();

/// Writes what a Vorrat meal gives the cookbook: saves it as a template, undoes
/// that save, and shares its photo with its recipe.
final class PreparedMealTemplateSaveControllerProvider
    extends $AsyncNotifierProvider<PreparedMealTemplateSaveController, void> {
  /// Writes what a Vorrat meal gives the cookbook: saves it as a template, undoes
  /// that save, and shares its photo with its recipe.
  PreparedMealTemplateSaveControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'preparedMealTemplateSaveControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() =>
      _$preparedMealTemplateSaveControllerHash();

  @$internal
  @override
  PreparedMealTemplateSaveController create() =>
      PreparedMealTemplateSaveController();
}

String _$preparedMealTemplateSaveControllerHash() =>
    r'031d006816e83bfea66f5ca508f1a4717afb8f8a';

/// Writes what a Vorrat meal gives the cookbook: saves it as a template, undoes
/// that save, and shares its photo with its recipe.

abstract class _$PreparedMealTemplateSaveController
    extends $AsyncNotifier<void> {
  FutureOr<void> build();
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
    return element.handleCreate(ref, build);
  }
}
