// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'receipt_draft_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider for [ReceiptDraftRepository].
///
/// `main.dart` overrides it with a directory under the app documents, which
/// the system keeps. Tests override it with a directory of their own.

@ProviderFor(receiptDraftRepository)
final receiptDraftRepositoryProvider = ReceiptDraftRepositoryProvider._();

/// Provider for [ReceiptDraftRepository].
///
/// `main.dart` overrides it with a directory under the app documents, which
/// the system keeps. Tests override it with a directory of their own.

final class ReceiptDraftRepositoryProvider
    extends
        $FunctionalProvider<
          ReceiptDraftRepository,
          ReceiptDraftRepository,
          ReceiptDraftRepository
        >
    with $Provider<ReceiptDraftRepository> {
  /// Provider for [ReceiptDraftRepository].
  ///
  /// `main.dart` overrides it with a directory under the app documents, which
  /// the system keeps. Tests override it with a directory of their own.
  ReceiptDraftRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'receiptDraftRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$receiptDraftRepositoryHash();

  @$internal
  @override
  $ProviderElement<ReceiptDraftRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ReceiptDraftRepository create(Ref ref) {
    return receiptDraftRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReceiptDraftRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReceiptDraftRepository>(value),
    );
  }
}

String _$receiptDraftRepositoryHash() =>
    r'efaac59ce7d81c5d6c1406813aca63756f24143d';

/// The unfinished receipts of the signed-in account, again after every
/// change. Empty while nobody is signed in.

@ProviderFor(receiptDrafts)
final receiptDraftsProvider = ReceiptDraftsProvider._();

/// The unfinished receipts of the signed-in account, again after every
/// change. Empty while nobody is signed in.

final class ReceiptDraftsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ReceiptDraft>>,
          List<ReceiptDraft>,
          Stream<List<ReceiptDraft>>
        >
    with
        $FutureModifier<List<ReceiptDraft>>,
        $StreamProvider<List<ReceiptDraft>> {
  /// The unfinished receipts of the signed-in account, again after every
  /// change. Empty while nobody is signed in.
  ReceiptDraftsProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'receiptDraftsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$receiptDraftsHash();

  @$internal
  @override
  $StreamProviderElement<List<ReceiptDraft>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ReceiptDraft>> create(Ref ref) {
    return receiptDrafts(ref);
  }
}

String _$receiptDraftsHash() => r'640f91b477c827fa7b870b5c72829fcb9a030bc5';
