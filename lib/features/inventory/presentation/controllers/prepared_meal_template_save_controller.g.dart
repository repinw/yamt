// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prepared_meal_template_save_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Saves a Vorrat meal as a cookbook template, and undoes that save.

@ProviderFor(PreparedMealTemplateSaveController)
final preparedMealTemplateSaveControllerProvider =
    PreparedMealTemplateSaveControllerProvider._();

/// Saves a Vorrat meal as a cookbook template, and undoes that save.
final class PreparedMealTemplateSaveControllerProvider
    extends $AsyncNotifierProvider<PreparedMealTemplateSaveController, void> {
  /// Saves a Vorrat meal as a cookbook template, and undoes that save.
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
    r'e3981deecffc79d60de39e67859795b3d8503acf';

/// Saves a Vorrat meal as a cookbook template, and undoes that save.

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
