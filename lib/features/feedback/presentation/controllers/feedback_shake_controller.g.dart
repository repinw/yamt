// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feedback_shake_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether shaking the phone asks for feedback, on this phone.

@ProviderFor(FeedbackShakeController)
final feedbackShakeControllerProvider = FeedbackShakeControllerProvider._();

/// Whether shaking the phone asks for feedback, on this phone.
final class FeedbackShakeControllerProvider
    extends $NotifierProvider<FeedbackShakeController, bool> {
  /// Whether shaking the phone asks for feedback, on this phone.
  FeedbackShakeControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'feedbackShakeControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$feedbackShakeControllerHash();

  @$internal
  @override
  FeedbackShakeController create() => FeedbackShakeController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$feedbackShakeControllerHash() =>
    r'683fd5b1b69dab08f2798cccc755b2137c9f1988';

/// Whether shaking the phone asks for feedback, on this phone.

abstract class _$FeedbackShakeController extends $Notifier<bool> {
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
