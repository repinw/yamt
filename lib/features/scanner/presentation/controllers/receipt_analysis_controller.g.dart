// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'receipt_analysis_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The receipt analyses of this app run, by draft id: which ones run, and
/// which ones ended and wait for the cook's answer in the bar. Nothing is
/// stored; after an app restart nothing runs and no bar waits.

@ProviderFor(ReceiptAnalysisController)
final receiptAnalysisControllerProvider = ReceiptAnalysisControllerProvider._();

/// The receipt analyses of this app run, by draft id: which ones run, and
/// which ones ended and wait for the cook's answer in the bar. Nothing is
/// stored; after an app restart nothing runs and no bar waits.
final class ReceiptAnalysisControllerProvider
    extends $NotifierProvider<ReceiptAnalysisController, ReceiptAnalysisState> {
  /// The receipt analyses of this app run, by draft id: which ones run, and
  /// which ones ended and wait for the cook's answer in the bar. Nothing is
  /// stored; after an app restart nothing runs and no bar waits.
  ReceiptAnalysisControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'receiptAnalysisControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$receiptAnalysisControllerHash();

  @$internal
  @override
  ReceiptAnalysisController create() => ReceiptAnalysisController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReceiptAnalysisState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReceiptAnalysisState>(value),
    );
  }
}

String _$receiptAnalysisControllerHash() =>
    r'9af783036b12dd139cc68cf1fe72c7e36e85ba87';

/// The receipt analyses of this app run, by draft id: which ones run, and
/// which ones ended and wait for the cook's answer in the bar. Nothing is
/// stored; after an app restart nothing runs and no bar waits.

abstract class _$ReceiptAnalysisController
    extends $Notifier<ReceiptAnalysisState> {
  ReceiptAnalysisState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ReceiptAnalysisState, ReceiptAnalysisState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ReceiptAnalysisState, ReceiptAnalysisState>,
              ReceiptAnalysisState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
