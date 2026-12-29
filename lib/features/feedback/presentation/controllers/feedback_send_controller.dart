import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/utils/log_failure.dart';
import 'package:yamt/features/feedback/data/feedback_picture_picker.dart';
import 'package:yamt/features/feedback/data/feedback_repository.dart';
import 'package:yamt/features/feedback/domain/feedback_report.dart';

part 'feedback_send_controller.g.dart';

/// Sends the feedback of one open sheet.
@riverpod
class FeedbackSendController extends _$FeedbackSendController {
  /// The id of the report, the same for every try, so it arrives once.
  String? _reportId;

  /// What the first try with [_reportId] sent.
  ({String text, List<Uint8List> pictures})? _firstTry;

  /// Whether a later try with [_reportId] sent something else.
  bool _hasChanged = false;

  @override
  FutureOr<void> build() {}

  /// Sends [text] and [pictures]. Returns whether it arrived; if not, the
  /// state holds the error. A call while one is running does nothing.
  Future<bool> send({
    required String text,
    required List<Uint8List> pictures,
    required FeedbackContext context,
  }) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => _send(text.trim(), pictures, context),
    );
    if (result case AsyncError(:final error, :final stackTrace)) {
      logFailure(
        'Sending feedback failed.',
        'FeedbackSendController',
        error,
        stackTrace,
      );
    }
    if (ref.mounted) state = result;
    return !result.hasError;
  }

  Future<void> _send(
    String text,
    List<Uint8List> pictures,
    FeedbackContext context,
  ) async {
    final repository = ref.read(feedbackRepositoryProvider);
    Future<bool> trySending() => repository.sendReport(
      id: _reportId ??= repository.newReportId(),
      text: text,
      pictures: pictures,
      context: context,
    );
    final first = _firstTry ??= (text: text, pictures: pictures);
    if (first.text != text || !listEquals(first.pictures, pictures)) {
      _hasChanged = true;
    }
    if (await trySending() || !_hasChanged) return;
    // An earlier try had arrived after all, but with other content. A stored
    // report cannot change, so this one goes as its own.
    _reportId = null;
    _firstTry = (text: text, pictures: pictures);
    _hasChanged = false;
    await trySending();
  }

  /// Lets the user pick a picture from the gallery; null when they pick none.
  /// Throws when it cannot be read.
  Future<Uint8List?> pickPicture() => ref.read(feedbackPicturePickerProvider)();
}
