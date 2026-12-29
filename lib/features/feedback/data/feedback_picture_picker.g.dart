// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feedback_picture_picker.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Picks a picture for feedback from the gallery.

@ProviderFor(feedbackPicturePicker)
final feedbackPicturePickerProvider = FeedbackPicturePickerProvider._();

/// Picks a picture for feedback from the gallery.

final class FeedbackPicturePickerProvider
    extends
        $FunctionalProvider<
          FeedbackPicturePicker,
          FeedbackPicturePicker,
          FeedbackPicturePicker
        >
    with $Provider<FeedbackPicturePicker> {
  /// Picks a picture for feedback from the gallery.
  FeedbackPicturePickerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'feedbackPicturePickerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$feedbackPicturePickerHash();

  @$internal
  @override
  $ProviderElement<FeedbackPicturePicker> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FeedbackPicturePicker create(Ref ref) {
    return feedbackPicturePicker(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FeedbackPicturePicker value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FeedbackPicturePicker>(value),
    );
  }
}

String _$feedbackPicturePickerHash() =>
    r'9097ebbed1bf8b1a6a0618d5a3390ed45e5ec9b5';
