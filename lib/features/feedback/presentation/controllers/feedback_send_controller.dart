import 'dart:typed_data';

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
    final repository = ref.read(feedbackRepositoryProvider);
    final result = await AsyncValue.guard(
      () => repository.sendReport(
        id: _reportId ??= repository.newReportId(),
        text: text,
        pictures: pictures,
        context: context,
      ),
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

  /// Lets the user pick a picture from the gallery; null when they pick none.
  /// Throws when it cannot be read.
  Future<Uint8List?> pickPicture() => ref.read(feedbackPicturePickerProvider)();
}
