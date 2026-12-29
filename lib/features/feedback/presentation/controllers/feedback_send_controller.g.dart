// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feedback_send_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Sends the feedback of one open sheet.

@ProviderFor(FeedbackSendController)
final feedbackSendControllerProvider = FeedbackSendControllerProvider._();

/// Sends the feedback of one open sheet.
final class FeedbackSendControllerProvider
    extends $AsyncNotifierProvider<FeedbackSendController, void> {
  /// Sends the feedback of one open sheet.
  FeedbackSendControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'feedbackSendControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$feedbackSendControllerHash();

  @$internal
  @override
  FeedbackSendController create() => FeedbackSendController();
}

String _$feedbackSendControllerHash() =>
    r'54e1712a2008c5c363d3319466cd04c7af77ff0a';

/// Sends the feedback of one open sheet.

abstract class _$FeedbackSendController extends $AsyncNotifier<void> {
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
