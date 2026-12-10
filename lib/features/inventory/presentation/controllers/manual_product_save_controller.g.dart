// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manual_product_save_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Saves a product that the cook picked or made, with its barcode settled:
/// the Vorrat item, and the shared catalog product in the background.

@ProviderFor(ManualProductSaveController)
final manualProductSaveControllerProvider =
    ManualProductSaveControllerProvider._();

/// Saves a product that the cook picked or made, with its barcode settled:
/// the Vorrat item, and the shared catalog product in the background.
final class ManualProductSaveControllerProvider
    extends $AsyncNotifierProvider<ManualProductSaveController, void> {
  /// Saves a product that the cook picked or made, with its barcode settled:
  /// the Vorrat item, and the shared catalog product in the background.
  ManualProductSaveControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'manualProductSaveControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$manualProductSaveControllerHash();

  @$internal
  @override
  ManualProductSaveController create() => ManualProductSaveController();
}

String _$manualProductSaveControllerHash() =>
    r'0702b73ea1b02141b27882da64e212db864484cf';

/// Saves a product that the cook picked or made, with its barcode settled:
/// the Vorrat item, and the shared catalog product in the background.

abstract class _$ManualProductSaveController extends $AsyncNotifier<void> {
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
