// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feedback_reports_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The user's own reports, newest first.

@ProviderFor(feedbackReports)
final feedbackReportsProvider = FeedbackReportsProvider._();

/// The user's own reports, newest first.

final class FeedbackReportsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<FeedbackReport>>,
          List<FeedbackReport>,
          Stream<List<FeedbackReport>>
        >
    with
        $FutureModifier<List<FeedbackReport>>,
        $StreamProvider<List<FeedbackReport>> {
  /// The user's own reports, newest first.
  FeedbackReportsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'feedbackReportsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$feedbackReportsHash();

  @$internal
  @override
  $StreamProviderElement<List<FeedbackReport>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<FeedbackReport>> create(Ref ref) {
    return feedbackReports(ref);
  }
}

String _$feedbackReportsHash() => r'6c34a71df34b53e220ad4109c0c1b3ff3ad865f7';

/// Whether an own report has news that the user has not seen (K19).

@ProviderFor(FeedbackNewsController)
final feedbackNewsControllerProvider = FeedbackNewsControllerProvider._();

/// Whether an own report has news that the user has not seen (K19).
final class FeedbackNewsControllerProvider
    extends $NotifierProvider<FeedbackNewsController, bool> {
  /// Whether an own report has news that the user has not seen (K19).
  FeedbackNewsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'feedbackNewsControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$feedbackNewsControllerHash();

  @$internal
  @override
  FeedbackNewsController create() => FeedbackNewsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$feedbackNewsControllerHash() =>
    r'a04136dc44315166a5efac4e5e45049a9ba25a78';

/// Whether an own report has news that the user has not seen (K19).

abstract class _$FeedbackNewsController extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
