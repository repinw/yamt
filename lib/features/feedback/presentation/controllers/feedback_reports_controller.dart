import 'package:collection/collection.dart';
import 'package:riverpod/riverpod.dart' show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/utils/log_failure.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/feedback/data/feedback_preferences_repository.dart';
import 'package:yamt/features/feedback/data/feedback_repository.dart';
import 'package:yamt/features/feedback/domain/feedback_report.dart';

part 'feedback_reports_controller.g.dart';

/// The user's own reports, newest first.
@riverpod
Stream<List<FeedbackReport>> feedbackReports(Ref ref) =>
    ref.watch(feedbackRepositoryProvider).watchReports();

/// Whether an own report has news that the user has not seen (K19).
@riverpod
class FeedbackNewsController extends _$FeedbackNewsController {
  @override
  bool build() {
    final uid = _watchUid();
    final reports = ref.watch(feedbackReportsProvider).value;
    if (uid == null || reports == null) return false;
    return hasFeedbackNews(
      reports,
      seenAt: ref.watch(feedbackPreferencesRepositoryProvider).seenNewsAt(uid),
    );
  }

  String? _watchUid() =>
      ref.watch(authStateChangesProvider.select((user) => user.value?.uid));

  /// Remembers that the user saw the news of [reports].
  Future<void> markSeen(List<FeedbackReport> reports) async {
    final uid = ref.read(authStateChangesProvider).value?.uid;
    // The time of the server, so a wrong clock of the phone hides nothing.
    final newest = reports.map((report) => report.newsAt).nonNulls.maxOrNull;
    if (uid == null || newest == null || !state) return;
    try {
      await ref
          .read(feedbackPreferencesRepositoryProvider)
          .saveSeenNewsAt(uid, newest);
      if (ref.mounted) state = false;
    } on Object catch (error, stackTrace) {
      logFailure(
        'Remembering the seen feedback news failed.',
        'FeedbackNewsController',
        error,
        stackTrace,
      );
    }
  }
}
