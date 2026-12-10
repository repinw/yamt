// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_template_import_save_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Saves an imported recipe as a cookbook template.

@ProviderFor(MealTemplateImportSaveController)
final mealTemplateImportSaveControllerProvider =
    MealTemplateImportSaveControllerProvider._();

/// Saves an imported recipe as a cookbook template.
final class MealTemplateImportSaveControllerProvider
    extends $AsyncNotifierProvider<MealTemplateImportSaveController, void> {
  /// Saves an imported recipe as a cookbook template.
  MealTemplateImportSaveControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mealTemplateImportSaveControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mealTemplateImportSaveControllerHash();

  @$internal
  @override
  MealTemplateImportSaveController create() =>
      MealTemplateImportSaveController();
}

String _$mealTemplateImportSaveControllerHash() =>
    r'ccad9a305bc18e1d2f0287061a72994ed781d332';

/// Saves an imported recipe as a cookbook template.

abstract class _$MealTemplateImportSaveController extends $AsyncNotifier<void> {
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
