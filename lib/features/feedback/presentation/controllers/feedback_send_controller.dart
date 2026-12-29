import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/utils/log_failure.dart';
import 'package:yamt/features/feedback/data/feedback_picture_picker.dart';
import 'package:yamt/features/feedback/data/feedback_repository.dart';
import 'package:yamt/features/feedback/domain/feedback_report.dart';

part 'feedback_send_controller.g.dart';

/// What one try sent, its pictures by the names they were sent under.
typedef _Try = ({String text, Map<String, Uint8List> pictures});

/// Sends the feedback of one open sheet.
@riverpod
class FeedbackSendController extends _$FeedbackSendController {
  /// The id of the report, the same for every try, so it arrives once.
  String? _reportId;

  /// Every try with [_reportId].
  final _tries = <_Try>[];

  /// The tries that arrived under an earlier id. Every report on the server is
  /// one of these or has [_reportId], so nothing is sent twice.
  final _arrived = <_Try>[];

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
    bool saysTheSame(_Try attempt) =>
        attempt.text == text &&
        listEquals([...attempt.pictures.values], pictures);
    if (_arrived.any(saysTheSame)) return;
    final repository = ref.read(feedbackRepositoryProvider);
    Future<StoredFeedback> trySending() {
      final named = {
        for (final picture in pictures) repository.newPictureName(): picture,
      };
      _tries.add((text: text, pictures: named));
      return repository.sendReport(
        id: _reportId ??= repository.newReportId(),
        text: text,
        pictures: named,
        context: context,
      );
    }

    final stored = await trySending();
    // The server may hold an earlier try. It counts when it says the same.
    final arrived = _tries.where(
      (attempt) =>
          attempt.text == stored.text &&
          listEquals([...attempt.pictures.keys], stored.pictures),
    );
    if (arrived.any(saysTheSame)) return;
    // A stored report cannot change, so this content goes as its own.
    _arrived.addAll(arrived);
    _reportId = null;
    _tries.clear();
    await trySending();
  }

  /// Lets the user pick a picture from the gallery; null when they pick none.
  /// Throws when it cannot be read.
  Future<Uint8List?> pickPicture() => ref.read(feedbackPicturePickerProvider)();
}
