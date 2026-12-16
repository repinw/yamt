// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rest_to_stock_question_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Rest-to-stock question repository provider.

@ProviderFor(restToStockQuestionRepository)
final restToStockQuestionRepositoryProvider =
    RestToStockQuestionRepositoryProvider._();

/// Rest-to-stock question repository provider.

final class RestToStockQuestionRepositoryProvider
    extends
        $FunctionalProvider<
          RestToStockQuestionRepository,
          RestToStockQuestionRepository,
          RestToStockQuestionRepository
        >
    with $Provider<RestToStockQuestionRepository> {
  /// Rest-to-stock question repository provider.
  RestToStockQuestionRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'restToStockQuestionRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$restToStockQuestionRepositoryHash();

  @$internal
  @override
  $ProviderElement<RestToStockQuestionRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RestToStockQuestionRepository create(Ref ref) {
    return restToStockQuestionRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RestToStockQuestionRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RestToStockQuestionRepository>(
        value,
      ),
    );
  }
}

String _$restToStockQuestionRepositoryHash() =>
    r'b357daeb8e06d1cf3be8d0ef420ec75741cf6a51';
