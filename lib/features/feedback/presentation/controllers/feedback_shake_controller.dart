import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/utils/log_failure.dart';
import 'package:yamt/features/feedback/data/feedback_preferences_repository.dart';

part 'feedback_shake_controller.g.dart';

/// Whether shaking the phone asks for feedback, on this phone.
@riverpod
class FeedbackShakeController extends _$FeedbackShakeController {
  @override
  bool build() =>
      ref.watch(feedbackPreferencesRepositoryProvider).isShakeEnabled();

  /// Turns shaking on or off. Returns whether the phone saved it.
  Future<bool> setEnabled({required bool enabled}) async {
    final repository = ref.read(feedbackPreferencesRepositoryProvider);
    try {
      await repository.saveShakeEnabled(enabled: enabled);
    } on Object catch (error, stackTrace) {
      logFailure(
        'Saving the shake switch failed.',
        'FeedbackShakeController',
        error,
        stackTrace,
      );
      return false;
    }
    if (ref.mounted) state = enabled;
    return true;
  }
}
