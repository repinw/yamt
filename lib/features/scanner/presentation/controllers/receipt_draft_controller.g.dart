// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'receipt_draft_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Actions on the unfinished receipts.

@ProviderFor(ReceiptDraftController)
final receiptDraftControllerProvider = ReceiptDraftControllerProvider._();

/// Actions on the unfinished receipts.
final class ReceiptDraftControllerProvider
    extends $AsyncNotifierProvider<ReceiptDraftController, void> {
  /// Actions on the unfinished receipts.
  ReceiptDraftControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'receiptDraftControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$receiptDraftControllerHash();

  @$internal
  @override
  ReceiptDraftController create() => ReceiptDraftController();
}

String _$receiptDraftControllerHash() =>
    r'e94554a0becb051304481bcfc449651dfa9857d6';

/// Actions on the unfinished receipts.

abstract class _$ReceiptDraftController extends $AsyncNotifier<void> {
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
