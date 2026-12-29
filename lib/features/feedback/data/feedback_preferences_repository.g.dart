// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feedback_preferences_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides the [FeedbackPreferencesRepository].

@ProviderFor(feedbackPreferencesRepository)
final feedbackPreferencesRepositoryProvider =
    FeedbackPreferencesRepositoryProvider._();

/// Provides the [FeedbackPreferencesRepository].

final class FeedbackPreferencesRepositoryProvider
    extends
        $FunctionalProvider<
          FeedbackPreferencesRepository,
          FeedbackPreferencesRepository,
          FeedbackPreferencesRepository
        >
    with $Provider<FeedbackPreferencesRepository> {
  /// Provides the [FeedbackPreferencesRepository].
  FeedbackPreferencesRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'feedbackPreferencesRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$feedbackPreferencesRepositoryHash();

  @$internal
  @override
  $ProviderElement<FeedbackPreferencesRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FeedbackPreferencesRepository create(Ref ref) {
    return feedbackPreferencesRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FeedbackPreferencesRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FeedbackPreferencesRepository>(
        value,
      ),
    );
  }
}

String _$feedbackPreferencesRepositoryHash() =>
    r'eeb46fb297595963774901706f6ad01c54f647a3';
